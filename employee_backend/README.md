# Employee Hub Backend

FastAPI REST API for the Employee Hub employee directory. It provides JWT authentication, role-based employee management, and server-side tenure and green-flag calculations.

## Stack

- Python, FastAPI, and Uvicorn
- PostgreSQL with SQLAlchemy
- Alembic database migrations
- JWT authentication with bcrypt password hashing

## Requirements

- Python 3.11+
- PostgreSQL

## Setup

From this directory, create and activate a virtual environment, then install dependencies:

```bash
python -m venv .venv
# PowerShell
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Copy `.env.example` to `.env`, then update `DATABASE_URL` and set a strong `JWT_SECRET_KEY`.

Apply the database migrations and optionally load the demo data:

```bash
alembic upgrade head
python seed.py
```

## Run locally

```bash
uvicorn app.main:app --reload
```

The API is available at `http://127.0.0.1:8000`. Interactive API documentation is at `http://127.0.0.1:8000/docs`.

## Demo accounts

`seed.py` creates these development-only accounts:

| Role | Username | Password |
| --- | --- | --- |
| Admin | `admin` | `Admin@123` |
| Viewer | `viewer` | `Viewer@123` |

Do not use these credentials outside local development.

## Main endpoints

| Area | Endpoints |
| --- | --- |
| Health | `GET /` |
| Authentication | `POST /auth/register`, `POST /auth/login`, `POST /auth/refresh`, `GET /auth/me` |
| Employees | `GET /employees`, `GET /employees/{id}` |
| Administration | `POST /employees`, `PUT /employees/{id}`, `DELETE /employees/{id}` |

All employee endpoints require an access token. Create, update, and delete operations require the `admin` role.

## Business rule

The API calculates `tenure_years` and `flag_green` for every employee response. An employee is green-flagged when they are active and have more than five completed years of tenure.

## Tests

```bash
pytest
```
