package com.cvmatch.api.config;

import org.apache.hc.client5.http.impl.classic.HttpClients;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.HttpComponentsClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

@Configuration
public class AiServiceConfig {

    @Value("${ai.service.url}")
    private String aiServiceUrl;

    @Value("${ai.service.api-key:}")
    private String aiServiceApiKey;

    @Bean
    public RestClient aiRestClient() {

        var httpClient = HttpClients.createDefault();

        var requestFactory =
                new HttpComponentsClientHttpRequestFactory(httpClient);

        return RestClient.builder()
                .baseUrl(aiServiceUrl)
                .requestFactory(requestFactory)
                .defaultHeaders(headers -> {
                    if (aiServiceApiKey != null && !aiServiceApiKey.isBlank()) {
                        headers.set("X-API-Key", aiServiceApiKey);
                    }
                })
                .build();
    }
}