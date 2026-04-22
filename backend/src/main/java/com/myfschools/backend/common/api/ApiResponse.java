package com.myfschools.backend.common.api;

import java.util.Collections;
import java.util.List;
import java.util.Map;

public record ApiResponse<T>(
        T data,
        String message,
        Map<String, Object> meta,
        List<String> errors
) {
    public static <T> ApiResponse<T> success(T data, String message) {
        return new ApiResponse<>(data, message, Collections.emptyMap(), Collections.emptyList());
    }

    public static <T> ApiResponse<T> success(T data, String message, Map<String, Object> meta) {
        return new ApiResponse<>(data, message, meta, Collections.emptyList());
    }

    public static ApiResponse<Void> failure(String message, List<String> errors) {
        return new ApiResponse<>(null, message, Collections.emptyMap(), errors);
    }
}
