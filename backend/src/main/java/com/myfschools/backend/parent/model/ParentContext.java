package com.myfschools.backend.parent.model;

public record ParentContext(
        long userId,
        long parentId,
        String fullName,
        String email,
        String phone
) {
}
