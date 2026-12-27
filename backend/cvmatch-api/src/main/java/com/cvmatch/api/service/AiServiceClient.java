
package com.cvmatch.api.service;

import tools.jackson.databind.JsonNode;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.MultiValueMap;
import org.springframework.http.client.MultipartBodyBuilder;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

@Service
public class AiServiceClient {

    private static final Logger log =
            LoggerFactory.getLogger(AiServiceClient.class);

    private final RestClient aiRestClient;

    public AiServiceClient(RestClient aiRestClient) {
        this.aiRestClient = aiRestClient;
    }

    public JsonNode analyzeCv(
            byte[] pdfBytes,
            String fileName,
            String jobText,
            String language,
            boolean useLlm) {

        ByteArrayResource pdfResource = new ByteArrayResource(pdfBytes) {
            @Override
            public String getFilename() {
                return fileName;
            }
        };

        MultipartBodyBuilder builder = new MultipartBodyBuilder();

        builder.part("file", pdfResource)
                .contentType(MediaType.APPLICATION_PDF)
                .filename(fileName);

        builder.part("job_text", jobText);

        if (language != null
                && !language.isBlank()
                && !language.equalsIgnoreCase("auto")) {
            builder.part("lang", language);
        }

        builder.part("use_llm", String.valueOf(useLlm));

        MultiValueMap<String, org.springframework.http.HttpEntity<?>> body = builder.build();

        try {
            return aiRestClient.post()
                    .uri("/api/v1/match")
                    .body(body)
                    .retrieve()
                    .body(JsonNode.class);

        } catch (RestClientResponseException exception) {
            log.warn("AI service error {}: {}",
                    exception.getStatusCode(),
                    exception.getResponseBodyAsString());

            throw exception;
        }
    }
}
