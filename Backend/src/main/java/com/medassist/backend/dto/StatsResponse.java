package com.medassist.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Data;

@Data
@AllArgsConstructor
public class StatsResponse {

    private long usersCount;
    private long adminsCount;
    private long medicationsCount;
    private long appointmentsCount;
}
