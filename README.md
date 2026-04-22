# MyFSchools

MyFSchools is a school management system with three main parts:

- Flutter mobile app in `lib/`
- Spring Boot backend in `backend/`
- React web portal in `myfschools-web/`

The full architecture and review notes are documented in [PROJECT_REVIEW.md](./PROJECT_REVIEW.md).

## Project structure

```text
myfschools/
  lib/                Flutter mobile app
  backend/            Spring Boot API + JDBC + SQL Server
  myfschools-web/     React + Vite + TypeScript web portal
  *.sql               Database schema and sample data
```

## Required backend environment variables

The backend no longer ships with fallback database credentials or a fallback JWT secret. Set these before running:

- `DB_URL`
- `DB_USERNAME`
- `DB_PASSWORD`
- `JWT_SECRET`

Optional variables:

- `SERVER_PORT` default: `8080`
- `JWT_ISSUER` default: `myfschools-backend`
- `JWT_ACCESS_MINUTES` default: `30`
- `JWT_REFRESH_DAYS` default: `14`
- `CORS_ALLOWED_ORIGINS` default: `http://localhost:5173,http://127.0.0.1:5173`

## Mobile API base URL

Flutter reads the mobile API base URL from `--dart-define`:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api
```

Example for a physical device on the same LAN:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/api
```

If omitted, the app defaults to `http://10.0.2.2:8080/api`.

## Common commands

### Flutter

```powershell
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api
```

### Backend

```powershell
cd backend
.\mvnw.cmd test
.\mvnw.cmd spring-boot:run
```

### Web

```powershell
cd myfschools-web
npm install
npm run build
npm run test:e2e
```

## Current scope

- The web portal currently targets `ADMIN` and `STUDENT`.
- The mobile app currently targets `STUDENT` and `PARENT`.
- The obsolete mobile grade CRUD flow has been removed to match the current backend API.
