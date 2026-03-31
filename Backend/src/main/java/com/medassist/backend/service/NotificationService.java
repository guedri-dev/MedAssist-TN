package com.medassist.backend.service;

import com.medassist.backend.dto.NotificationResponse;
import com.medassist.backend.exception.ResourceNotFoundException;
import com.medassist.backend.exception.UnauthorizedException;
import com.medassist.backend.model.Notification;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.NotificationRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notificationRepository;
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

    @Transactional(readOnly = true)
    public List<NotificationResponse> listMine() {
        User user = getCurrentUser();
        return notificationRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public long unreadCount() {
        User user = getCurrentUser();
        return notificationRepository.countByUserIdAndReadFalse(user.getId());
    }

    @Transactional
    public void markRead(Long notificationId) {
        User user = getCurrentUser();
        Notification n = notificationRepository.findById(notificationId)
                .orElseThrow(() -> new ResourceNotFoundException("Notification not found"));

        if (n.getUser() == null || !user.getId().equals(n.getUser().getId())) {
            throw new ResourceNotFoundException("Notification not found");
        }

        n.setRead(true);
        notificationRepository.save(n);
    }

    @Transactional
    public int markAllRead() {
        User user = getCurrentUser();
        return notificationRepository.markAllRead(user.getId());
    }

    @Transactional
    public NotificationResponse createForCurrentUser(String type, String title, String body) {
        User user = getCurrentUser();
        Notification n = Notification.builder()
                .type(type == null || type.isBlank() ? "INFO" : type)
                .title(title)
                .body(body)
                .read(false)
                .user(user)
                .build();
        Notification saved = notificationRepository.save(n);
        return toResponse(saved);
    }

    private NotificationResponse toResponse(Notification n) {
        return new NotificationResponse(
                n.getId(),
                n.getTitle(),
                n.getBody(),
                n.getType(),
                n.isRead(),
                n.getCreatedAt()
        );
    }
}
