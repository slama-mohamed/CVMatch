
package com.cvmatch.api.dto;

public class UserProfileResponse {

    private Long userId;
    private String fullName;
    private String email;
    private String phoneNumber;
    private String location;
    private String professionalTitle;

    public UserProfileResponse(
            Long userId,
            String fullName,
            String email,
            String phoneNumber,
            String location,
            String professionalTitle) {

        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.phoneNumber = phoneNumber;
        this.location = location;
        this.professionalTitle = professionalTitle;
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

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public String getLocation() {
        return location;
    }

    public String getProfessionalTitle() {
        return professionalTitle;
    }
}
