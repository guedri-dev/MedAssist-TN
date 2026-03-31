package com.medassist.backend.service;

import com.medassist.backend.dto.AppointmentRequest;
import com.medassist.backend.exception.ResourceNotFoundException;
import com.medassist.backend.exception.UnauthorizedException;
import com.medassist.backend.model.Appointment;
import com.medassist.backend.model.Notification;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.AppointmentRepository;
import com.medassist.backend.repository.NotificationRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AppointmentService {

    private final AppointmentRepository appointmentRepository;
    private final UserRepository userRepository;
    private final NotificationRepository notificationRepository;

    private User getCurrentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || authentication.getName() == null || authentication.getName().isBlank() || "anonymousUser".equals(authentication.getName())) {
            throw new UnauthorizedException("Unauthorized");
        }
        String email = authentication.getName();
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    @Transactional(readOnly = true)
    public List<Appointment> list() {
        User user = getCurrentUser();
        return appointmentRepository.findByUserId(user.getId());
    }

    @Transactional
    public Appointment create(AppointmentRequest request) {
        User user = getCurrentUser();

        Appointment appointment = Appointment.builder()
                .doctor(request.getDoctor())
                .specialty(request.getSpecialty())
                .date(request.getDate() == null ? null : LocalDate.parse(request.getDate()))
                .time(request.getTime() == null ? null : LocalTime.parse(request.getTime()))
                .location(request.getLocation())
                .notes(request.getNotes())
                .user(user)
                .build();

        Appointment saved = appointmentRepository.save(appointment);

        Notification n = Notification.builder()
                .type("APPOINTMENT")
                .title("Rendez-vous ajouté")
                .body(saved.getDoctor() == null ? "Nouveau rendez-vous" : ("RDV avec: " + saved.getDoctor()))
                .read(false)
                .user(user)
                .build();
        notificationRepository.save(n);

        return saved;
    }

    @Transactional
    public Appointment update(Long id, AppointmentRequest request) {
        User user = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found"));

        if (appointment.getUser() == null || !user.getId().equals(appointment.getUser().getId())) {
            throw new ResourceNotFoundException("Appointment not found");
        }

        appointment.setDoctor(request.getDoctor());
        appointment.setSpecialty(request.getSpecialty());
        appointment.setDate(request.getDate() == null ? null : LocalDate.parse(request.getDate()));
        appointment.setTime(request.getTime() == null ? null : LocalTime.parse(request.getTime()));
        appointment.setLocation(request.getLocation());
        appointment.setNotes(request.getNotes());

        return appointmentRepository.save(appointment);
    }

    @Transactional
    public void delete(Long id) {
        User user = getCurrentUser();
        Appointment appointment = appointmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found"));

        if (appointment.getUser() == null || !user.getId().equals(appointment.getUser().getId())) {
            throw new ResourceNotFoundException("Appointment not found");
        }

        appointmentRepository.deleteById(id);
    }
}
