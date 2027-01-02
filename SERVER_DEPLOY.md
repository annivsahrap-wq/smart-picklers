# Smart Picklers Full-Stack Package (MySQL + Node API + Android/iOS Wrapper)

## 1. MySQL Database
- Import `database/schema.sql` into MySQL 8.0+.

## 2. Backend API Server
- Copy `backend/.env.example` to `backend/.env` and set `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`.
- Run `npm install && npm start` (exposes `/api/health`, `/api/state`, `/api/auth/login`, `/api/register/user`, `/api/teams`, `/api/fixtures/:id/score`).

## 3. Android & iOS Testing Builds
- Android APK builds automatically via `.github/workflows/build-apk.yml`.
- For iOS (TestFlight / App Store), initialize Capacitor with `capacitor.config.json`, point API requests to your HTTPS backend domain, and archive in Xcode.
