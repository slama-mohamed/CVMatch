
package com.cvmatch.api.service;

import com.cvmatch.api.dto.CvResponse;
import com.cvmatch.api.entity.Cv;
import com.cvmatch.api.entity.User;
import com.cvmatch.api.repository.CvRepository;
import com.cvmatch.api.repository.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class CvService {

    private final CvRepository cvRepository;
    private final UserRepository userRepository;
    private final FileStorageService fileStorageService;

    public CvService(
            CvRepository cvRepository,
            UserRepository userRepository,
            FileStorageService fileStorageService) {

        this.cvRepository = cvRepository;
        this.userRepository = userRepository;
        this.fileStorageService = fileStorageService;
    }

    // Get all active CVs of the authenticated user
    public List<CvResponse> getUserCvs(String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("User not found"));

        return cvRepository
                .findByUserIdAndDeletedAtIsNull(user.getId())
                .stream()
                .map(cv -> new CvResponse(
                        cv.getId(),
                        cv.getFileName(),
                        cv.getUploadedAt()
                ))
                .toList();
    }

    // Upload a new CV
    @Transactional
    public CvResponse uploadCv(String email, MultipartFile file) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("User not found"));

        fileStorageService.validatePdfFile(file);

        String filePath = fileStorageService.storeFile(file);

        try {
            Cv cv = new Cv(
                    file.getOriginalFilename(),
                    filePath,
                    user
            );

            Cv savedCv = cvRepository.save(cv);

            return new CvResponse(
                    savedCv.getId(),
                    savedCv.getFileName(),
                    savedCv.getUploadedAt()
            );

        } catch (RuntimeException e) {
            fileStorageService.deleteFile(filePath);
            throw e;
        }
    }

    // Soft delete a CV
    @Transactional
    public void deleteCv(Long cvId, String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RuntimeException("User not found"));

        Cv cv = cvRepository
                .findByIdAndUserIdAndDeletedAtIsNull(
                        cvId, user.getId()
                )
                .orElseThrow(() ->
                        new RuntimeException("CV not found"));

        cv.setDeletedAt(LocalDateTime.now());

        cvRepository.save(cv);
    }
}
