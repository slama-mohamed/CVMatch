package com.cvmatch.api.service;

import com.cvmatch.api.dto.AnalysisDetailsResponse;
import com.cvmatch.api.entity.*;
import com.cvmatch.api.exception.AnalysisNotFoundException;
import com.cvmatch.api.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.ArgumentCaptor;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class AiAnalysisServiceTest {

    private static final Long USER_ID = 1L;

    private final CvRepository cvs = mock(CvRepository.class);
    private final AiServiceClient ai = mock(AiServiceClient.class);
    private final JobOfferRepository jobs = mock(JobOfferRepository.class);
    private final AnalysisRepository analyses = mock(AnalysisRepository.class);
    private final AnalysisSkillRepository skills =
            mock(AnalysisSkillRepository.class);
    private final RecommendationRepository recommendations =
            mock(RecommendationRepository.class);

    private final AiAnalysisService service = new AiAnalysisService(
            cvs, ai, jobs, analyses, skills, recommendations);

    @TempDir
    Path folder;

    @BeforeEach
    void setUp() throws Exception {
        Path pdf = Files.write(folder.resolve("cv.pdf"), new byte[] {1});
        Cv cv = new Cv("cv.pdf", pdf.toString(), new User());

        when(cvs.findById(2L)).thenReturn(Optional.of(cv));
        when(cvs.findByIdAndUserIdAndDeletedAtIsNull(2L, USER_ID))
                .thenReturn(Optional.of(cv));
        when(jobs.save(any())).thenAnswer(call -> call.getArgument(0));
        when(analyses.save(any())).thenAnswer(call -> call.getArgument(0));
    }

    @Test
    void returnsTheSavedSkillsAndRecommendations() {
        Analysis analysis = new Analysis();
        analysis.setCvId(2L);
        analysis.setJobOfferId(3L);
        analysis.setGlobalScore(new BigDecimal("78.00"));
        when(analyses.findByIdAndUserId(9L, USER_ID))
                .thenReturn(Optional.of(analysis));
        when(jobs.findById(3L)).thenReturn(Optional.of(
                new JobOffer(USER_ID, "Flutter Developer", "text")));
        when(skills.findByAnalysisIdOrderByIdAsc(9L)).thenReturn(List.of(
                skill("Dart", "MATCHED"),
                skill("Docker", "MISSING"),
                skill("Linux", "EXTRA")));
        when(recommendations.findByAnalysisIdOrderByIdAsc(9L))
                .thenReturn(List.of(
                        recommendation("Learn Docker\nFirst line.\nSecond line."),
                        recommendation("Only a title")));

        AnalysisDetailsResponse details =
                service.getAnalysisDetails(9L, USER_ID);

        assertEquals("cv.pdf", details.cvFileName());
        assertEquals("Flutter Developer", details.jobTitle());
        assertEquals(List.of("Dart"), details.matchedSkills());
        assertEquals(List.of("Docker"), details.missingSkills());
        assertEquals(List.of("Linux"), details.extraSkills());
        assertEquals("Learn Docker",
                details.recommendations().getFirst().title());
        assertEquals("First line.\nSecond line.",
                details.recommendations().getFirst().detail());
        assertEquals("", details.recommendations().getLast().detail());
    }

    @Test
    void refusesAnAnalysisOfAnotherUser() {
        when(analyses.findByIdAndUserId(9L, USER_ID))
                .thenReturn(Optional.empty());

        assertThrows(AnalysisNotFoundException.class,
                () -> service.getAnalysisDetails(9L, USER_ID));
        verifyNoInteractions(skills, recommendations);
    }

    @Test
    void savesTheJobTitleFoundByTheAi() throws Exception {
        assertEquals("Flutter Developer",
                savedTitle("{\"job\":{\"title\":\" Flutter Developer \"}}"));
    }

    @Test
    void usesADefaultTitleWhenTheAiFindsNone() throws Exception {
        assertEquals("Untitled job offer",
                savedTitle("{\"job\":{\"title\":null}}"));
    }

    @Test
    void shortensAVeryLongTitle() throws Exception {
        assertEquals(255, savedTitle(
                "{\"job\":{\"title\":\"" + "a".repeat(300) + "\"}}").length());
    }

    private String savedTitle(String aiResult) throws Exception {
        when(ai.analyzeCv(any(), any(), any(), any(), anyBoolean()))
                .thenReturn(new JsonMapper().readTree(aiResult));

        service.analyze(2L, USER_ID, "A long enough job offer", "en", false);

        ArgumentCaptor<JobOffer> saved = ArgumentCaptor.forClass(JobOffer.class);
        verify(jobs).save(saved.capture());
        return saved.getValue().getTitle();
    }

    private static AnalysisSkill skill(String name, String status) {
        AnalysisSkill skill = new AnalysisSkill();
        skill.setSkillName(name);
        skill.setMatchStatus(status);
        return skill;
    }

    private static Recommendation recommendation(String content) {
        Recommendation recommendation = new Recommendation();
        recommendation.setContent(content);
        recommendation.setPriority("high");
        return recommendation;
    }
}
