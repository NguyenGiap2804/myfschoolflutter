package com.myfschools.backend.auth.controller;

import com.myfschools.backend.auth.dto.AuthDto;
import com.myfschools.backend.auth.service.AuthService;
import com.myfschools.backend.common.api.ApiResponse;
import com.myfschools.backend.common.security.AppUserPrincipal;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/login")
    public ApiResponse<AuthDto.AuthResponse> login(@Valid @RequestBody AuthDto.LoginRequest request) {
        return ApiResponse.success(authService.login(request), "Login successful.");
    }

    @PostMapping("/refresh")
    public ApiResponse<AuthDto.AuthResponse> refresh(@Valid @RequestBody AuthDto.RefreshRequest request) {
        return ApiResponse.success(authService.refresh(request), "Token refreshed.");
    }

    @PostMapping("/select-role")
    public ApiResponse<AuthDto.AuthResponse> selectRole(@Valid @RequestBody AuthDto.SelectRoleRequest request) {
        return ApiResponse.success(authService.selectRole(request), "Role selected.");
    }

    @PostMapping("/logout")
    public ApiResponse<Void> logout(@Valid @RequestBody AuthDto.LogoutRequest request) {
        authService.logout(request);
        return ApiResponse.success(null, "Logout successful.");
    }

    @GetMapping("/me")
    public ApiResponse<AuthDto.UserProfile> me(@AuthenticationPrincipal AppUserPrincipal principal) {
        return ApiResponse.success(authService.me(principal), "Current user profile.");
    }
}
