
package com.cvmatch.api.controller;

import com.cvmatch.api.dto.CvResponse;
import com.cvmatch.api.service.CvService;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/cvs")
public class CvController {

    private final CvService cvService;

    public CvController(CvService cvService) {
        this.cvService = cvService;
    }

    // Get all CVs of the authenticated user
    @GetMapping
    public ResponseEntity<List<CvResponse>> getMyCvs(
            Authentication authentication) {

        String email = authentication.getName();

        return ResponseEntity.ok(
                cvService.getUserCvs(email)
        );
    }

    // Upload a new CV
    @PostMapping("/upload")
    public ResponseEntity<CvResponse> uploadCv(
            @RequestParam("file") MultipartFile file,
            Authentication authentication) {

        String email = authentication.getName();

        CvResponse response = cvService.uploadCv(email, file);

        return ResponseEntity.ok(response);
    }

    // Delete a CV
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteCv(
            @PathVariable Long id,
            Authentication authentication) {

        String email = authentication.getName();

        cvService.deleteCv(id, email);

        return ResponseEntity.noContent().build();
    }
}
