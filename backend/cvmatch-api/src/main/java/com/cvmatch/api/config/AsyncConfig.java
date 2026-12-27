package com.cvmatch.api.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableAsync;

// Lets @Async methods run in the background
@Configuration
@EnableAsync
public class AsyncConfig {
}
