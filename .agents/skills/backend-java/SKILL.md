---
name: backend-java
description: Conventions viết Java Spring Boot (Controller, DAO, Model, Security). Đọc khi: thêm endpoint mới, tạo DAO, sửa SecurityConfig, thêm phân quyền.
---

# Backend Java — Spring Boot Conventions

## Controller Template

```java
package com.school.controller;

import com.school.dao.XxxDao;
import com.school.model.Xxx;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/xxx")
// ĐÃ XÓA @CrossOrigin — CORS tập trung trong SecurityConfig
public class XxxController {

    @Autowired
    private XxxDao xxxDao;

    // GET — mọi user đã đăng nhập
    @GetMapping
    public List<Xxx> getAll() {
        return xxxDao.getAll();
    }

    // GET theo SV — mọi user đã đăng nhập
    @GetMapping("/student/{studentId}")
    public List<Xxx> getByStudent(@PathVariable String studentId) {
        return xxxDao.getByStudent(studentId);
    }

    // POST — chỉ ADMIN
    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> add(@RequestBody Xxx item) {
        int rows = xxxDao.insert(item);
        Map<String, String> r = new HashMap<>();
        r.put("status", rows > 0 ? "success" : "failed");
        return r;
    }

    // PUT — chỉ ADMIN
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> update(@PathVariable int id, @RequestBody Xxx item) {
        item.setXxxID(id);
        int rows = xxxDao.update(item);
        Map<String, String> r = new HashMap<>();
        r.put("status", rows > 0 ? "success" : "failed");
        return r;
    }

    // DELETE — chỉ ADMIN
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> delete(@PathVariable int id) {
        int rows = xxxDao.delete(id);
        Map<String, String> r = new HashMap<>();
        r.put("status", rows > 0 ? "success" : "failed");
        return r;
    }
}
```

## DAO Template (JdbcTemplate — KHÔNG dùng JPA)

```java
@Repository
public class XxxDao {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Xxx> getAll() {
        return jdbcTemplate.query("SELECT * FROM Xxx ORDER BY XxxID DESC",
            (rs, rowNum) -> {
                Xxx x = new Xxx();
                x.setXxxID(rs.getInt("XxxID"));
                x.setName(rs.getString("Name"));
                return x;
            });
    }

    public List<Xxx> getByStudent(String studentId) {
        return jdbcTemplate.query(
            "SELECT * FROM Xxx WHERE StudentID = ?",
            new Object[]{studentId},
            (rs, rowNum) -> mapRow(rs)
        );
    }

    public int insert(Xxx x) {
        return jdbcTemplate.update(
            "INSERT INTO Xxx (StudentID, Name) VALUES (?, ?)",
            x.getStudentID(), x.getName()
        );
    }

    public int update(Xxx x) {
        return jdbcTemplate.update(
            "UPDATE Xxx SET Name = ? WHERE XxxID = ?",
            x.getName(), x.getXxxID()
        );
    }

    public int delete(int id) {
        return jdbcTemplate.update("DELETE FROM Xxx WHERE XxxID = ?", id);
    }
}
```

## Model Template (POJO)

```java
public class Xxx {
    private int xxxID;
    private String studentID;
    private String name;

    // Getter + Setter cho mọi field
    // Jackson dùng getter để tạo JSON key (camelCase)
    public int getXxxID() { return xxxID; }
    public void setXxxID(int xxxID) { this.xxxID = xxxID; }
    // ...
}
```

## SecurityConfig — Đăng ký URL mới

Khi thêm entity mới, thêm dòng này vào `SecurityConfig.filterChain()`:

```java
.requestMatchers("/api/xxx/**").authenticated()
```

> **Không cần** thêm gì nếu đã có `.anyRequest().authenticated()` ở cuối — chỉ thêm khi muốn rule đặc biệt (VD: permitAll).

## Phân quyền @PreAuthorize

| Annotation | Ý nghĩa |
|-----------|---------|
| *(không có)* | Dùng rule trong SecurityConfig (authenticated) |
| `@PreAuthorize("hasRole('ADMIN')")` | Chỉ admin |
| `@PreAuthorize("hasRole('STUDENT')")` | Chỉ student |
| `@PreAuthorize("hasAnyRole('ADMIN','STUDENT')")` | Cả hai |

> Role trong JWT lưu là `"admin"`, `"student"` → Spring tự thêm prefix `ROLE_` → trong `@PreAuthorize` chỉ cần viết `'ADMIN'` không có prefix.

## Response convention

| Tình huống | Return |
|-----------|--------|
| GET list | `List<Entity>` (Jackson encode thành JSON array) |
| GET single tìm thấy | `ResponseEntity.ok(entity)` |
| GET single không có | `ResponseEntity.notFound().build()` |
| POST/PUT/DELETE | `Map<String,String>` với key `"status"` = `"success"/"failed"` |
| Lỗi validation | `ResponseEntity.badRequest().body(errMap)` |
