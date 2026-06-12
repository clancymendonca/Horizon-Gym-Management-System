# Horizon Gym Management System (Flutter + Dart Backend)

Complete mobile-first app with Flutter frontend and a Dart backend.

## Features

- Secure admin auth (JWT)
- Members: paginated list, count, detail, add, renew, delete
- Packages: list, edit
- Attendance: check-in/check-out + daily records
- Retention cohorts + reminder history
- Payment ledger + collection summary
- Dashboard analytics with active/expired snapshots
- Search/filter/sort for members and packages
- Reminder + manual mobile local notifications

## Project Structure

- `lib/` Flutter app
- `server/` Dart backend API
- `server/db/migrations/` SQL schema
- `server/db/seeds/` SQL seed data

## Prerequisites

- Flutter SDK
- Dart SDK (comes with Flutter)
- PostgreSQL 14+

## 1) Setup Database

Create a database (example: `horizon_gym`) and run:

- `server/db/migrations/001_init.sql`
- `server/db/migrations/002_operations_retention_revenue.sql`
- `server/db/seeds/001_seed.sql`
- `server/db/seeds/002_staff_seed.sql`

Default seeded admin:

- username: `admin`
- password: `admin123`

## 2) Setup Backend

1. Copy `server/.env.example` to `server/.env`
2. Fill DB credentials and JWT secret
3. Start server:
   - `cd server`
   - `dart pub get`
   - `dart run bin/server.dart`

API runs on `http://localhost:8080` by default.

## 3) Setup Flutter App

From repo root:

- `flutter pub get`
- `flutter run --dart-define=API_BASE_URL=http://localhost:8080`

## Validation Commands

Frontend:

- `flutter analyze`
- `flutter test`

Backend:

- `cd server`
- `dart analyze`
- `dart test`

## Environment Strategy

- `dev`: local DB + local API (`API_BASE_URL=http://localhost:8080`)
- `stage`: shared staging DB + staging API URL
- `prod`: production DB + production API URL with strong JWT secret and credential rotation

## Deployment Playbook (baseline)

1. Merge to `main` triggers CI in `.github/workflows/ci.yml`
2. Apply DB migrations in order (`001`, then `002`)
3. Apply seed scripts only where needed (avoid default credentials in production)
4. Deploy backend service
5. Deploy Flutter app builds with correct environment `API_BASE_URL`
6. Monitor structured backend logs and app crash signals
