package com.medassist.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class VerifyResetCodeResponse {
    private String verificationToken;
}
