# Employee Directory: Beginner Guide

This project is an Employee Directory application. It has two separate parts:

| Part | Technology | Purpose |
| --- | --- | --- |
| Backend | FastAPI + SQLAlchemy | Provides login and employee APIs. |
| Database | PostgreSQL in Docker | Permanently stores users and employees. |
| Frontend | Flutter | Displays the screens and calls the backend API. |

The request path is:

```text
Flutter app -> FastAPI backend -> PostgreSQL database
```

## 1. Database

PostgreSQL runs in Docker. Its container name is `postgres-employee-db`.

The container maps the computer's port `5433` to PostgreSQL's internal port `5432`:

```text
Computer localhost:5433 -> Docker PostgreSQL:5432
```

This is why the backend uses port `5433` in `.env`:

```env
DATABASE_URL=postgresql+psycopg://postgres:postgres@localhost:5433/employee_db
```

### Start and check the database

Run these commands where Docker is available:

```bash
sudo docker ps
sudo docker start postgres-employee-db
```

The database container should show a port mapping similar to:

```text
0.0.0.0:5433->5432/tcp
```

If the database is stopped, the backend may start, but login and employee APIs will return a `500` error because they cannot query the database.

## 2. Backend

The backend source is in this repository. Important folders are:

```text
app/
  main.py              FastAPI application and CORS setup
  config.py            Reads settings from .env
  database.py          SQLAlchemy database connection/session
  models/              Database table definitions
  schemas/             Request and response validation models
  routers/             API endpoints
  core/                Password hashing and authentication helpers
  services/            Employee business logic
alembic/               Database migration files
seed.py                Creates demo users and employees
```

### Start the backend

From WSL, in the `employee_backend` directory:

```bash
source .venv/bin/activate
python -m uvicorn app.main:app --reload
```

The API runs at:

```text
http://127.0.0.1:8000
```

Useful links:

```text
Health check: http://127.0.0.1:8000/
Swagger docs:  http://127.0.0.1:8000/docs
```

`--reload` restarts the backend automatically when Python files change.

### First-time database setup

After the Docker database is running, create the tables and demo data:

```bash
source .venv/bin/activate
alembic upgrade head
python seed.py
```

`alembic upgrade head` creates or updates the database schema. `python seed.py` creates demo users and employees.

Demo credentials:

```text
Admin user:  admin / Admin@123
Viewer user: viewer / Viewer@123
```

### Authentication

The backend uses JWT tokens.

1. The frontend sends a username and password to `POST /auth/login`.
2. The backend checks the user in PostgreSQL.
3. The backend returns an access token and refresh token.
4. The frontend stores the tokens and sends the access token in future requests:

```text
Authorization: Bearer <access-token>
```

A `401 Unauthorized` response from `GET /auth/me` before login is normal. It simply means there is no valid stored token yet.

### API endpoints

| Method | Endpoint | Login needed | Description |
| --- | --- | --- | --- |
| GET | `/` | No | Backend health check |
| POST | `/auth/register` | No | Create a user |
| POST | `/auth/login` | No | Get access and refresh tokens |
| POST | `/auth/refresh` | No | Exchange a refresh token for new tokens |
| GET | `/auth/me` | Yes | Get the logged-in user |
| GET | `/employees` | Yes | List employees |
| GET | `/employees/{id}` | Yes | Get one employee |
| POST | `/employees` | Admin | Add an employee |
| PUT | `/employees/{id}` | Admin | Update an employee |
| DELETE | `/employees/{id}` | Admin | Delete an employee |

Example employee JSON for `POST /employees`:

```json
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "john.doe@example.com",
  "designation": "Backend Developer",
  "department": "Engineering",
  "date_of_joining": "2024-01-15",
  "status": "active"
}
```

The backend calculates these fields itself:

- `tenure_years`: completed years since `date_of_joining`.
- `flag_green`: `true` only when tenure is greater than five years and the employee is active.

## 3. Frontend

The Flutter project is in `employee_frontend`. Its base API URL is in:

```text
lib/core/constants.dart
```

The frontend uses Dio to call the FastAPI endpoints and secure storage to save access and refresh tokens.

### Run in Chrome (web)

```powershell
flutter run -d chrome --web-port=3000
```

For the web app, use this API URL:

```dart
const String kBaseUrl = 'http://localhost:8000';
```

The web frontend runs on `http://localhost:3000` and the backend runs on `http://localhost:8000`. They use different ports because one port can only be used by one server.

The backend allows this web origin through CORS. A browser CORS message together with a backend `500` often means the real problem is a backend crash; check the Uvicorn terminal for the traceback.

### Run on a real Android phone

On a physical phone, `localhost` and `127.0.0.1` point to the phone, not the computer. Use ADB reverse during development.

1. Keep the backend running on the computer.
2. Find the Android device:

```powershell
adb devices
```

3. Forward the phone's port `8000` to the computer's port `8000`:

```powershell
adb -s "YOUR_DEVICE_ID" reverse tcp:8000 tcp:8000
```

4. Use this URL in Flutter for the Android device:

```dart
const String kBaseUrl = 'http://127.0.0.1:8000';
```

5. Run Flutter on the phone, not Chrome:

```powershell
flutter run -d "YOUR_DEVICE_ID"
```

Android must also have internet permission and, for this local HTTP development server, cleartext HTTP enabled in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />

<application
    android:usesCleartextTraffic="true">
```

Use HTTPS instead of cleartext HTTP in a production application.

## 4. Troubleshooting

| Problem | Meaning | Fix |
| --- | --- | --- |
| `connection refused` on port `5433` | Docker PostgreSQL is stopped or port mapping is wrong. | Start `postgres-employee-db` and check `docker ps`. |
| `relation "users" does not exist` | Database tables have not been created. | Run `alembic upgrade head`, then `python seed.py`. |
| `401 Unauthorized` from `/auth/me` | No token, expired token, or user is not logged in. | Log in again. |
| Browser shows CORS and `500` | Backend endpoint crashed. | Read the Uvicorn traceback; fix the backend error. |
| Flutter web cannot start on port `8000` | Backend already owns port `8000`. | Run Flutter on port `3000`. |
| Phone cannot reach backend | Phone is trying to reach its own localhost. | Use `adb reverse` and run Flutter on the Android device ID. |

## 5. Normal development order

1. Start Docker PostgreSQL.
2. Activate the backend virtual environment.
3. Run migrations and seed data if needed.
4. Start FastAPI on port `8000`.
5. Start Flutter in Chrome or on Android.
6. Log in as `admin` to create, edit, or delete employees.
