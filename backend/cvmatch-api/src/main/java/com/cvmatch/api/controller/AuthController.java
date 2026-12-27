package com.cvmatch.api.controller;

import com.cvmatch.api.dto.AuthResponse;
import com.cvmatch.api.dto.ForgotPasswordRequest;
import com.cvmatch.api.dto.MessageResponse;
import com.cvmatch.api.dto.RegisterRequest;
import com.cvmatch.api.dto.ResetPasswordRequest;
import com.cvmatch.api.service.AuthService;
import com.cvmatch.api.service.PasswordResetService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import com.cvmatch.api.dto.LoginRequest;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final PasswordResetService passwordResetService;

    public AuthController(
            AuthService authService,
            PasswordResetService passwordResetService) {
        this.authService = authService;
        this.passwordResetService = passwordResetService;
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(
            @Valid @RequestBody RegisterRequest request) {

        AuthResponse response = authService.register(request);

        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(
            @Valid @RequestBody LoginRequest request) {

        AuthResponse response = authService.login(request);

        return ResponseEntity.ok(response);
    }

    // Email a reset code. The answer never reveals whether the account exists.
    @PostMapping("/forgot-password")
    public ResponseEntity<MessageResponse> forgotPassword(
            @Valid @RequestBody ForgotPasswordRequest request) {

        passwordResetService.sendCode(request.email());

        return ResponseEntity.ok(new MessageResponse(
                "If an account exists for this email, a code has been sent."
        ));
    }

    // Set a new password using the code received by email
    @PostMapping("/reset-password")
    public ResponseEntity<MessageResponse> resetPassword(
            @Valid @RequestBody ResetPasswordRequest request) {

        passwordResetService.resetPassword(
                request.email(),
                request.code(),
                request.newPassword()
        );

        return ResponseEntity.ok(new MessageResponse(
                "Password reset successfully."
        ));
    }
}