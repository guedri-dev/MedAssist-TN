package com.medassist.backend.controller;

import com.medassist.backend.dto.UpdateProfileRequest;
import com.medassist.backend.dto.UserProfileResponse;
import com.medassist.backend.exception.BadRequestException;
import com.medassist.backend.exception.ResourceNotFoundException;
import com.medassist.backend.exception.UnauthorizedException;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;

    private User getCurrentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || authentication.getName() == null || authentication.getName().isBlank() || "anonymousUser".equals(authentication.getName())) {
            throw new UnauthorizedException("Unauthorized");
        }
        String email = authentication.getName();
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    @GetMapping("/me")
    public ResponseEntity<UserProfileResponse> me() {
        User user = getCurrentUser();
        return ResponseEntity.ok(new UserProfileResponse(user.getId(), user.getName(), user.getEmail(), user.getAge(), user.getRole()));
    }

    @PutMapping("/me")
    public ResponseEntity<UserProfileResponse> updateMe(@RequestBody UpdateProfileRequest request) {
        User user = getCurrentUser();

        if (request.getName() == null || request.getName().isBlank()) {
            throw new BadRequestException("Name is required");
        }
        if (request.getEmail() == null || request.getEmail().isBlank()) {
            throw new BadRequestException("Email is required");
        }

        if (request.getAge() != null) {
            if (request.getAge() < 1 || request.getAge() > 150) {
                throw new BadRequestException("Age must be between 1 and 150");
            }
        }

        String newEmail = request.getEmail().trim();
        if (userRepository.existsByEmailAndIdNot(newEmail, user.getId())) {
            throw new BadRequestException("Email already exists");
        }

        user.setName(request.getName().trim());
        user.setEmail(newEmail);
        user.setAge(request.getAge());

        User saved = userRepository.save(user);
        return ResponseEntity.ok(new UserProfileResponse(saved.getId(), saved.getName(), saved.getEmail(), saved.getAge(), saved.getRole()));
    }
}
