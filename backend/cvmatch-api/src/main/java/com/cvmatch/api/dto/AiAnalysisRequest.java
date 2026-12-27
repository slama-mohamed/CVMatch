
package com.cvmatch.api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public class AiAnalysisRequest {

    @NotNull(message = "CV ID is required")
    private Long cvId;

    @NotBlank(message = "Job description is required")
    @Size(min = 20, message = "Job description must contain at least 20 characters")
    private String jobText;

    // FastAPI accepte uniquement "fr", "en" ou null.
    private String language = "en";

    private boolean useLlm = false;

    public AiAnalysisRequest() {
    }

    public Long getCvId() {
        return cvId;
    }

    public void setCvId(Long cvId) {
        this.cvId = cvId;
    }

    public String getJobText() {
        return jobText;
    }

    public void setJobText(String jobText) {
        this.jobText = jobText;
    }

    public String getLanguage() {
        return language;
    }

    public void setLanguage(String language) {
        this.language = language;
    }

    public boolean isUseLlm() {
        return useLlm;
    }

    public void setUseLlm(boolean useLlm) {
        this.useLlm = useLlm;
    }
}
