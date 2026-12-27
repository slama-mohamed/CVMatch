
package com.cvmatch.api.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "analysis_skills")
public class AnalysisSkill {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "analysis_id", nullable = false)
    private Long analysisId;

    @Column(name = "skill_name", nullable = false, length = 150)
    private String skillName;

    @Column(nullable = false, length = 30)
    private String category;

    @Column(name = "match_status", nullable = false, length = 30)
    private String matchStatus;

    @Column(name = "similarity_score", precision = 5, scale = 2)
    private BigDecimal similarityScore;

    @Column(name = "cv_evidence", columnDefinition = "TEXT")
    private String cvEvidence;

    @Column(name = "offer_evidence", columnDefinition = "TEXT")
    private String offerEvidence;

    public AnalysisSkill() {
    }

    public Long getId() { return id; }
    public Long getAnalysisId() { return analysisId; }
    public String getSkillName() { return skillName; }
    public String getCategory() { return category; }
    public String getMatchStatus() { return matchStatus; }
    public BigDecimal getSimilarityScore() { return similarityScore; }
    public String getCvEvidence() { return cvEvidence; }
    public String getOfferEvidence() { return offerEvidence; }

    public void setAnalysisId(Long analysisId) { this.analysisId = analysisId; }
    public void setSkillName(String skillName) { this.skillName = skillName; }
    public void setCategory(String category) { this.category = category; }
    public void setMatchStatus(String matchStatus) { this.matchStatus = matchStatus; }
    public void setSimilarityScore(BigDecimal score) { this.similarityScore = score; }
    public void setCvEvidence(String evidence) { this.cvEvidence = evidence; }
    public void setOfferEvidence(String evidence) { this.offerEvidence = evidence; }
}
