
package com.cvmatch.api.service;

import com.cvmatch.api.dto.AnalysisDetailsResponse;
import com.cvmatch.api.dto.AnalysisHistoryResponse;
import com.cvmatch.api.entity.*;
import com.cvmatch.api.exception.AnalysisNotFoundException;
import com.cvmatch.api.repository.*;

import tools.jackson.databind.JsonNode;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

@Service
public class AiAnalysisService {

    private static final String UNTITLED_JOB = "Untitled job offer";
    private static final int MAX_TITLE_LENGTH = 255;

    private final CvRepository cvRepository;
    private final AiServiceClient aiServiceClient;
    private final JobOfferRepository jobOfferRepository;
    private final AnalysisRepository analysisRepository;
    private final AnalysisSkillRepository analysisSkillRepository;
    private final RecommendationRepository recommendationRepository;

    public AiAnalysisService(
            CvRepository cvRepository,
            AiServiceClient aiServiceClient,
            JobOfferRepository jobOfferRepository,
            AnalysisRepository analysisRepository,
            AnalysisSkillRepository analysisSkillRepository,
            RecommendationRepository recommendationRepository) {
        this.cvRepository = cvRepository;
        this.aiServiceClient = aiServiceClient;
        this.jobOfferRepository = jobOfferRepository;
        this.analysisRepository = analysisRepository;
        this.analysisSkillRepository = analysisSkillRepository;
        this.recommendationRepository = recommendationRepository;
    }

    @Transactional
    public JsonNode analyze(
            Long cvId,
            Long userId,
            String jobText,
            String language,
            boolean useLlm) throws IOException {

        // 1. Verify CV ownership
        Cv cv = cvRepository
                .findByIdAndUserIdAndDeletedAtIsNull(cvId, userId)
                .orElseThrow(() -> new RuntimeException("CV not found"));

        // 2. Read PDF
        Path pdfPath = Path.of(cv.getFilePath());

        if (!Files.exists(pdfPath)) {
            throw new RuntimeException("CV file not found");
        }

        byte[] pdfBytes = Files.readAllBytes(pdfPath);

        // 3. Call FastAPI
        JsonNode result = aiServiceClient.analyzeCv(
                pdfBytes,
                cv.getFileName(),
                jobText,
                language,
                useLlm);

        // 4. Save job offer
        JobOffer jobOffer = new JobOffer(
                userId,
                findJobTitle(result),
                jobText);

        String detectedLanguage = result.path("job").path("language").asText("");

        if (!detectedLanguage.isBlank()) {
            jobOffer.setDetectedLanguage(detectedLanguage);
        }

        jobOffer = jobOfferRepository.save(jobOffer);

        // 5. Save analysis
        Analysis analysis = new Analysis();

        analysis.setUserId(userId);
        analysis.setCvId(cvId);
        analysis.setJobOfferId(jobOffer.getId());

        JsonNode scoreNode = result.path("score");

        if (scoreNode.isNumber()) {
            analysis.setGlobalScore(
                    scoreNode.decimalValue());
        }

        analysis.setStatus("COMPLETED");
        analysis.setAlgorithmVersion("v1");

        analysis = analysisRepository.save(analysis);

        Long analysisId = analysis.getId();

        // 6. Save matched skills
        List<AnalysisSkill> skills = new ArrayList<>();

        addSkills(
                skills,
                result.path("matched_skills"),
                analysisId,
                "MATCHED");

        // 7. Save missing skills
        addSkills(
                skills,
                result.path("missing_skills"),
                analysisId,
                "MISSING");

        // 8. Save extra CV skills
        JsonNode extraSkills = result.path("extra_skills");

        if (extraSkills.isArray()) {
            for (JsonNode skill : extraSkills) {

                String name = skill.asText();

                if (name.isBlank()) {
                    continue;
                }

                AnalysisSkill analysisSkill = new AnalysisSkill();

                analysisSkill.setAnalysisId(analysisId);
                analysisSkill.setSkillName(name);
                analysisSkill.setCategory(
                        findCvSkillCategory(result, name));
                analysisSkill.setMatchStatus("EXTRA");

                skills.add(analysisSkill);
            }
        }

        analysisSkillRepository.saveAll(skills);

        // 9. Save recommendations
        JsonNode recommendations = result.path("recommendations");

        if (recommendations.isArray()) {

            for (JsonNode item : recommendations) {

                Recommendation recommendation = new Recommendation();

                recommendation.setAnalysisId(analysisId);

                recommendation.setCategory(
                        item.path("category").asText("general"));

                String title = item.path("title").asText("");
                String detail = item.path("detail").asText("");

                String content = title;

                if (!detail.isBlank()) {
                    content = content.isBlank()
                            ? detail
                            : content + "\n" + detail;
                }

                recommendation.setContent(content);

                recommendation.setPriority(
                        item.path("priority").asText("medium"));

                recommendationRepository.save(recommendation);
            }
        }

        // 10. Return original AI response
        return result;
    }

    public List<AnalysisHistoryResponse> getAnalysisHistory(Long userId) {

        List<Analysis> analyses = analysisRepository.findByUserIdOrderByCreatedAtDesc(userId);

        List<AnalysisHistoryResponse> history = new ArrayList<>();

        for (Analysis analysis : analyses) {

            AnalysisHistoryResponse item = new AnalysisHistoryResponse();

            item.setId(analysis.getId());
            item.setCvId(analysis.getCvId());
            item.setJobOfferId(analysis.getJobOfferId());
            item.setGlobalScore(analysis.getGlobalScore());
            item.setStatus(analysis.getStatus());
            item.setCreatedAt(analysis.getCreatedAt());

            cvRepository.findById(analysis.getCvId())
                    .ifPresent(cv -> item.setCvFileName(cv.getFileName()));

            jobOfferRepository.findById(analysis.getJobOfferId())
                    .ifPresent(job -> item.setJobTitle(job.getTitle()));

            history.add(item);
        }

        return history;
    }

    public AnalysisDetailsResponse getAnalysisDetails(
            Long analysisId,
            Long userId) {

        Analysis analysis = analysisRepository
                .findByIdAndUserId(analysisId, userId)
                .orElseThrow(AnalysisNotFoundException::new);

        List<AnalysisSkill> skills =
                analysisSkillRepository.findByAnalysisIdOrderByIdAsc(analysisId);

        return new AnalysisDetailsResponse(
                analysis.getId(),
                cvRepository.findById(analysis.getCvId())
                        .map(Cv::getFileName).orElse(""),
                jobOfferRepository.findById(analysis.getJobOfferId())
                        .map(JobOffer::getTitle).orElse(UNTITLED_JOB),
                analysis.getGlobalScore(),
                analysis.getCreatedAt(),
                skillNames(skills, "MATCHED"),
                skillNames(skills, "MISSING"),
                skillNames(skills, "EXTRA"),
                recommendationRepository
                        .findByAnalysisIdOrderByIdAsc(analysisId)
                        .stream()
                        .map(this::toRecommendationItem)
                        .toList());
    }

    private List<String> skillNames(
            List<AnalysisSkill> skills,
            String matchStatus) {

        return skills.stream()
                .filter(skill -> matchStatus.equals(skill.getMatchStatus()))
                .map(AnalysisSkill::getSkillName)
                .toList();
    }

    // analyze() saves the title on the first line and the detail below it
    private AnalysisDetailsResponse.RecommendationItem toRecommendationItem(
            Recommendation recommendation) {

        String[] parts = recommendation.getContent().split("\n", 2);

        return new AnalysisDetailsResponse.RecommendationItem(
                parts[0],
                parts.length > 1 ? parts[1] : "",
                recommendation.getPriority());
    }

    // Job title detected by the AI service in the job offer
    private String findJobTitle(JsonNode result) {

        JsonNode title = result.path("job").path("title");

        if (!title.isTextual() || title.asText().isBlank()) {
            return UNTITLED_JOB;
        }

        String text = title.asText().strip();

        return text.length() > MAX_TITLE_LENGTH
                ? text.substring(0, MAX_TITLE_LENGTH)
                : text;
    }

    private void addSkills(
            List<AnalysisSkill> skills,
            JsonNode skillArray,
            Long analysisId,
            String matchStatus) {

        if (!skillArray.isArray()) {
            return;
        }

        for (JsonNode skill : skillArray) {

            String name = skill.isTextual()
                    ? skill.asText()
                    : skill.path("name").asText("");

            if (name.isBlank()) {
                continue;
            }

            AnalysisSkill analysisSkill = new AnalysisSkill();

            analysisSkill.setAnalysisId(analysisId);
            analysisSkill.setSkillName(name);

            analysisSkill.setCategory(
                    skill.path("category").asText("other"));

            analysisSkill.setMatchStatus(matchStatus);

            skills.add(analysisSkill);
        }
    }

    private String findCvSkillCategory(
            JsonNode result,
            String skillName) {

        JsonNode cvSkills = result.path("cv").path("skills");

        if (cvSkills.isArray()) {
            for (JsonNode skill : cvSkills) {

                if (skill.path("name").asText("")
                        .equalsIgnoreCase(skillName)) {

                    return skill.path("category").asText("other");
                }
            }
        }

        return "other";
    }
}
