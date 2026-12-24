package com.cvmatch.api.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class AnalysisHistoryResponse {

    private Long id;
    private Long cvId;
    private String cvFileName;

    private Long jobOfferId;
    private String jobTitle;

    private BigDecimal globalScore;
    private String status;
    private LocalDateTime createdAt;

    public AnalysisHistoryResponse() {
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getCvId() {
        return cvId;
    }

    public void setCvId(Long cvId) {
        this.cvId = cvId;
    }

    public String getCvFileName() {
        return cvFileName;
    }

    public void setCvFileName(String cvFileName) {
        this.cvFileName = cvFileName;
    }

    public Long getJobOfferId() {
        return jobOfferId;
    }

    public void setJobOfferId(Long jobOfferId) {
        this.jobOfferId = jobOfferId;
    }

    public String getJobTitle() {
        return jobTitle;
    }

    public void setJobTitle(String jobTitle) {
        this.jobTitle = jobTitle;
    }

    public BigDecimal getGlobalScore() {
        return globalScore;
    }

    public void setGlobalScore(BigDecimal globalScore) {
        this.globalScore = globalScore;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
}