package com.medassist.backend.dto;

import lombok.Data;

@Data
public class AppointmentRequest {

    private String doctor;
    private String specialty;
    private String date;
    private String time;
    private String location;
    private String notes;
}
