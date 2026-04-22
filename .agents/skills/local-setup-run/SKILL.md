---
name: local-setup-run
description: Hướng dẫn chi tiết cách chạy dự án 3-tier (SQL Server, Spring Boot, Flutter) ở máy local. Sử dụng skill này ngay lập tức khi bạn cần start/build server, setup database, khắc phục lỗi SocketException, Connection refused khi gọi API, hoặc khi frontend không thể kết nối tới localhost.
---

# Local Setup & Run Guide

Dự án MyFSchools có kiến trúc **3-tier**. Bạn cần chạy đủ 3 thành phần theo đúng thứ tự để Frontend gọi được API.

## 1. Database (SQL Server)
- **Port:** Theo code Spring Boot gốc, SQL Server đang được ánh xạ port `1435`.
- **Tài khoản:** User = `sa`, Mật khẩu cấu hình tương ứng trong Spring Boot.
- **Khởi tạo:** Mở SSMS, tạo DataBase `SchoolDB`, sau đó Run script `SchoolDB_Full.sql` (bôi đen toàn bộ để tạo dữ liệu test).

## 2. Spring Boot Backend (GradeWebApp)
Dự án được khởi tạo trên nền Spring Boot và build tool là Maven.

- **Check Config:** Kiểm tra `src/main/resources/application.properties` phải trùng khớp với username, password, và port của SQL Server:
  ```properties
  spring.datasource.url=jdbc:sqlserver://localhost:1435;databaseName=SchoolDB;encrypt=true;trustServerCertificate=true
  spring.datasource.username=sa
  spring.datasource.password=...
  ```
- **Khởi động:** cd vào thư mục backend và chạy Maven:
  ```bash
  mvn spring-boot:run
  ```
- API sẽ lắng nghe tại `http://localhost:8080/api/...`.

## 3. Flutter (Frontend)
Kiểm tra biến số trong `ApiService`:

- Mở file `lib/services/api_service.dart`.
- **IP Localhost Emulator:** Đối với Android Emulator, `10.0.2.2` chính là ánh xạ tới `localhost` của máy tính. URL phải là `http://10.0.2.2:8080/api`.
  *(Nếu test trên iOS Simulator, sửa thành `127.0.0.1`)*.

- **Khởi động Flutter:**
  ```bash
  flutter pub get
  flutter run
  ```

## 4. Các lỗi kinh điển và cách giải quyết (Troubleshooting)

| Tình huống / Lỗi | Nguyên nhân phổ biến | Cách kiểm tra / sửa |
|------------------|----------------------|----------------------|
| Flutter báo `SocketException` | Backend chưa khởi động hoặc sai CSDL | Đảm bảo Spring Boot đã chạy báo `Started XxxApplication` |
| Flutter gọi API `Connection refused` | Sai dải IP Localhost | Xác nhận đang dùng `10.0.2.2` (Android) hoặc `127.0.0.1` (iOS) |
| Backend báo `Driver could not establish secure connection...` | SQL Server chưa bật TCP/IP cấu hình mạng | Mở **SQL Server Configuration Manager** -> **Network Configuration** -> đổi **TCP/IP** sang *Enabled* -> Restart DB. |
| Login "Sai tài khoản" trên Android nhưng DB đúng | Dữ liệu SQL chưa được băm (BCrypt) | Đảm bảo test account lấy từ bảng *Tài khoản mặc định* hỗ trợ password `123456`, không gõ tay plaintext password vào SSMS. |
