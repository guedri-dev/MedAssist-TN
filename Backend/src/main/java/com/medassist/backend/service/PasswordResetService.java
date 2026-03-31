package com.medassist.backend.service;

import com.medassist.backend.exception.BadRequestException;
import com.medassist.backend.model.PasswordResetCode;
import com.medassist.backend.model.User;
import com.medassist.backend.repository.PasswordResetCodeRepository;
import com.medassist.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.mail.MessagingException;

import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;

@Service
@RequiredArgsConstructor
public class PasswordResetService {

    private final UserRepository userRepository;
    private final PasswordResetCodeRepository resetCodeRepository;
    private final JavaMailSender mailSender;
    private final PasswordEncoder passwordEncoder;

    @Value("${spring.mail.host:}")
    private String smtpHost;

    @Value("${spring.mail.username:}")
    private String mailFrom;

    private static final Duration CODE_TTL = Duration.ofMinutes(15);
    private static final int MAX_ATTEMPTS = 5;

    @Transactional
    public void requestReset(String email) {
        if (email == null || email.isBlank()) {
            throw new BadRequestException("Email is required");
        }

        if (smtpHost == null || smtpHost.isBlank()) {
            throw new BadRequestException("SMTP not configured");
        }

        // Prevent user enumeration: always behave similarly.
        resetCodeRepository.deleteByExpiresAtBefore(Instant.now());

        final var userOpt = userRepository.findByEmail(email.trim());
        if (userOpt.isEmpty()) {
            return;
        }

        final User user = userOpt.get();

        final String code = generate6DigitCode();
        final Instant now = Instant.now();

        final PasswordResetCode entity = PasswordResetCode.builder()
                .user(user)
                .email(user.getEmail())
                .codeHash(passwordEncoder.encode(code))
                .createdAt(now)
                .expiresAt(now.plus(CODE_TTL))
                .attempts(0)
                .verified(false)
                .used(false)
                .verificationToken(null)
                .build();

        resetCodeRepository.save(entity);

        final String subject = "Code de vérification - Réinitialisation de mot de passe";
        final String safeName = (user.getName() == null || user.getName().isBlank()) ? "" : user.getName().trim();

        final String html = "" +
                "<!doctype html>" +
                "<html lang=\"fr\">" +
                "<head>" +
                "  <meta charset=\"utf-8\" />" +
                "  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\" />" +
                "  <title>Code de vérification</title>" +
                "</head>" +
                "<body style=\"margin:0;padding:0;background:#f5f7fb;font-family:Arial,Helvetica,sans-serif;color:#111827;\">" +
                "  <div style=\"max-width:640px;margin:0 auto;padding:24px;\">" +
                "    <div style=\"text-align:center;padding:20px 0;\">" +
                "      <div style=\"display:inline-block;background:linear-gradient(135deg,#2563EB,#06B6D4);border-radius:999px;width:56px;height:56px;line-height:56px;color:#fff;font-weight:700;font-size:18px;\">MA</div>" +
                "      <div style=\"margin-top:10px;font-size:20px;font-weight:700;color:#1E3A8A;\">MedAssist TN</div>" +
                "    </div>" +
                "    <div style=\"background:#ffffff;border-radius:16px;box-shadow:0 10px 30px rgba(0,0,0,.08);padding:24px;\">" +
                "      <h2 style=\"margin:0 0 10px 0;font-size:22px;\">Votre code de vérification</h2>" +
                "      <p style=\"margin:0 0 16px 0;color:#374151;line-height:1.5;\">Bonjour " + (safeName.isEmpty() ? "" : safeName) + ",</p>" +
                "      <p style=\"margin:0 0 18px 0;color:#374151;line-height:1.5;\">Voici votre code à 6 chiffres pour réinitialiser votre mot de passe :</p>" +
                "      <div style=\"text-align:center;margin:18px 0 18px 0;\">" +
                "        <div style=\"display:inline-block;padding:14px 18px;border-radius:14px;background:#F3F4F6;border:1px solid #E5E7EB;font-size:28px;letter-spacing:6px;font-weight:800;color:#111827;\">" + code + "</div>" +
                "      </div>" +
                "      <p style=\"margin:0 0 12px 0;color:#6B7280;font-size:13px;line-height:1.5;\">Ce code expire dans 15 minutes.</p>" +
                "      <p style=\"margin:0;color:#9CA3AF;font-size:12px;line-height:1.5;\">Si vous n’êtes pas à l’origine de cette demande, ignorez ce message.</p>" +
                "    </div>" +
                "    <div style=\"text-align:center;color:#9CA3AF;font-size:12px;padding:18px 0;\">© " + Instant.now().toString().substring(0, 4) + " MedAssist TN</div>" +
                "  </div>" +
                "</body>" +
                "</html>";

        try {
            final var mimeMessage = mailSender.createMimeMessage();
            final var helper = new MimeMessageHelper(mimeMessage, "UTF-8");
            helper.setTo(user.getEmail());
            if (mailFrom != null && !mailFrom.isBlank()) {
                helper.setFrom(mailFrom);
            }
            helper.setSubject(subject);
            helper.setText(html, true);
            mailSender.send(mimeMessage);
        } catch (MailException e) {
            throw new BadRequestException("Failed to send email: " + e.getMessage());
        } catch (MessagingException e) {
            throw new BadRequestException("Failed to build email: " + e.getMessage());
        }
    }

    @Transactional
    public String verifyCode(String email, String code) {
        if (email == null || email.isBlank()) {
            throw new BadRequestException("Email is required");
        }
        if (code == null || code.isBlank()) {
            throw new BadRequestException("Code is required");
        }

        resetCodeRepository.deleteByExpiresAtBefore(Instant.now());

        final var opt = resetCodeRepository.findTopByEmailOrderByCreatedAtDesc(email.trim());
        if (opt.isEmpty()) {
            throw new BadRequestException("Invalid code");
        }

        final PasswordResetCode prc = opt.get();
        if (prc.isUsed()) {
            throw new BadRequestException("Code already used");
        }
        if (prc.getExpiresAt().isBefore(Instant.now())) {
            throw new BadRequestException("Code expired");
        }
        if (prc.getAttempts() >= MAX_ATTEMPTS) {
            throw new BadRequestException("Too many attempts");
        }

        final boolean ok = passwordEncoder.matches(code.trim(), prc.getCodeHash());
        if (!ok) {
            prc.setAttempts(prc.getAttempts() + 1);
            resetCodeRepository.save(prc);
            throw new BadRequestException("Invalid code");
        }

        prc.setVerified(true);
        if (prc.getVerificationToken() == null || prc.getVerificationToken().isBlank()) {
            prc.setVerificationToken(generateVerificationToken());
        }
        resetCodeRepository.save(prc);
        return prc.getVerificationToken();
    }

    @Transactional
    public void resetPassword(String verificationToken, String newPassword) {
        if (verificationToken == null || verificationToken.isBlank()) {
            throw new BadRequestException("Verification token is required");
        }
        if (newPassword == null || newPassword.isBlank()) {
            throw new BadRequestException("New password is required");
        }
        if (newPassword.length() < 4) {
            throw new BadRequestException("Password too short");
        }

        final PasswordResetCode prc = resetCodeRepository.findByVerificationToken(verificationToken.trim())
                .orElseThrow(() -> new BadRequestException("Invalid verification token"));

        if (prc.isUsed()) {
            throw new BadRequestException("Code already used");
        }
        if (!prc.isVerified()) {
            throw new BadRequestException("Code not verified");
        }
        if (prc.getExpiresAt().isBefore(Instant.now())) {
            throw new BadRequestException("Code expired");
        }

        final User user = prc.getUser();
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        prc.setUsed(true);
        resetCodeRepository.save(prc);
    }

    private String generate6DigitCode() {
        final int n = new SecureRandom().nextInt(1_000_000);
        return String.format("%06d", n);
    }

    private String generateVerificationToken() {
        final byte[] bytes = new byte[32];
        new SecureRandom().nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}
