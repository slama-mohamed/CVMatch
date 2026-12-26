
package com.cvmatch.api.controller;

import com.cvmatch.api.dto.MessageResponse;
import com.cvmatch.api.dto.UserProfileResponse;
import com.cvmatch.api.dto.UpdateProfileRequest;
import com.cvmatch.api.dto.ChangePasswordRequest;
import com.cvmatch.api.entity.User;
import com.cvmatch.api.service.UserService;

import jakarta.validation.Valid;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    // Get current user profile
    @GetMapping("/me")
    public ResponseEntity<UserProfileResponse> getCurrentUser(
            Authentication authentication) {

        String email = authentication.getName();

        User user = userService.findByEmail(email)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "User not found."));

        UserProfileResponse response = new UserProfileResponse(
                user.getId(),
                user.getFullName(),
                user.getEmail(),
                user.getPhoneNumber(),
                user.getLocation(),
                user.getProfessionalTitle()
        );

        return ResponseEntity.ok(response);
    }

    // Update current user profile
    @PutMapping("/me")
    public ResponseEntity<UserProfileResponse> updateCurrentUser(
            Authentication authentication,
            @RequestBody UpdateProfileRequest request) {

        String currentEmail = authentication.getName();

        User updatedUser = userService.updateProfile(
                currentEmail,
                request.getFullName(),
                request.getEmail(),
                request.getPhoneNumber(),
                request.getLocation(),
                request.getProfessionalTitle()
        );

        UserProfileResponse response = new UserProfileResponse(
                updatedUser.getId(),
                updatedUser.getFullName(),
                updatedUser.getEmail(),
                updatedUser.getPhoneNumber(),
                updatedUser.getLocation(),
                updatedUser.getProfessionalTitle()
        );

        return ResponseEntity.ok(response);
    }

    // Change current user password
    @PutMapping("/me/password")
    public ResponseEntity<MessageResponse> changePassword(
            Authentication authentication,
            @Valid @RequestBody ChangePasswordRequest request) {

        String email = authentication.getName();

        userService.changePassword(
                email,
                request.getCurrentPassword(),
                request.getNewPassword()
        );

        return ResponseEntity.ok(new MessageResponse(
                "Password updated successfully."
        ));
    }
}
