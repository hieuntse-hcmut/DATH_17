package com.smartcampus.backend.learningcontent.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;

@Service
public class MaterialFileStorage {
    private static final long MAX_FILE_BYTES = 20L * 1024 * 1024;
    private static final Map<String, String> TYPES = Map.of(
            "pdf", "PDF", "docx", "DOCX", "pptx", "PPTX",
            "png", "IMAGE", "jpg", "IMAGE", "jpeg", "IMAGE"
    );

    private final Path root;

    public MaterialFileStorage(@Value("${app.material-storage-dir:./data/materials}") String directory) {
        root = Path.of(directory).toAbsolutePath().normalize();
    }

    public record StoredFile(String url, String type) {}

    public StoredFile store(MultipartFile file) {
        if (file == null || file.isEmpty() || file.getSize() > MAX_FILE_BYTES) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "File must be 1 byte to 20 MB");
        }
        String original = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String extension = original.contains(".")
                ? original.substring(original.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT) : "";
        String type = TYPES.get(extension);
        if (type == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unsupported file extension");
        }
        try (InputStream input = file.getInputStream()) {
            byte[] signature = input.readNBytes(8);
            if (!validSignature(extension, signature)) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "File contents do not match its extension");
            }
        } catch (IOException ex) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Cannot read uploaded file", ex);
        }
        String id = UUID.randomUUID() + "." + extension;
        try {
            Files.createDirectories(root);
            Path temporary = Files.createTempFile(root, "upload-", ".tmp");
            try {
                file.transferTo(temporary);
                Files.move(temporary, root.resolve(id), StandardCopyOption.ATOMIC_MOVE);
            } finally {
                Files.deleteIfExists(temporary);
            }
        } catch (IOException ex) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Cannot store uploaded file", ex);
        }
        return new StoredFile("uploaded:" + id, type);
    }

    public Resource open(String reference) {
        String name = validatedName(reference);
        try {
            Path file = root.resolve(name).normalize();
            if (!file.startsWith(root) || !Files.isRegularFile(file)) {
                throw new ResponseStatusException(HttpStatus.NOT_FOUND, "File not found");
            }
            return new UrlResource(file.toUri());
        } catch (java.net.MalformedURLException ex) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "File not found", ex);
        }
    }

    public void delete(String reference) {
        if (reference == null || !reference.startsWith("uploaded:")) return;
        try {
            Files.deleteIfExists(root.resolve(validatedName(reference)));
        } catch (IOException ignored) {
            // The database operation must not fail due to an orphan cleanup error.
        }
    }

    private String validatedName(String reference) {
        if (reference == null || !reference.matches("uploaded:[a-f0-9\\-]{36}\\.(pdf|docx|pptx|png|jpg|jpeg)")) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Uploaded file not found");
        }
        return reference.substring("uploaded:".length());
    }

    private boolean validSignature(String extension, byte[] data) {
        if (data.length < 4) return false;
        if ("pdf".equals(extension)) return data[0] == '%' && data[1] == 'P' && data[2] == 'D' && data[3] == 'F';
        if ("png".equals(extension)) return (data[0] & 255) == 137 && data[1] == 'P' && data[2] == 'N' && data[3] == 'G';
        if ("jpg".equals(extension) || "jpeg".equals(extension)) return (data[0] & 255) == 255 && (data[1] & 255) == 216;
        return data[0] == 'P' && data[1] == 'K' && data[2] == 3 && data[3] == 4;
    }
}
