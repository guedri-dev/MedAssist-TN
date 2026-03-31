package com.medassist.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class AdminAppointmentItem {
    private Long id;
    private String doctor;
    private String specialty;
    private String date;
    private String time;
    private String location;
    private String notes;
}
