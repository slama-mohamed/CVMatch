
package com.cvmatch.api.dto;

import java.time.LocalDateTime;

public class CvResponse {

    private Long id;
    private String fileName;
    private LocalDateTime uploadedAt;

    public CvResponse(Long id, String fileName, LocalDateTime uploadedAt) {
        this.id = id;
        this.fileName = fileName;
        this.uploadedAt = uploadedAt;
    }

    public Long getId() {
        return id;
    }

    public String getFileName() {
        return fileName;
    }

    public LocalDateTime getUploadedAt() {
        return uploadedAt;
    }
}
