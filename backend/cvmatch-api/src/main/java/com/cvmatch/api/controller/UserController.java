
package com.cvmatch.api.controller;

import com.cvmatch.api.dto.AuthResponse;
import com.cvmatch.api.entity.User;
import com.cvmatch.api.service.UserService;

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

    @GetMapping("/me")
    public ResponseEntity<AuthResponse> getCurrentUser(
            Authentication authentication) {

        String email = authentication.getName();

        User user = userService.findByEmail(email)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Utilisateur introuvable."
                        ));

        AuthResponse response = new AuthResponse(
                user.getId(),
                user.getFullName(),
                user.getEmail(),
                "Profil utilisateur récupéré."
        );

        return ResponseEntity.ok(response);
    }
}
