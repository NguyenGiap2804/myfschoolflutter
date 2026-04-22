# MyFSchools Project Review

## 1. Tong quan

MyFSchools la mot he thong quan ly truong hoc theo mo hinh full-stack, gom:

- `lib/`: ung dung Flutter danh cho mobile.
- `backend/`: API backend dung Spring Boot 3, JDBC, SQL Server.
- `myfschools-web/`: cong thong tin web dung React + Vite + TypeScript.
- cac file `.sql` o root: schema va du lieu mau cho SQL Server.

Muc tieu nghiep vu hien tai cua he thong xoay quanh 3 nhom nguoi dung chinh:

- `ADMIN`: quan ly hoc sinh, phu huynh, lien ket phu huynh-hoc sinh, thong bao, request.
- `STUDENT`: xem diem, lich hoc, lich thi, diem danh, thong bao, gui request.
- `PARENT`: xem thong tin con, theo doi diem danh/lich hoc/lich thi, thong bao, gui request thay con.

## 2. Danh gia nhanh

### Diem manh

- Kien truc backend da duoc tach thanh `controller -> service -> repository`, de doc va de mo rong.
- Auth flow moi o backend va web kha ro rang: login, refresh token, select role, me, logout.
- Mobile da bat dau duoc dong bo sang auth flow moi qua `lib/data/datasources/auth_controller.dart`.
- Web app co routing theo role ro rang va da co E2E test cho luong auth.
- Backend su dung `JwtAuthenticationFilter`, `SecurityConfig`, `GlobalExceptionHandler` nhat quan theo cach xay API hien dai.

### Diem yeu/rui ro lon

- Cau hinh nhay cam dang de fallback secret/password mac dinh trong source backend.
- Flutter mobile van ton tai code cu cho module diem (`/grades`) khong con an khop voi backend hien tai.
- Test coverage rat mong, dac biet o backend va Flutter.
- Mobile API client dang hardcode `10.0.2.2`, khien kha nang chay tren thiet bi that/moi truong khac bi han che.

## 3. Kien truc tong the

### 3.1 Mobile Flutter

Entrypoint:

- `lib/main.dart`
- `lib/app.dart`

Cau truc hien tai trong `lib/` dang o trang thai "chuyen doi":

- `core/`: failure, theme, mau sac.
- `data/datasources/`: goi API va parse JSON.
- `data/models/`, `domain/`, `presentation/`: co xu huong tach layer theo clean architecture.
- mot so man hinh cu va controller cu van con ton tai song song.

Nhung luong mobile quan trong:

- `mobile_auth_gate.dart`: khoi phuc session, kiem tra role, dieu huong vao man hinh phu hop.
- `mobile_session_router.dart`: route theo `STUDENT` hoac `PARENT`.
- `auth_controller.dart`: xu ly login/refresh/select-role/logout/restoreSession.
- `student_portal_controller.dart`, `parent_portal_controller.dart`: goi backend moi theo `/students/me/**` va `/parents/me/**`.

Nhan xet:

- Mobile hien da co huong di tot, nhung chua refactor xong toan bo. Co ca module moi va module cu cung ton tai.

### 3.2 Backend Spring Boot

Cong nghe:

- Java 21
- Spring Boot 3.5.0
- Spring Web
- Spring Security
- Spring JDBC
- SQL Server JDBC Driver
- JJWT

Kien truc:

- `auth/`: login, refresh, role selection, profile me, logout.
- `student/`: student dashboard, grades, attendance, schedules, exams, notifications, requests.
- `parent/`: dashboard phu huynh, children, overview tung con, notifications, requests.
- `admin/`: dashboard, student/parent management, parent links, notifications, requests.
- `common/`: `ApiResponse`, exception, JWT, security.

Mau to chuc backend rat ro:

- `controller`: dinh nghia endpoint HTTP.
- `service`: xu ly nghiep vu.
- `repository`: truy van SQL bang `JdbcTemplate`.
- `dto/model`: payload tra ve va record trung gian.

Day la phan duoc to chuc tot nhat trong project hien tai.

### 3.3 Web React

Cong nghe:

- React 19
- TypeScript
- Vite
- React Router
- Playwright

Cau truc:

- `src/core/auth`: auth context, storage, auth API, route utility.
- `src/core/api/http.ts`: HTTP wrapper.
- `src/features/admin`: dashboard va cac trang admin.
- `src/features/student`: dashboard va cac trang student.
- `src/app/routes`: route tree, protected/public route.

Trang thai hien tai:

- Web portal tap trung cho `ADMIN` va `STUDENT`.
- `PARENT` hien dang bi chan khoi web portal theo test E2E.

## 4. Auth va phan quyen

### Backend

Auth flow backend da duoc lam tuong doi day du:

1. `POST /api/auth/login`
2. `POST /api/auth/refresh`
3. `POST /api/auth/select-role`
4. `POST /api/auth/logout`
5. `GET /api/auth/me`

Token model:

- access token va refresh token duoc phat rieng.
- refresh token duoc hash SHA-256 truoc khi luu DB.
- role active duoc nhung trong JWT.

Phan quyen:

- `/api/admin/**` -> `ADMIN`
- `/api/students/me/**` -> `STUDENT`
- `/api/parents/me/**` -> `PARENT`

### Web

Web app dung `AuthProvider` de:

- restore session khi boot.
- refresh token neu access token het han.
- dieu huong theo role va role selection.

### Mobile

Mobile dang co hai tang auth:

- tang moi: `auth_controller.dart` theo backend JWT moi.
- tang cu: `ApiService` van mang tinh utility tong quat va xu ly 401 bang navigator global.

Dieu nay cho thay qua trinh migration dang dien ra, nhung chua dong nhat hoan toan.

## 5. Luong nghiep vu chinh

### Admin

- xem dashboard tong hop.
- quan ly hoc sinh.
- quan ly phu huynh.
- tao/xoa lien ket parent-student.
- quan ly thong bao.
- xu ly request.

### Student

- xem dashboard.
- xem diem va tong ket.
- xem diem danh va tong ket diem danh.
- xem lich hoc, lich thi.
- xem thong bao va danh dau da doc.
- tao request va xem lich su request.

### Parent

- xem dashboard phu huynh.
- xem danh sach con duoc lien ket.
- xem overview tung hoc sinh.
- xem thong bao.
- tao request cho hoc sinh da lien ket.

## 6. CSDL va persistence

Project co nhieu file SQL trong root:

- `SchoolDB_Full.sql`
- `Schedule_Tables.sql`
- `Grade.sql`
- `Users.sql`

Backend hien tai dung `JdbcTemplate`, khong dung JPA/Hibernate. Dieu nay co cac tac dong:

- Uu diem: truy van ro, de toi uu theo SQL Server, phu hop bai toan CRUD/reporting.
- Nhuoc diem: mapping thu cong nhieu, de lap lai logic query, kho test hon neu khong co integration test.

## 7. Findings quan trong

### [P1] Backend de fallback credentials va JWT secret ngay trong source

Vi tri:

- `backend/src/main/resources/application.properties:4`
- `backend/src/main/resources/application.properties:6`
- `backend/src/main/resources/application.properties:12`

Mo ta:

- Backend dang co default datasource URL, username, password va JWT secret trong `application.properties`.
- Du cac gia tri nay co the chi de dev local, viec de fallback nhay cam trong source khien moi truong khoi dong sai config van co the chay bang secret mac dinh.

Tac dong:

- Tang rui ro lo secret.
- Kho phan biet dau la config dev, dau la config can buoc cung cap tu environment.
- De bi "ship nham" len moi truong dung chung.

Khuyen nghi:

- Bo default password va default JWT secret.
- Tach `application-dev.properties` va doc bien moi truong bat buoc cho moi truong that.
- Them tai lieu `.env.example` hoac README setup.

### [P1] Flutter con giu module diem cu goi `/grades`, nhung backend hien tai khong con endpoint nay

Vi tri:

- `lib/data/datasources/grade_controller.dart:28`
- `lib/data/datasources/grade_controller.dart:45`
- `lib/data/datasources/grade_controller.dart:77`
- `lib/data/datasources/grade_controller.dart:92`
- `lib/data/datasources/grade_controller.dart:111`
- `lib/presentation/pages/list_grade_screen.dart:21`
- `lib/presentation/pages/list_grade_screen.dart:50`

Mo ta:

- `GradeController` van goi `/grades`, `/grades/paged`, `POST /grades`, `PUT /grades/{id}`, `DELETE /grades/{id}`.
- Trong backend hien tai khong co controller nao cung cap nhom endpoint `/api/grades`.
- `list_grade_screen.dart` van dung truc tiep controller nay.

Tac dong:

- Man hinh quan ly diem tren Flutter co nguy co loi runtime 404/parse error.
- De gay hieu nham cho nguoi maintain vi comment trong file van mo ta migration tu servlet cu sang REST moi, nhung implementation nay khong con match backend thuc te.

Khuyen nghi:

- Neu tinh nang CRUD diem khong con duoc ho tro: xoa module cu khoi mobile.
- Neu van can: thiet ke lai backend `/api/grades` va dong bo response contract.
- Uu tien don dep dead code/deprecated screen de giam nhieu.

### [P2] Mobile API base URL bi hardcode theo Android emulator

Vi tri:

- `lib/data/datasources/api_service.dart:8`

Mo ta:

- `ApiService.baseUrl` dang co gia tri co dinh `http://10.0.2.2:8080/api`.
- Dia chi nay chi dung cho Android emulator, khong phu hop cho iOS simulator, physical device, web hoac moi truong staging.

Tac dong:

- Giam kha nang deploy/thu nghiem tren nhieu moi truong.
- De phat sinh loi "khong ket noi duoc backend" du code khong sai.

Khuyen nghi:

- Dua base URL vao file config/mode build.
- Tach local Android emulator, local LAN, staging, production.

### [P2] CORS backend dang mo rong qua muc can thiet

Vi tri:

- `backend/src/main/java/com/myfschools/backend/common/security/SecurityConfig.java:56`
- `backend/src/main/java/com/myfschools/backend/common/security/SecurityConfig.java:59`

Mo ta:

- `allowedOriginPatterns("*")` ket hop `allowCredentials(true)` co nghia server chap nhan credential requests tu bat ky origin nao.
- Day la cau hinh phu hop de unblock dev nhanh, nhung khong nen giu nguyen khi project tien gan hon toi production.

Tac dong:

- Tang be mat tan cong.
- Kho kiem soat web client hop le.

Khuyen nghi:

- Gioi han danh sach origin theo moi truong.
- Tach config CORS cho dev/staging/prod.

## 8. Test va kha nang verify

### Da verify duoc trong lan review nay

- `flutter analyze` chay duoc, ket qua: `14 issues`.
- `npm run build` trong `myfschools-web` chay thanh cong.

### Khong verify duoc day du

- `mvn test` khong chay duoc trong moi truong hien tai vi `mvn` khong co tren `PATH`.

### Tinh trang test hien tai

- Backend: khong co file test trong `backend/src/test`.
- Flutter: chi co `test/widget_test.dart`, nhung van la smoke test mac dinh cua counter app va khong phu hop voi UI hien tai.
- Web: co E2E auth tai `myfschools-web/tests/e2e/auth.spec.ts`.

Nhan xet:

- Do phu test hien tai chua tuong xung voi muc do phuc tap cua he thong.
- Backend va Flutter la hai khu vuc can duoc bo sung test som nhat.

## 9. Van de phu can de y

- `README.md` o root van la README mac dinh cua Flutter, chua mo ta dung ban chat du an.
- Trong Flutter con mot so warning nhu `avoid_print`, `use_build_context_synchronously`, `deprecated_member_use`.
- `test/widget_test.dart` dang import `main.dart` nhung khong dung, va test noi dung counter khong ton tai trong app that.
- Co dau hieu repo da qua mot dot refactor lon nhung chua cleanup xong tai mobile.

## 10. Uu tien de xuat

1. Chuan hoa config moi truong backend, bo default secret/password trong source.
2. Cleanup Flutter mobile: xoa hoac refactor `grade_controller.dart` va cac screen cu con phu thuoc `/grades`.
3. Dua base URL mobile vao config theo moi truong.
4. Bo sung backend test cho auth, student, parent, admin service/controller.
5. Thay `widget_test.dart` bang test co nghia thuc te cho login/session routing.
6. Cap nhat `README.md` thanh tai lieu setup va architecture toi thieu.

## 11. Ket luan

MyFSchools hien dang o trang thai "co nen tang tot, nhung chua don dep xong". Backend va web cho thay huong kien truc ro, de tiep tuc phat trien. Phan can uu tien nhat hien nay khong phai viet them tinh nang moi, ma la:

- khoa chat config va secret,
- don bo code cu o Flutter,
- bo sung test co gia tri,
- va cap nhat tai lieu setup/architecture.

Neu lam tot 4 viec nay, project se de maintain hon rat nhieu va giam kha nang loi tich hop giua mobile, web va backend.
