# Employee Hub

Employee Hub is a full-stack employee directory and management application. It provides a Flutter client for employees and administrators, backed by a FastAPI REST API and PostgreSQL database.

## Project overview

The application allows authenticated users to browse, search, and filter employee records. Administrators can also create, update, and remove employees. Access control and business rules are enforced by the backend, so every client receives consistent and secure results.

```text
Flutter frontend  <-->  FastAPI backend  <-->  PostgreSQL database
```

## Key features

- JWT-based login and token refresh
- Role-based access: `viewer` and `admin`
- Employee list with pagination, search, filters, and sorting
- Employee detail, creation, editing, and deletion flows
- Backend-calculated tenure for each employee
- Green flag for active employees with more than five completed years of service
- Responsive Flutter targets for web and Android
- Interactive API documentation through FastAPI Swagger UI

## Technology

| Area | Technologies |
| --- | --- |
| Frontend | Flutter, Dart, Riverpod, Dio, GoRouter, Flutter Secure Storage |
| Backend | Python, FastAPI, Uvicorn, Pydantic |
| Data | PostgreSQL, SQLAlchemy, Alembic |
| Security | JWT, python-jose, bcrypt |

## Repository structure

```text
Employee Hub/
  employee_frontend/   Flutter application
  employee_backend/    FastAPI application, migrations, tests, and seed data
```

## Getting started

1. Start the backend by following the [backend README](employee_backend/README.md). This prepares PostgreSQL, applies migrations, and runs the API at `http://127.0.0.1:8000`.
2. Start the Flutter app using the [frontend README](employee_frontend/README.md).
3. Open the API documentation at `http://127.0.0.1:8000/docs` if you want to explore or test the endpoints directly.

The Flutter app defaults to `http://127.0.0.1:8000`. Update `employee_frontend/lib/core/constants.dart` when running the frontend on an Android emulator or a physical device.

## Roles

| Role | Access |
| --- | --- |
| Viewer | View employee records |
| Admin | View, create, update, and delete employee records |

## Business rule

For each employee, the backend returns `tenure_years` and `flag_green`. The green flag is true only when:

```text
tenure_years > 5 AND status = active
```

This rule is calculated on the server to keep its result consistent across all clients.
