package com.myfschools.backend.common.security;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

public class AppUserPrincipal implements UserDetails {
    private final long userId;
    private final String username;
    private final String fullName;
    private final String activeRole;
    private final List<String> roles;
    private final List<GrantedAuthority> authorities;

    public AppUserPrincipal(long userId, String username, String fullName, String activeRole, List<String> roles) {
        this.userId = userId;
        this.username = username;
        this.fullName = fullName;
        this.activeRole = activeRole;
        this.roles = List.copyOf(roles);
        this.authorities = List.of(new SimpleGrantedAuthority("ROLE_" + activeRole));
    }

    public long getUserId() {
        return userId;
    }

    public String getFullName() {
        return fullName;
    }

    public String getActiveRole() {
        return activeRole;
    }

    public List<String> getRoles() {
        return roles;
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return authorities;
    }

    @Override
    public String getPassword() {
        return "";
    }

    @Override
    public String getUsername() {
        return username;
    }
}
