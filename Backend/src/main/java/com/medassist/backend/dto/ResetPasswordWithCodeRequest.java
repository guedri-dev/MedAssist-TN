package com.medassist.backend.dto;

import lombok.Data;

@Data
public class ResetPasswordWithCodeRequest {
    private String verificationToken;
    private String newPassword;
}
