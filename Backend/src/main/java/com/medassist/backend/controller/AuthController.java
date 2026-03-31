package com.medassist.backend.controller;

import com.medassist.backend.dto.ForgotPasswordRequest;
import com.medassist.backend.dto.JwtResponse;
import com.medassist.backend.dto.LoginRequest;
import com.medassist.backend.dto.MessageResponse;
import com.medassist.backend.dto.RegisterRequest;
import com.medassist.backend.dto.ResetPasswordWithCodeRequest;
import com.medassist.backend.dto.VerifyResetCodeRequest;
import com.medassist.backend.dto.VerifyResetCodeResponse;
import com.medassist.backend.service.AuthService;
import com.medassist.backend.service.PasswordResetService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;
    private final PasswordResetService passwordResetService;

    @PostMapping("/register")
    public ResponseEntity<JwtResponse> register(@RequestBody RegisterRequest request) {
        return ResponseEntity.ok(authService.register(request));
    }

    @PostMapping("/login")
    public ResponseEntity<JwtResponse> login(@RequestBody LoginRequest request) {
        return ResponseEntity.ok(authService.login(request));
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<MessageResponse> forgotPassword(@RequestBody ForgotPasswordRequest request) {
        passwordResetService.requestReset(request.getEmail());
        return ResponseEntity.ok(new MessageResponse("Si cet email existe, un code de vérification a été envoyé."));
    }

    @PostMapping("/verify-reset-code")
    public ResponseEntity<VerifyResetCodeResponse> verifyResetCode(@RequestBody VerifyResetCodeRequest request) {
        final String verificationToken = passwordResetService.verifyCode(request.getEmail(), request.getCode());
        return ResponseEntity.ok(new VerifyResetCodeResponse(verificationToken));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<MessageResponse> resetPassword(@RequestBody ResetPasswordWithCodeRequest request) {
        passwordResetService.resetPassword(request.getVerificationToken(), request.getNewPassword());
        return ResponseEntity.ok(new MessageResponse("Mot de passe réinitialisé avec succès"));
    }

    
}
