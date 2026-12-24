
package com.cvmatch.api.service;

import tools.jackson.databind.JsonNode;

import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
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
            boolean useLlm
    ) {

        ByteArrayResource pdfResource = new ByteArrayResource(pdfBytes) {
            @Override
            public String getFilename() {
                return fileName;
            }
        };

        HttpHeaders fileHeaders = new HttpHeaders();
        fileHeaders.setContentType(MediaType.APPLICATION_PDF);

        HttpEntity<ByteArrayResource> fileEntity =
                new HttpEntity<>(pdfResource, fileHeaders);

        MultiValueMap<String, Object> body =
                new LinkedMultiValueMap<>();

        body.add("file", fileEntity);
        body.add("job_text", jobText);

        if (language != null
                && !language.isBlank()
                && !language.equalsIgnoreCase("auto")) {
            body.add("lang", language);
        }

        body.add("use_llm", String.valueOf(useLlm));

        try {

            return aiRestClient.post()
                    .uri("/api/v1/match")
                    .contentType(MediaType.MULTIPART_FORM_DATA)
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
