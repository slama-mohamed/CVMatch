package com.cvmatch.api.service;

import com.cvmatch.api.entity.PasswordResetCode;
import com.cvmatch.api.entity.User;
import com.cvmatch.api.exception.InvalidResetCodeException;
import com.cvmatch.api.repository.PasswordResetCodeRepository;
import com.cvmatch.api.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.mail.MailException;
import org.springframework.scheduling.annotation.Async;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Duration;
import java.time.LocalDateTime;

@Service
public class PasswordResetService {

    static final Duration CODE_VALIDITY = Duration.ofMinutes(10);
    static final Duration RESEND_DELAY = Duration.ofSeconds(60);
    static final int MAX_ATTEMPTS = 5;

    private static final Logger log =
            LoggerFactory.getLogger(PasswordResetService.class);

    private final UserRepository userRepository;
    private final PasswordResetCodeRepository codeRepository;
    private final BCryptPasswordEncoder passwordEncoder;
    private final EmailService emailService;
    private final SecureRandom random = new SecureRandom();

    // Compared when there is no usable code, so the response time stays the same
    private final String unusedHash;

    public PasswordResetService(
            UserRepository userRepository,
            PasswordResetCodeRepository codeRepository,
            BCryptPasswordEncoder passwordEncoder,
            EmailService emailService) {

        this.userRepository = userRepository;
        this.codeRepository = codeRepository;
        this.passwordEncoder = passwordEncoder;
        this.emailService = emailService;
        this.unusedHash = passwordEncoder.encode("unused");
    }

    // Create a code and email it.
    // Runs in the background so the API answers identically, and equally fast,
    // whether or not the email belongs to an account.
    @Async
    public void sendCode(String email) {

        User user = userRepository.findByEmail(email).orElse(null);

        if (user == null) {
            return;
        }

        LocalDateTime now = LocalDateTime.now();

        PasswordResetCode resetCode = codeRepository
                .findByUserId(user.getId())
                .orElseGet(() -> new PasswordResetCode(user.getId()));

        // A code was sent less than a minute ago: it is still valid
        if (resetCode.getCreatedAt() != null
                && now.isBefore(resetCode.getCreatedAt().plus(RESEND_DELAY))) {
            return;
        }

        String code = String.format("%06d", random.nextInt(1_000_000));

        resetCode.renew(
                passwordEncoder.encode(code),
                now,
                now.plus(CODE_VALIDITY)
        );

        PasswordResetCode savedCode;

        try {
            savedCode = codeRepository.save(resetCode);
        } catch (DataIntegrityViolationException e) {
            // Another request just created a code for this user
            return;
        }

        try {
            emailService.sendPasswordResetCode(
                    user.getEmail(), code, CODE_VALIDITY.toMinutes());

        } catch (MailException e) {
            // Remove the code so the user can ask again immediately
            codeRepository.delete(savedCode);
            log.error("Could not send the password reset email. "
                    + "Check MAIL_USERNAME and MAIL_PASSWORD.", e);
        }
    }

    // Check the code and change the password.
    // A wrong code must still save the attempt, hence noRollbackFor.
    @Transactional(noRollbackFor = InvalidResetCodeException.class)
    public void resetPassword(String email, String code, String newPassword) {

        User user = userRepository.findByEmail(email).orElse(null);

        PasswordResetCode resetCode = user == null
                ? null
                : codeRepository.findByUserIdForUpdate(user.getId())
                        .orElse(null);

        boolean usable = resetCode != null
                && resetCode.getAttempts() < MAX_ATTEMPTS
                && LocalDateTime.now().isBefore(resetCode.getExpiresAt());

        if (usable) {
            resetCode.addAttempt();
        }

        boolean matches = passwordEncoder.matches(
                code, usable ? resetCode.getCodeHash() : unusedHash);

        if (!usable || !matches) {
            throw new InvalidResetCodeException();
        }

        user.setPasswordHash(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        // A code works only once
        codeRepository.delete(resetCode);
    }
}
