---
name: myfschools-stack
description: INDEX của tất cả skills trong hệ thống MyFSchools. Đọc file này TRƯỚC, sau đó chọn skill phù hợp và đọc thêm.
---

# MyFSchools — Skills Index

Hệ thống MyFSchools = **Flutter (Android)** + **Spring Boot 3** + **SQL Server 2019**

## Chọn skill theo việc cần làm

| Tôi muốn... | Đọc skill |
|------------|-----------|
| Cài đặt môi trường, chạy SQL/Spring/Flutter local | 👉 [`local-setup-run`](../local-setup-run/SKILL.md) |
| Hiểu hoặc sửa login, JWT, BCrypt, role | 👉 [`auth-flow`](../auth-flow/SKILL.md) |
| Gọi API từ Flutter, tạo Dart controller | 👉 [`api-conventions`](../api-conventions/SKILL.md) |
| Xử lý lỗi an toàn, bắt Exception thành Failures | 👉 [`error-handling`](../error-handling/SKILL.md) |
| Viết Java Controller / DAO / Model / SecurityConfig | 👉 [`backend-java`](../backend-java/SKILL.md) |
| Xem schema bảng, tên cột, FK, thứ tự INSERT SQL | 👉 [`database-schema`](../database-schema/SKILL.md) |
| Tạo màn hình Flutter, xử lý state, UI, navigation | 👉 [`flutter-screens`](../flutter-screens/SKILL.md) |
| Sử dụng component UI chuẩn (AppColors, AppButton) | 👉 [`flutter-ui-components`](../flutter-ui-components/SKILL.md) |
| Thêm tính năng mới hoàn toàn (end-to-end checklist) | 👉 [`add-feature`](../add-feature/SKILL.md) |

## Cấu trúc project nhanh

```
myfschools/lib/
  controllers/   → Dart: Model + API call (dùng ApiService)
  screens/       → Flutter UI (StatefulWidget fetch API)
  services/api_service.dart  ← baseUrl TẬP TRUNG ở đây

GradeWebApp/src/main/java/com/school/
  controller/   → @RestController, @PreAuthorize
  dao/          → JdbcTemplate (không JPA)
  model/        → POJO getter/setter
  security/     → JWT, BCrypt, SecurityConfig

GradeWebApp/SchoolDB_Full.sql  → Chạy lại toàn bộ khi đổi schema
```

## Quy tắc bất biến

1. **URL** → Chỉ định ở `ApiService.baseUrl`, không hardcode ở nơi khác
2. **CORS** → Chỉ cấu hình trong `SecurityConfig`, không `@CrossOrigin`
3. **Password** → Lưu BCrypt hash (`VARCHAR(60)`), không plaintext
4. **Admin endpoint** → Bắt buộc `@PreAuthorize("hasRole('ADMIN')")`
5. **DAO** → Chỉ dùng `JdbcTemplate`, không JPA/Hibernate
