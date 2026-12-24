
package com.cvmatch.api.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.client.RestClient;

@Configuration
public class AiServiceConfig {

    @Value("${ai.service.url}")
    private String aiServiceUrl;

    @Value("${ai.service.api-key:}")
    private String aiServiceApiKey;

    @Bean
    public RestClient aiRestClient() {
        return RestClient.builder()
                .baseUrl(aiServiceUrl)
                .defaultHeaders(headers -> {
                    if (aiServiceApiKey != null && !aiServiceApiKey.isBlank()) {
                        headers.set("X-API-Key", aiServiceApiKey);
                    }
                })
                .build();
    }
}
