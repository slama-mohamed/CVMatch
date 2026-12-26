package com.cvmatch.api.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record ResetPasswordRequest(

        @NotBlank(message = "Email is required.")
        @Email(message = "Invalid email address.")
        String email,

        @NotNull(message = "Code is required.")
        @Pattern(regexp = "[0-9]{6}", message = "Code must contain 6 digits.")
        String code,

        // BCrypt only supports passwords up to 72 bytes
        @NotBlank(message = "New password is required.")
        @Size(min = 8, max = 72,
                message = "Password must contain between 8 and 72 characters.")
        String newPassword
) {
}
