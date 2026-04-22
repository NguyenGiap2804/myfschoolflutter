---
name: flutter-ui-components
description: Hướng dẫn sử dụng hệ thống UI của App (AppColors, AppButton). Bắt buộc đọc skill này bất cứ khi nào bạn tạo giao diện mới, viết lại màn hình, thêm giao diện, lấy màu sắc, tạo nút bấm (button), hoặc cần đảm bảo thiết kế chuẩn MyFSchools.
---

# Flutter UI Components

Để đảm bảo tính nhất quán của giao diện, hệ thống MyFSchools đã định nghĩa sẵn các component và màu sắc dùng chung. **Tuyệt đối không hardcode mã HEX hoặc tạo button rườm rà** khi đã có sẵn.

## 1. AppColors (`lib/theme/app_colors.dart`)

Sử dụng `AppColors` thay vì `Colors.blue` hoặc `Color(0xFF...)`.

| Màu sắc | Gọi code | Dùng cho mục đích |
|---------|---------|------------------|
| Xanh chính | `AppColors.blue` | Nút bấm, Appbar, Header chính |
| Xanh gradient | `AppColors.adminGradient` | Box header tròn góc trên cùng |
| Cam FPT | `AppColors.fptOrange` | Các yếu tố phụ mang màu sắc trường FPT |
| Thành công | `AppColors.success` | Chấm công Present, thông báo thành công |
| Thất bại / Xóa | `AppColors.danger` | Chấm công Absent, nút Xóa, cảnh báo lỗi |
| Cảnh báo | `AppColors.warning` | Chấm công Late, thông báo cần chú ý |
| Nền (Background)| `AppColors.background` | Màu nền của Scaffold (rất quan trọng) |

**Ví dụ:**
```dart
Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(colors: AppColors.adminGradient),
  ),
  // ...
)
```

## 2. AppButton (`lib/widgets/app_button.dart`)

Thay vì viết `ElevatedButton` dài dòng, hãy dùng `AppButton` chuẩn thiết kế:

```dart
AppButton(
  title: 'LƯU THAY ĐỔI',
  onPressed: () {
    // Xử lý logic
  },
)
```

- Nút tự động lấy chiều rộng tối đa (`double.infinity`), chiều cao 48.
- Tự động đổi màu xám (disabled) nếu `onPressed: null`.

## 3. Quy ước chung
- **Khoảng cách (Padding):** Mặc định bao các component chính nên dùng `Padding(padding: EdgeInsets.all(16.0))`.
- **Bo góc (BorderRadius):** Viền form và viền button chuẩn là `BorderRadius.circular(8)`, viền bottom của Header gradient (đầu các trang) là `Radius.circular(32)`.
