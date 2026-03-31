package com.medassist.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class AdminMedicationItem {
    private Long id;
    private String name;
    private String dose;
    private String time;
    private String frequency;
}
