
package com.cvmatch.api.service;

import tools.jackson.databind.JsonNode;

import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.MultiValueMap;
import org.springframework.http.client.MultipartBodyBuilder;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

@Service
public class AiServiceClient {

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

            System.out.println("========== MULTIPART DEBUG ==========");
            System.out.println("PDF bytes: " + pdfBytes.length);
            System.out.println("Filename: " + fileName);
            System.out.println("Job text length: " + jobText.length());
            System.out.println("Multipart fields: " + body.keySet());
            System.out.println("Content-Type: multipart/form-data");
            System.out.println("=====================================");

            return aiRestClient.post()
                    .uri("/api/v1/match")
                    .body(body)
                    .retrieve()
                    .body(JsonNode.class);

        } catch (RestClientResponseException exception) {

            System.err.println("========== AI SERVICE ERROR ==========");
            System.err.println("HTTP STATUS: " + exception.getStatusCode());
            System.err.println("RESPONSE: " + exception.getResponseBodyAsString());
            System.err.println("======================================");

            throw exception;
        }
    }
}
