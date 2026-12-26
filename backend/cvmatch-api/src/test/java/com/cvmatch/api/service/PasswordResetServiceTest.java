package com.cvmatch.api.service;

import com.cvmatch.api.entity.PasswordResetCode;
import com.cvmatch.api.entity.User;
import com.cvmatch.api.exception.InvalidResetCodeException;
import com.cvmatch.api.repository.PasswordResetCodeRepository;
import com.cvmatch.api.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.mail.MailSendException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import java.time.LocalDateTime;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class PasswordResetServiceTest {

    private static final String EMAIL = "user@example.com";
    private static final String CODE = "012345";

    private final UserRepository users = mock(UserRepository.class);
    private final PasswordResetCodeRepository codes =
            mock(PasswordResetCodeRepository.class);
    private final EmailService emails = mock(EmailService.class);

    // Lowest BCrypt cost, to keep the tests fast
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);

    private final PasswordResetService service =
            new PasswordResetService(users, codes, encoder, emails);

    private final User user = new User();

    @BeforeEach
    void setUp() {
        user.setId(1L);
        user.setEmail(EMAIL);
        user.setPasswordHash(encoder.encode("OldPassword1"));

        when(users.findByEmail(EMAIL)).thenReturn(Optional.of(user));
        when(codes.save(any())).thenAnswer(call -> call.getArgument(0));
    }

    @Test
    void emailsASixDigitCodeAndStoresOnlyItsHash() {
        service.sendCode(EMAIL);

        ArgumentCaptor<String> code = ArgumentCaptor.forClass(String.class);
        ArgumentCaptor<PasswordResetCode> saved =
                ArgumentCaptor.forClass(PasswordResetCode.class);
        verify(emails).sendPasswordResetCode(eq(EMAIL), code.capture(), eq(10L));
        verify(codes).save(saved.capture());

        assertTrue(code.getValue().matches("[0-9]{6}"));
        assertNotEquals(code.getValue(), saved.getValue().getCodeHash());
        assertTrue(encoder.matches(
                code.getValue(), saved.getValue().getCodeHash()));
    }

    @Test
    void sendsNothingForAnUnknownEmail() {
        service.sendCode("unknown@example.com");

        verifyNoInteractions(emails, codes);
    }

    @Test
    void sendsNothingWhenACodeWasJustSent() {
        existingCode(LocalDateTime.now().minusSeconds(30));

        service.sendCode(EMAIL);

        verifyNoInteractions(emails);
    }

    @Test
    void replacesTheCodeAndItsAttemptsAfterTheDelay() {
        PasswordResetCode code = existingCode(LocalDateTime.now().minusSeconds(61));
        String oldHash = code.getCodeHash();
        code.addAttempt();

        service.sendCode(EMAIL);

        assertNotEquals(oldHash, code.getCodeHash());
        assertEquals(0, code.getAttempts());
        verify(emails).sendPasswordResetCode(eq(EMAIL), anyString(), anyLong());
    }

    @Test
    void removesTheCodeWhenTheEmailCannotBeSent() {
        doThrow(new MailSendException("down")).when(emails)
                .sendPasswordResetCode(anyString(), anyString(), anyLong());

        service.sendCode(EMAIL);

        verify(codes).delete(any());
    }

    @Test
    void sendsNothingWhenAParallelRequestAlreadyCreatedACode() {
        doThrow(new DataIntegrityViolationException("duplicate"))
                .when(codes).save(any());

        service.sendCode(EMAIL);

        verifyNoInteractions(emails);
    }

    @Test
    void changesThePasswordAndDeletesTheCode() {
        PasswordResetCode code = existingCode(LocalDateTime.now());

        service.resetPassword(EMAIL, CODE, "NewPassword1");

        assertTrue(encoder.matches("NewPassword1", user.getPasswordHash()));
        verify(codes).delete(code);
    }

    @Test
    void countsAWrongCodeAndKeepsThePassword() {
        PasswordResetCode code = existingCode(LocalDateTime.now());

        assertRejected(EMAIL, "999999");

        assertEquals(1, code.getAttempts());
    }

    @Test
    void rejectsTheRightCodeAfterFiveWrongAttempts() {
        existingCode(LocalDateTime.now());

        for (int i = 0; i < 5; i++) {
            assertRejected(EMAIL, "999999");
        }

        assertRejected(EMAIL, CODE);
    }

    @Test
    void rejectsAnExpiredCode() {
        existingCode(LocalDateTime.now().minusMinutes(11));

        assertRejected(EMAIL, CODE);
    }

    @Test
    void rejectsAnUnknownEmailAndAMissingCodeTheSameWay() {
        assertRejected("unknown@example.com", CODE);
        assertRejected(EMAIL, CODE);
    }

    private PasswordResetCode existingCode(LocalDateTime createdAt) {
        PasswordResetCode code = new PasswordResetCode(1L);
        code.renew(encoder.encode(CODE), createdAt, createdAt.plusMinutes(10));

        when(codes.findByUserId(1L)).thenReturn(Optional.of(code));
        when(codes.findByUserIdForUpdate(1L)).thenReturn(Optional.of(code));

        return code;
    }

    private void assertRejected(String email, String code) {
        assertThrows(InvalidResetCodeException.class,
                () -> service.resetPassword(email, code, "NewPassword1"));
        assertTrue(encoder.matches("OldPassword1", user.getPasswordHash()));
    }
}
