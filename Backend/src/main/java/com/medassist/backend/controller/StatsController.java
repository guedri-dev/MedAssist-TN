package com.medassist.backend.controller;

import com.medassist.backend.dto.StatsResponse;
import com.medassist.backend.exception.ResourceNotFoundException;
import com.medassist.backend.exception.UnauthorizedException;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.AppointmentRepository;
import com.medassist.backend.repository.MedicationRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/stats")
@RequiredArgsConstructor
public class StatsController {

    private final UserRepository userRepository;
    private final MedicationRepository medicationRepository;
    private final AppointmentRepository appointmentRepository;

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
    public ResponseEntity<StatsResponse> me() {
        User user = getCurrentUser();
        long meds = medicationRepository.countByUserId(user.getId());
        long appts = appointmentRepository.countByUserId(user.getId());
        return ResponseEntity.ok(new StatsResponse(0, 0, meds, appts));
    }

    @GetMapping("/admin")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<StatsResponse> admin() {
        long users = userRepository.count();
        long admins = userRepository.countByRole("ADMIN");
        long meds = medicationRepository.count();
        long appts = appointmentRepository.count();
        return ResponseEntity.ok(new StatsResponse(users, admins, meds, appts));
    }
}
