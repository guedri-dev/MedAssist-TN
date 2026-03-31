package com.medassist.backend.dto;

import lombok.Data;

@Data
public class AdminUpdateUserRequest {

    private String name;
    private String email;
    private Integer age;
}
