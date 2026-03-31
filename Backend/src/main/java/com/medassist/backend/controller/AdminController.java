package com.medassist.backend.controller;

import com.medassist.backend.dto.AdminAppointmentItem;
import com.medassist.backend.dto.AdminMedicationItem;
import com.medassist.backend.dto.AdminUserResponse;
import com.medassist.backend.dto.AdminUserAppointmentsResponse;
import com.medassist.backend.dto.AdminUserMedicationsResponse;
import com.medassist.backend.dto.AdminUpdateUserRequest;
import com.medassist.backend.dto.UpdateUserRoleRequest;
import com.medassist.backend.exception.BadRequestException;
import com.medassist.backend.exception.ResourceNotFoundException;
import com.medassist.backend.model.Appointment;
import com.medassist.backend.model.Medication;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.AppointmentRepository;
import com.medassist.backend.repository.MedicationRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final UserRepository userRepository;
    private final MedicationRepository medicationRepository;
    private final AppointmentRepository appointmentRepository;

    @GetMapping("/users")
    public ResponseEntity<List<AdminUserResponse>> listUsers() {
        List<AdminUserResponse> res = userRepository.findAll().stream()
                .map(u -> new AdminUserResponse(u.getId(), u.getName(), u.getEmail(), u.getAge(), u.getRole()))
                .toList();
        return ResponseEntity.ok(res);
    }

    @PutMapping("/users/{id}/role")
    public ResponseEntity<AdminUserResponse> updateUserRole(
            @PathVariable Long id,
            @RequestBody UpdateUserRoleRequest request
    ) {
        if (request.getRole() == null || request.getRole().isBlank()) {
            throw new BadRequestException("Role is required");
        }

        String role = request.getRole().trim().toUpperCase();
        if (!role.equals("USER") && !role.equals("ADMIN")) {
            throw new BadRequestException("Role must be USER or ADMIN");
        }

        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        user.setRole(role);
        User saved = userRepository.save(user);

        return ResponseEntity.ok(new AdminUserResponse(saved.getId(), saved.getName(), saved.getEmail(), saved.getAge(), saved.getRole()));
    }

    @PutMapping("/users/{id}")
    public ResponseEntity<AdminUserResponse> updateUser(
            @PathVariable Long id,
            @RequestBody AdminUpdateUserRequest request
    ) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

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
        return ResponseEntity.ok(new AdminUserResponse(saved.getId(), saved.getName(), saved.getEmail(), saved.getAge(), saved.getRole()));
    }

    @DeleteMapping("/users/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        String role = user.getRole() == null ? "USER" : user.getRole();
        if ("ADMIN".equalsIgnoreCase(role)) {
            long admins = userRepository.countByRole("ADMIN");
            if (admins <= 1) {
                throw new BadRequestException("Cannot delete the last admin");
            }
        }

        userRepository.delete(user);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/data/medications")
    public ResponseEntity<List<AdminUserMedicationsResponse>> allMedications() {
        List<User> users = userRepository.findAll();
        List<Medication> meds = medicationRepository.findAll();

        List<AdminUserMedicationsResponse> res = users.stream().map(u -> {
            List<AdminMedicationItem> items = meds.stream()
                    .filter(m -> m.getUser() != null && u.getId().equals(m.getUser().getId()))
                    .map(m -> new AdminMedicationItem(
                            m.getId(),
                            m.getName(),
                            m.getDose(),
                            m.getTime() == null ? null : m.getTime().toString(),
                            m.getFrequency()
                    ))
                    .toList();

            return new AdminUserMedicationsResponse(
                    u.getId(),
                    u.getName(),
                    u.getEmail(),
                    u.getAge(),
                    items
            );
        }).toList();

        return ResponseEntity.ok(res);
    }

    @GetMapping("/data/appointments")
    public ResponseEntity<List<AdminUserAppointmentsResponse>> allAppointments() {
        List<User> users = userRepository.findAll();
        List<Appointment> appts = appointmentRepository.findAll();

        List<AdminUserAppointmentsResponse> res = users.stream().map(u -> {
            List<AdminAppointmentItem> items = appts.stream()
                    .filter(a -> a.getUser() != null && u.getId().equals(a.getUser().getId()))
                    .map(a -> new AdminAppointmentItem(
                            a.getId(),
                            a.getDoctor(),
                            a.getSpecialty(),
                            a.getDate() == null ? null : a.getDate().toString(),
                            a.getTime() == null ? null : a.getTime().toString(),
                            a.getLocation(),
                            a.getNotes()
                    ))
                    .toList();

            return new AdminUserAppointmentsResponse(
                    u.getId(),
                    u.getName(),
                    u.getEmail(),
                    u.getAge(),
                    items
            );
        }).toList();

        return ResponseEntity.ok(res);
    }
}
