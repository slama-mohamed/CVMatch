package com.cvmatch.api.dto;

public class AuthResponse {

    private Long userId;
    private String fullName;
    private String email;
    private String message;
    private String token;

    public AuthResponse() {
    }

    public AuthResponse(
            Long userId,
            String fullName,
            String email,
            String message) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.message = message;
    }

    public AuthResponse(
            Long userId,
            String fullName,
            String email,
            String message,
            String token) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.message = message;
        this.token = token;
    }

    public Long getUserId() {
        return userId;
    }

    public String getFullName() {
        return fullName;
    }

    public String getEmail() {
        return email;
    }

    public String getMessage() {
        return message;
    }

    public String getToken() {
        return token;
    }
}