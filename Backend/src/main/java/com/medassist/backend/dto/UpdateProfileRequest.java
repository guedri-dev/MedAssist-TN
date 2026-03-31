package com.medassist.backend.dto;

import lombok.Data;

@Data
public class UpdateProfileRequest {

    private String name;
    private String email;
    private Integer age;
}
