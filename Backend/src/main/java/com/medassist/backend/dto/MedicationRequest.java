package com.medassist.backend.dto;

import lombok.Data;

@Data
public class MedicationRequest {

    private String name;
    private String dose;
    private String time;
    private String frequency;
}
