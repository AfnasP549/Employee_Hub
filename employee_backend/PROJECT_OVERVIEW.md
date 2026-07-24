# Employee Directory — Project Overview

## Overview

Employee Directory is a full-stack employee-management application designed to demonstrate secure authentication and role-based employee CRUD operations. It provides a single place to view, search, filter, add, update, and remove employee records.

The system follows a client-server architecture:

```text
Flutter client <-> FastAPI REST API <-> PostgreSQL database
```

The frontend is responsible for the user experience, the backend owns security and business rules, and PostgreSQL persists application data.

## Core Capabilities

- JWT-based user authentication
- Role-based access control for admin and viewer users
- Employee listing with pagination, filtering, and search
- Employee creation, update, and deletion for administrators
- Server-calculated employment tenure
- Server-calculated green-flag indicator for eligible employees
- Responsive Flutter user interface for web and Android development targets

## Technology Stack

| Layer | Technologies | Responsibility |
| --- | --- | --- |
| Frontend | Flutter, Dart, Dio, secure storage, Riverpod | User interface, API requests, token persistence, application state |
| Backend | Python, FastAPI, Uvicorn | REST API, request validation, authentication, authorization, business rules |
| Data access | SQLAlchemy, Alembic | ORM-based database access and versioned schema migrations |
| Database | PostgreSQL, Docker | Persistent relational storage for users and employees |
| Security | JWT, bcrypt, python-jose | Password hashing and signed access/refresh tokens |

## Architecture

### Frontend

The Flutter application is organized into feature-oriented layers for authentication and employee management. It communicates with the backend through HTTP requests using Dio.

Key frontend responsibilities include:

- Presenting login and employee-management screens
- Saving access and refresh tokens in secure storage
- Attaching the access token to protected API requests
- Rendering employee lists, filters, search results, and loading/error states
- Calling the appropriate API endpoints for create, update, and delete actions

The frontend does not calculate business-critical employee rules. It displays values returned by the backend to ensure consistent results across clients.

### Backend

The backend is a FastAPI REST API. Its modules are separated by responsibility:

```text
app/
  routers/     HTTP endpoints for authentication and employees
  schemas/     Request and response contracts using Pydantic
  models/      SQLAlchemy ORM representations of database tables
  core/        JWT handling, password hashing, and access dependencies
  services/    Employee business-rule calculations
```

The API uses Pydantic schemas to validate input data and shape API responses. SQLAlchemy provides database access through ORM models, while Alembic keeps database schema changes versioned and repeatable.

### Database

PostgreSQL is containerized with Docker. The application database contains two primary entities:

| Table | Purpose | Main fields |
| --- | --- | --- |
| `users` | Stores accounts that can access the system | UUID, username, email, hashed password, role, created timestamp |
| `employees` | Stores employee directory records | UUID, name fields, email, designation, department, joining date, status, timestamps |

Database constraints enforce unique user names, unique email addresses, and non-null values for required fields. UUIDs are used as primary identifiers to avoid exposing sequential record IDs.

Alembic migrations create and evolve the schema. A seed script provides initial demonstration users and employee records for evaluation.

## Authentication and Authorization

The application uses token-based authentication:

1. A user submits credentials to `POST /auth/login`.
2. The backend validates the submitted password against the stored bcrypt hash.
3. The backend returns a short-lived access token and a refresh token.
4. The frontend includes the access token in the `Authorization: Bearer <token>` header for protected endpoints.
5. The backend validates the JWT and loads the corresponding user for each protected request.

Two roles are used:

| Role | Permissions |
| --- | --- |
| `viewer` | View employee information |
| `admin` | View employees and create, edit, or delete employee records |

Authorization is enforced in the backend, rather than relying on frontend UI restrictions. This prevents a viewer from gaining administrative access by modifying the client application.

## Employee Business Logic

Two derived values are calculated on the backend for every employee response:

### Tenure

`tenure_years` is the number of fully completed years since `date_of_joining`. The calculation is calendar-aware: it subtracts one year when the employee's anniversary has not yet occurred in the current year.

### Green Flag

`flag_green` identifies employees who satisfy both conditions:

```text
tenure_years > 5 AND status = active
```

This rule is intentionally centralized in the backend service layer. It avoids duplicate client-side logic and ensures that web and Android clients receive the same result.

## API Design

| Area | Endpoints | Notes |
| --- | --- | --- |
| Health | `GET /` | Simple service availability check |
| Authentication | `/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/me` | Account creation, JWT login, token refresh, current-user lookup |
| Employees | `GET /employees`, `GET /employees/{id}` | Protected read operations with pagination and filtering |
| Employee administration | `POST /employees`, `PUT /employees/{id}`, `DELETE /employees/{id}` | Admin-only write operations |

The employee list endpoint supports:

- `page` and `page_size` for pagination
- `status` for active/inactive filtering
- `department` for department filtering
- `search` for first-name or last-name search

## Development and Deployment Notes

- FastAPI exposes interactive OpenAPI/Swagger documentation at `/docs`.
- CORS is configured to allow the Flutter web development origin.
- PostgreSQL is run through Docker for a consistent local database environment.
- The backend database schema is created through Alembic migrations, not by manual table creation.
- Android development can use ADB reverse port forwarding to access a locally running backend.

## Summary

Employee Directory demonstrates a layered full-stack architecture with a Flutter client, FastAPI REST layer, and PostgreSQL persistence layer. It combines practical employee-management workflows with production-relevant patterns: JWT authentication, backend-enforced authorization, ORM-based persistence, migration-managed schema changes, containerized database infrastructure, and centralized business logic.
