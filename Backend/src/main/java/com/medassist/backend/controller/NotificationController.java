package com.medassist.backend.controller;

import com.medassist.backend.dto.MessageResponse;
import com.medassist.backend.dto.NotificationResponse;
import com.medassist.backend.dto.UnreadCountResponse;
import com.medassist.backend.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationService notificationService;

    @GetMapping
    public ResponseEntity<List<NotificationResponse>> listMine() {
        return ResponseEntity.ok(notificationService.listMine());
    }

    @GetMapping("/unread-count")
    public ResponseEntity<UnreadCountResponse> unreadCount() {
        return ResponseEntity.ok(new UnreadCountResponse(notificationService.unreadCount()));
    }

    @PostMapping("/{id}/read")
    public ResponseEntity<MessageResponse> markRead(@PathVariable Long id) {
        notificationService.markRead(id);
        return ResponseEntity.ok(new MessageResponse("OK"));
    }

    @PostMapping("/read-all")
    public ResponseEntity<MessageResponse> markAllRead() {
        notificationService.markAllRead();
        return ResponseEntity.ok(new MessageResponse("OK"));
    }

    // Optional helper endpoint to create a notification for current user (useful for testing)
    @PostMapping("/test")
    public ResponseEntity<NotificationResponse> createTest(
            @RequestParam(defaultValue = "INFO") String type,
            @RequestParam(defaultValue = "Notification") String title,
            @RequestParam(defaultValue = "Ceci est une notification de test") String body
    ) {
        return ResponseEntity.ok(notificationService.createForCurrentUser(type, title, body));
    }
}
