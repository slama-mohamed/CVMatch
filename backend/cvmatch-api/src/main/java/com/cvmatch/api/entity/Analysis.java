
package com.cvmatch.api.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "analyses")
public class Analysis {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "cv_id", nullable = false)
    private Long cvId;

    @Column(name = "job_offer_id", nullable = false)
    private Long jobOfferId;

    @Column(name = "hard_skills_score", precision = 5, scale = 2)
    private BigDecimal hardSkillsScore;

    @Column(name = "soft_skills_score", precision = 5, scale = 2)
    private BigDecimal softSkillsScore;

    @Column(name = "experience_score", precision = 5, scale = 2)
    private BigDecimal experienceScore;

    @Column(name = "education_score", precision = 5, scale = 2)
    private BigDecimal educationScore;

    @Column(name = "global_score", precision = 5, scale = 2)
    private BigDecimal globalScore;

    @Column(length = 30)
    private String status = "COMPLETED";

    @Column(name = "algorithm_version", length = 50)
    private String algorithmVersion = "v1";

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    public Analysis() {
    }

    // Getters et setters
    public Long getId() {
        return id;
    }

    public Long getUserId() {
        return userId;
    }

    public Long getCvId() {
        return cvId;
    }

    public Long getJobOfferId() {
        return jobOfferId;
    }

    public BigDecimal getHardSkillsScore() {
        return hardSkillsScore;
    }

    public BigDecimal getSoftSkillsScore() {
        return softSkillsScore;
    }

    public BigDecimal getExperienceScore() {
        return experienceScore;
    }

    public BigDecimal getEducationScore() {
        return educationScore;
    }

    public BigDecimal getGlobalScore() {
        return globalScore;
    }

    public String getStatus() {
        return status;
    }

    public String getAlgorithmVersion() {
        return algorithmVersion;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public void setCvId(Long cvId) {
        this.cvId = cvId;
    }

    public void setJobOfferId(Long jobOfferId) {
        this.jobOfferId = jobOfferId;
    }

    public void setHardSkillsScore(BigDecimal score) {
        this.hardSkillsScore = score;
    }

    public void setSoftSkillsScore(BigDecimal score) {
        this.softSkillsScore = score;
    }

    public void setExperienceScore(BigDecimal score) {
        this.experienceScore = score;
    }

    public void setEducationScore(BigDecimal score) {
        this.educationScore = score;
    }

    public void setGlobalScore(BigDecimal score) {
        this.globalScore = score;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public void setAlgorithmVersion(String version) {
        this.algorithmVersion = version;
    }
}
