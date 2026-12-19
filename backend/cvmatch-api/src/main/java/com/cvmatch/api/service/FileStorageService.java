
package com.cvmatch.api.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

@Service
public class FileStorageService {

    private final Path uploadPath;

    public FileStorageService(
            @Value("${cvmatch.upload.dir}") String uploadDir) {

        this.uploadPath = Paths.get(uploadDir)
                .toAbsolutePath()
                .normalize();

        try {
            Files.createDirectories(this.uploadPath);
        } catch (IOException e) {
            throw new RuntimeException(
                    "Could not create CV storage directory", e);
        }
    }

    // Store the PDF file
    public String storeFile(MultipartFile file) {

        String extension = getExtension(file.getOriginalFilename());

        String uniqueFileName = UUID.randomUUID()
                + "." + extension;

        Path targetPath = uploadPath.resolve(uniqueFileName)
                .normalize();

        if (!targetPath.startsWith(uploadPath)) {
            throw new IllegalArgumentException("Invalid file path");
        }

        try {
            Files.copy(
                    file.getInputStream(),
                    targetPath,
                    StandardCopyOption.REPLACE_EXISTING
            );

            return targetPath.toString();

        } catch (IOException e) {
            throw new RuntimeException(
                    "Could not store CV file", e);
        }
    }

    // Validate the uploaded PDF
    public void validatePdfFile(MultipartFile file) {

        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException(
                    "Please select a file");
        }

        String fileName = file.getOriginalFilename();

        if (fileName == null ||
                !fileName.toLowerCase().endsWith(".pdf")) {
            throw new IllegalArgumentException(
                    "Only PDF files are allowed");
        }

        if (!"application/pdf".equalsIgnoreCase(
                file.getContentType())) {
            throw new IllegalArgumentException(
                    "Invalid PDF content type");
        }

        // Maximum file size: 10 MB
        if (file.getSize() > 10 * 1024 * 1024) {
            throw new IllegalArgumentException(
                    "File size must not exceed 10 MB");
        }

        // Verify the actual PDF signature
        validatePdfSignature(file);
    }

    // Verify that the file really starts with %PDF-
    private void validatePdfSignature(MultipartFile file) {

        try (var inputStream = file.getInputStream()) {

            byte[] signature = new byte[5];

            if (inputStream.read(signature) != 5) {
                throw new IllegalArgumentException(
                        "Invalid PDF file");
            }

            String header = new String(
                    signature,
                    StandardCharsets.US_ASCII
            );

            if (!header.equals("%PDF-")) {
                throw new IllegalArgumentException(
                        "The uploaded file is not a valid PDF");
            }

        } catch (IOException e) {
            throw new RuntimeException(
                    "Could not validate PDF file", e);
        }
    }

    // Delete the stored file
    public void deleteFile(String filePath) {

        try {
            Files.deleteIfExists(Paths.get(filePath));
        } catch (IOException e) {
            throw new RuntimeException(
                    "Could not delete CV file", e);
        }
    }

    // Extract the file extension
    private String getExtension(String fileName) {

        if (fileName == null || !fileName.contains(".")) {
            throw new IllegalArgumentException(
                    "Invalid file name");
        }

        return fileName.substring(
                fileName.lastIndexOf('.') + 1
        ).toLowerCase();
    }
}
