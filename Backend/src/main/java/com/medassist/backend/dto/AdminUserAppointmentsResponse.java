package com.medassist.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.util.List;

@Data
@AllArgsConstructor
public class AdminUserAppointmentsResponse {
    private Long userId;
    private String userName;
    private String userEmail;
    private Integer userAge;
    private List<AdminAppointmentItem> appointments;
}
