
package com.cvmatch.api.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "recommendations")
public class Recommendation {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "analysis_id", nullable = false)
    private Long analysisId;

    @Column(length = 50)
    private String category;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String content;

    @Column(length = 20)
    private String priority;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    public Recommendation() {
    }

    public Long getId() { return id; }
    public Long getAnalysisId() { return analysisId; }
    public String getCategory() { return category; }
    public String getContent() { return content; }
    public String getPriority() { return priority; }

    public void setAnalysisId(Long analysisId) { this.analysisId = analysisId; }
    public void setCategory(String category) { this.category = category; }
    public void setContent(String content) { this.content = content; }
    public void setPriority(String priority) { this.priority = priority; }
}
