package com.medassist.backend.config;

import com.medassist.backend.model.User;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@RequiredArgsConstructor
public class AdminBootstrapRunner implements ApplicationRunner {

    private final UserRepository userRepository;

    @Value("${admin.bootstrap.email:}")
    private String bootstrapEmail;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (bootstrapEmail == null || bootstrapEmail.isBlank()) {
            return;
        }

        final String email = bootstrapEmail.trim();
        userRepository.findByEmail(email).ifPresent(user -> promoteToAdminIfNeeded(user));
    }

    private void promoteToAdminIfNeeded(User user) {
        final String role = user.getRole() == null ? "USER" : user.getRole();
        if ("ADMIN".equalsIgnoreCase(role)) {
            return;
        }

        user.setRole("ADMIN");
        userRepository.save(user);
    }
}
