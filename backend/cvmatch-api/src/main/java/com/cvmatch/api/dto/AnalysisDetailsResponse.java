package com.cvmatch.api.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/** A saved analysis with its skills and recommendations. */
public record AnalysisDetailsResponse(
        Long id,
        String cvFileName,
        String jobTitle,
        BigDecimal globalScore,
        LocalDateTime createdAt,
        List<String> matchedSkills,
        List<String> missingSkills,
        List<String> extraSkills,
        List<RecommendationItem> recommendations) {

    public record RecommendationItem(
            String title,
            String detail,
            String priority) {
    }
}
