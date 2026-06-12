# Horizon Gym Server

Dart + Shelf backend for Horizon Gym mobile app.

## Run

1. Copy `.env.example` to `.env`
2. Configure DB + JWT values
3. Run:
   - `dart pub get`
   - `dart run bin/server.dart`

## API Base

- `http://localhost:8080/api`

## Main Endpoints

- Auth: `/auth/login`, `/auth/verify`, `/auth/refresh`, `/auth/logout`
- Members: `/members`, `/members/count`, `/members/:id`
- Packages: `/packages`, `/packages/:id`
- Attendance: `/attendance/daily`, `/attendance/check-in`, `/attendance/check-out`
- Retention: `/retention/cohorts`, `/retention/reminders`, `/retention/reminders/history`
- Payments: `/payments`, `/payments/member/:memberId`, `/payments/summary`
- Reports: `/reports/dashboard`

## Roles

Supported roles:

- `owner`
- `admin`
- `staff`
- `trainer`

Destructive operations (e.g. package update/member delete) are restricted to `owner` and `admin`.

## Checks

- `dart analyze`
- `dart test`
