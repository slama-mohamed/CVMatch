
package com.cvmatch.api.controller;

import com.cvmatch.api.dto.AiAnalysisRequest;
import com.cvmatch.api.dto.AnalysisDetailsResponse;
import com.cvmatch.api.dto.AnalysisHistoryResponse;
import com.cvmatch.api.entity.User;
import com.cvmatch.api.repository.UserRepository;
import com.cvmatch.api.service.AiAnalysisService;

import tools.jackson.databind.JsonNode;

import jakarta.validation.Valid;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/api/analyses")
public class AiAnalysisController {

        private final AiAnalysisService aiAnalysisService;
        private final UserRepository userRepository;

        public AiAnalysisController(
                        AiAnalysisService aiAnalysisService,
                        UserRepository userRepository) {
                this.aiAnalysisService = aiAnalysisService;
                this.userRepository = userRepository;
        }

        @PostMapping
        public ResponseEntity<JsonNode> analyze(
                        @Valid @RequestBody AiAnalysisRequest request,
                        Authentication authentication) throws IOException {

                // Get connected user's email from JWT authentication
                String email = authentication.getName();

                // Find connected user
                User user = userRepository.findByEmail(email)
                                .orElseThrow(() -> new RuntimeException("User not found"));

                // Run AI analysis
                JsonNode result = aiAnalysisService.analyze(
                                request.getCvId(),
                                user.getId(),
                                request.getJobText(),
                                request.getLanguage(),
                                request.isUseLlm());

                return ResponseEntity.ok(result);
        }

        @GetMapping
        public ResponseEntity<List<AnalysisHistoryResponse>> getHistory(
                        Authentication authentication) {

                String email = authentication.getName();

                User user = userRepository.findByEmail(email)
                                .orElseThrow(() -> new RuntimeException("User not found"));

                List<AnalysisHistoryResponse> history = aiAnalysisService.getAnalysisHistory(user.getId());

                return ResponseEntity.ok(history);
        }

        @GetMapping("/{id}")
        public ResponseEntity<AnalysisDetailsResponse> getDetails(
                        @PathVariable Long id,
                        Authentication authentication) {

                User user = userRepository.findByEmail(authentication.getName())
                                .orElseThrow(() -> new RuntimeException("User not found"));

                return ResponseEntity.ok(
                                aiAnalysisService.getAnalysisDetails(id, user.getId()));
        }

}
