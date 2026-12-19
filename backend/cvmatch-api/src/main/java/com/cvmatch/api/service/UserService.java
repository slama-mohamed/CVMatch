
package com.cvmatch.api.service;

import com.cvmatch.api.entity.User;
import com.cvmatch.api.repository.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.Optional;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final BCryptPasswordEncoder passwordEncoder;

    public UserService(
            UserRepository userRepository,
            BCryptPasswordEncoder passwordEncoder) {

        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public Optional<User> findByEmail(String email) {
        return userRepository.findByEmail(email);
    }

    public Optional<User> findById(Long id) {
        return userRepository.findById(id);
    }

    public boolean existsByEmail(String email) {
        return userRepository.existsByEmail(email);
    }

    // Update user profile
    @Transactional
    public User updateProfile(
            String currentEmail,
            String fullName,
            String email,
            String phoneNumber,
            String location,
            String professionalTitle) {

        User user = userRepository.findByEmail(currentEmail)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Utilisateur introuvable."));

        // Check if the new email belongs to another user
        if (!currentEmail.equalsIgnoreCase(email)
                && userRepository.existsByEmail(email)) {

            throw new IllegalArgumentException(
                    "Cette adresse email est déjà utilisée.");
        }

        user.setFullName(fullName);
        user.setEmail(email);
        user.setPhoneNumber(phoneNumber);
        user.setLocation(location);
        user.setProfessionalTitle(professionalTitle);

        return userRepository.save(user);
    }

    // Change user password
    @Transactional
    public void changePassword(
            String email,
            String currentPassword,
            String newPassword) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "User not found."
                ));

        // Verify current password
        if (!passwordEncoder.matches(
                currentPassword,
                user.getPasswordHash())) {

            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Current password is incorrect."
            );
        }

        // Prevent using the same password
        if (passwordEncoder.matches(
                newPassword,
                user.getPasswordHash())) {

            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "New password must be different."
            );
        }

        // Encrypt the new password
        user.setPasswordHash(
                passwordEncoder.encode(newPassword));

        userRepository.save(user);
    }
}
