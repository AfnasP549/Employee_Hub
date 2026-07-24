"""
Employee business logic — server-side tenure & green-flag computation.

Business rule (centralized here, NOT in the Flutter client):
    flag_green = True  iff  tenure_years > 5  AND  status == 'active'
"""
from datetime import date
from app.models.employee import Employee, EmployeeStatus


def compute_tenure_years(date_of_joining: date) -> int:
    """
    Return whole completed years of employment as of today.

    Uses calendar-accurate calculation: subtracts 1 if the employee's
    work-anniversary hasn't occurred yet in the current calendar year.
    """
    today = date.today()
    years = today.year - date_of_joining.year
    # Anniversary hasn't passed yet this year → one less full year
    if (today.month, today.day) < (date_of_joining.month, date_of_joining.day):
        years -= 1
    return max(0, years)


def compute_flag_green(employee: Employee) -> bool:
    """
    Green-flag rule:
      • tenure_years STRICTLY GREATER THAN 5 years
      • AND status == active
    Employees with exactly 5 years are NOT flagged.
    """
    tenure = compute_tenure_years(employee.date_of_joining)
    return tenure > 5 and employee.status == EmployeeStatus.active


def enrich_employee(employee: Employee) -> dict:
    """
    Convert an Employee ORM row into a plain dict with the computed fields
    appended.  The result maps 1-to-1 with EmployeeRead schema.
    """
    return {
        "id": employee.id,
        "first_name": employee.first_name,
        "last_name": employee.last_name,
        "email": employee.email,
        "designation": employee.designation,
        "department": employee.department,
        "date_of_joining": employee.date_of_joining,
        "status": employee.status,
        "created_at": employee.created_at,
        "updated_at": employee.updated_at,
        "tenure_years": compute_tenure_years(employee.date_of_joining),
        "flag_green": compute_flag_green(employee),
    }
