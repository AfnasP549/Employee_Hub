"""
seed.py — Demo data seeder for the Employee Directory POC.

⚠️  DEMO ONLY — Do NOT use these credentials in production.

Usage:
    python seed.py

Creates:
  • 1 admin user  (username: admin  | password: Admin@123)
  • 1 viewer user (username: viewer | password: Viewer@123)
  • 12 employees with a mix of tenures and statuses so the green-flag
    business rule is clearly visible in the Flutter UI.

Green-flag rule: tenure_years > 5 AND status == active
  → Employees #1–4 below are flagged GREEN (long-tenured + active)
  → Employees #5–7 are NOT flagged (long-tenured but INACTIVE)
  → Employees #8–12 are NOT flagged (tenure ≤ 5 years)
"""
import os
import sys
from datetime import date

# Allow running from the project root
sys.path.insert(0, os.path.dirname(__file__))

from dotenv import load_dotenv
load_dotenv()

from sqlalchemy.orm import Session
from app.database import SessionLocal, engine
from app.models.user import User
from app.models.employee import Employee, EmployeeStatus
from app.core.security import get_password_hash

# ---------------------------------------------------------------------------
# Demo users
# ---------------------------------------------------------------------------
USERS = [
    {"username": "admin",  "email": "admin@example.com",  "password": "Admin@123",  "role": "admin"},
    {"username": "viewer", "email": "viewer@example.com", "password": "Viewer@123", "role": "viewer"},
]

# ---------------------------------------------------------------------------
# Demo employees
# NOTE: today is assumed to be 2026-07-23 (as of project creation).
#       The tenure_years and flag_green fields are computed dynamically
#       by the API — dates here are what drive the business logic.
# ---------------------------------------------------------------------------
EMPLOYEES = [
    # ── Flagged GREEN (tenure > 5 years AND active) ──────────────────────
    {
        "first_name": "Alice",   "last_name": "Johnson",
        "email": "alice.johnson@example.com",
        "designation": "Senior Engineer",    "department": "Engineering",
        "date_of_joining": date(2015, 3, 15),  # ~11 years  ✅ green
        "status": EmployeeStatus.active,
    },
    {
        "first_name": "Bob",     "last_name": "Williams",
        "email": "bob.williams@example.com",
        "designation": "Product Manager",    "department": "Product",
        "date_of_joining": date(2017, 5, 10),  # ~9 years   ✅ green
        "status": EmployeeStatus.active,
    },
    {
        "first_name": "Carol",   "last_name": "Davis",
        "email": "carol.davis@example.com",
        "designation": "UX Designer",        "department": "Design",
        "date_of_joining": date(2018, 1, 20),  # ~8 years   ✅ green
        "status": EmployeeStatus.active,
    },
    {
        "first_name": "David",   "last_name": "Martinez",
        "email": "david.martinez@example.com",
        "designation": "Data Analyst",       "department": "Finance",
        "date_of_joining": date(2019, 6, 5),   # ~7 years   ✅ green
        "status": EmployeeStatus.active,
    },
    # ── Long tenure but INACTIVE — NOT green ─────────────────────────────
    {
        "first_name": "Eve",     "last_name": "Wilson",
        "email": "eve.wilson@example.com",
        "designation": "HR Specialist",      "department": "HR",
        "date_of_joining": date(2016, 9, 1),   # ~9 years, inactive ❌
        "status": EmployeeStatus.inactive,
    },
    {
        "first_name": "Frank",   "last_name": "Brown",
        "email": "frank.brown@example.com",
        "designation": "DevOps Engineer",    "department": "Engineering",
        "date_of_joining": date(2018, 11, 14), # ~7 years, inactive ❌
        "status": EmployeeStatus.inactive,
    },
    {
        "first_name": "Grace",   "last_name": "Lee",
        "email": "grace.lee@example.com",
        "designation": "Marketing Lead",     "department": "Marketing",
        "date_of_joining": date(2020, 2, 28),  # ~6 years, inactive ❌
        "status": EmployeeStatus.inactive,
    },
    # ── Tenure ≤ 5 years and ACTIVE — NOT green ───────────────────────────
    {
        "first_name": "Henry",   "last_name": "Taylor",
        "email": "henry.taylor@example.com",
        "designation": "Backend Developer",  "department": "Engineering",
        "date_of_joining": date(2021, 7, 23),  # exactly 5 years ❌
        "status": EmployeeStatus.active,
    },
    {
        "first_name": "Iris",    "last_name": "Anderson",
        "email": "iris.anderson@example.com",
        "designation": "QA Engineer",        "department": "Engineering",
        "date_of_joining": date(2022, 3, 10),  # ~4 years ❌
        "status": EmployeeStatus.active,
    },
    {
        "first_name": "Jack",    "last_name": "Thomas",
        "email": "jack.thomas@example.com",
        "designation": "Operations Analyst", "department": "Operations",
        "date_of_joining": date(2023, 11, 5), # ~2 years ❌
        "status": EmployeeStatus.active,
    },
    # ── Tenure ≤ 5 years and INACTIVE — NOT green ─────────────────────────
    {
        "first_name": "Kate",    "last_name": "Jackson",
        "email": "kate.jackson@example.com",
        "designation": "Financial Analyst",  "department": "Finance",
        "date_of_joining": date(2024, 1, 15),  # ~2 years, inactive ❌
        "status": EmployeeStatus.inactive,
    },
    {
        "first_name": "Liam",    "last_name": "White",
        "email": "liam.white@example.com",
        "designation": "Junior Developer",   "department": "Engineering",
        "date_of_joining": date(2025, 6, 10),  # ~1 year, inactive ❌
        "status": EmployeeStatus.inactive,
    },
]


def seed(db: Session) -> None:
    print("=== Seeding users ===")
    for u in USERS:
        existing = db.query(User).filter(User.username == u["username"]).first()
        if existing:
            print(f"  [SKIP] User '{u['username']}' already exists")
            continue
        user = User(
            username=u["username"],
            email=u["email"],
            hashed_password=get_password_hash(u["password"]),
            role=u["role"],
        )
        db.add(user)
        print(f"  [OK]   Created user '{u['username']}' (role={u['role']})")
    db.commit()

    print("\n=== Seeding employees ===")
    for e in EMPLOYEES:
        existing = db.query(Employee).filter(Employee.email == e["email"]).first()
        if existing:
            print(f"  [SKIP] Employee '{e['email']}' already exists")
            continue
        emp = Employee(**e)
        db.add(emp)
        from app.services.employee_service import compute_tenure_years, compute_flag_green
        tenure = compute_tenure_years(e["date_of_joining"])
        flag = "[GREEN]" if (tenure > 5 and e["status"] == EmployeeStatus.active) else "[normal]"
        print(f"  [OK]   {e['first_name']} {e['last_name']} | tenure={tenure}yr | {e['status'].value} | {flag}")
    db.commit()

    print("\n[DONE] Seeding complete!")
    print("\nDemo credentials:")
    print("  Admin:  username=admin   password=Admin@123")
    print("  Viewer: username=viewer  password=Viewer@123")


if __name__ == "__main__":
    db = SessionLocal()
    try:
        seed(db)
    finally:
        db.close()
