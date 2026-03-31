package com.medassist.backend.service;

import com.medassist.backend.dto.MedicationRequest;
import com.medassist.backend.exception.ResourceNotFoundException;
import com.medassist.backend.model.Medication;
import com.medassist.backend.model.Notification;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.MedicationRepository;
import com.medassist.backend.repository.NotificationRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class MedicationService {

    private final MedicationRepository medicationRepository;
    private final UserRepository userRepository;
    private final NotificationRepository notificationRepository;

    private User getCurrentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String email = authentication.getName();
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    @Transactional(readOnly = true)
    public List<Medication> list() {
        User user = getCurrentUser();
        return medicationRepository.findByUserId(user.getId());
    }

    @Transactional
    public Medication create(MedicationRequest request) {
        User user = getCurrentUser();

        Medication medication = Medication.builder()
                .name(request.getName())
                .dose(request.getDose())
                .time(request.getTime() == null ? null : LocalTime.parse(request.getTime()))
                .frequency(request.getFrequency())
                .user(user)
                .build();

        Medication saved = medicationRepository.save(medication);

        Notification n = Notification.builder()
                .type("MEDICATION")
                .title("Médicament ajouté")
                .body(saved.getName() == null ? "Nouveau médicament" : ("Vous avez ajouté: " + saved.getName()))
                .read(false)
                .user(user)
                .build();
        notificationRepository.save(n);

        return saved;
    }

    @Transactional
    public Medication update(Long id, MedicationRequest request) {
        User user = getCurrentUser();
        Medication medication = medicationRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Medication not found"));

        if (medication.getUser() == null || !user.getId().equals(medication.getUser().getId())) {
            throw new ResourceNotFoundException("Medication not found");
        }

        medication.setName(request.getName());
        medication.setDose(request.getDose());
        medication.setTime(request.getTime() == null ? null : LocalTime.parse(request.getTime()));
        medication.setFrequency(request.getFrequency());

        return medicationRepository.save(medication);
    }

    @Transactional
    public void delete(Long id) {
        User user = getCurrentUser();
        Medication medication = medicationRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Medication not found"));

        if (medication.getUser() == null || !user.getId().equals(medication.getUser().getId())) {
            throw new ResourceNotFoundException("Medication not found");
        }

        medicationRepository.deleteById(id);
    }
}
