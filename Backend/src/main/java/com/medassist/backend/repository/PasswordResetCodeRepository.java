package com.medassist.backend.repository;

import com.medassist.backend.model.PasswordResetCode;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.Optional;

public interface PasswordResetCodeRepository extends JpaRepository<PasswordResetCode, Long> {
    Optional<PasswordResetCode> findTopByEmailOrderByCreatedAtDesc(String email);

    Optional<PasswordResetCode> findByVerificationToken(String verificationToken);

    void deleteByExpiresAtBefore(Instant now);
}
