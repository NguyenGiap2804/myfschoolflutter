# MyFSchools Web

This is the React + TypeScript + Vite web portal for MyFSchools.

## Current features

- Sign in and restore session
- Role-based routing
- Admin portal
- Student portal
- Playwright E2E coverage for auth routing

## Scripts

```powershell
npm install
npm run build
npm run test:e2e
```

## Environment

You can override the backend API URL with:

```powershell
$env:VITE_API_BASE_URL="http://localhost:8080/api"
npm run build
```

If not set, the app defaults to `http://localhost:8080/api`.
