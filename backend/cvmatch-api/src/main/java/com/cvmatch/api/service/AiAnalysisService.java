
package com.cvmatch.api.service;

import com.cvmatch.api.entity.Cv;
import com.cvmatch.api.repository.CvRepository;

import tools.jackson.databind.JsonNode;

import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

@Service
public class AiAnalysisService {

    private final CvRepository cvRepository;
    private final AiServiceClient aiServiceClient;

    public AiAnalysisService(
            CvRepository cvRepository,
            AiServiceClient aiServiceClient
    ) {
        this.cvRepository = cvRepository;
        this.aiServiceClient = aiServiceClient;
    }

    public JsonNode analyze(
            Long cvId,
            Long userId,
            String jobText,
            String language,
            boolean useLlm
    ) throws IOException {

        // 1. Verify that the CV belongs to the connected user
        Cv cv = cvRepository
                .findByIdAndUserIdAndDeletedAtIsNull(cvId, userId)
                .orElseThrow(() ->
                        new RuntimeException("CV not found"));

        // 2. Get the PDF path
        Path pdfPath = Path.of(cv.getFilePath());

        // 3. Verify that the file exists
        if (!Files.exists(pdfPath)) {
            throw new RuntimeException("CV file not found");
        }

        // 4. Read the PDF
        byte[] pdfBytes = Files.readAllBytes(pdfPath);

        // 5. Send the PDF to the AI service
        return aiServiceClient.analyzeCv(
                pdfBytes,
                cv.getFileName(),
                jobText,
                language,
                useLlm
        );
    }
}
