import math
from datetime import date
from typing import Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.employee import Employee, EmployeeStatus
from app.models.user import User
from app.schemas.employee import EmployeeCreate, EmployeeUpdate, EmployeeRead, EmployeeListResponse
from app.services.employee_service import enrich_employee
from app.core.dependencies import get_current_user, require_admin

router = APIRouter(prefix="/employees", tags=["employees"])


# ---------------------------------------------------------------------------
# GET /employees
# ---------------------------------------------------------------------------
@router.get("", response_model=EmployeeListResponse)
def list_employees(
    page: int = Query(1, ge=1, description="Page number (1-indexed)"),
    page_size: int = Query(20, ge=1, le=100, description="Items per page"),
    status: Optional[EmployeeStatus] = Query(None, description="Filter by status"),
    department: Optional[str] = Query(None, description="Filter by department"),
    min_experience: Optional[int] = Query(None, ge=0, description="Minimum years of experience"),
    max_experience: Optional[int] = Query(None, ge=0, description="Maximum years of experience"),
    sort_by: Optional[str] = Query(None, description="Sort by: exp_desc | exp_asc"),
    search: Optional[str] = Query(None, description="Search by first or last name"),
    db: Session = Depends(get_db),
    _current_user: User = Depends(get_current_user),
):
    """List all employees with optional filters.  Each record includes computed
    ``tenure_years`` and ``flag_green`` fields calculated server-side."""
    query = db.query(Employee)

    if status is not None:
        query = query.filter(Employee.status == status)
    if department:
        query = query.filter(Employee.department.ilike(f"%{department}%"))
    if min_experience is not None:
        today = date.today()
        try:
            cutoff = today.replace(year=today.year - min_experience)
        except ValueError:
            cutoff = today.replace(year=today.year - min_experience, day=28)
        query = query.filter(Employee.date_of_joining <= cutoff)
    if max_experience is not None:
        today = date.today()
        try:
            cutoff = today.replace(year=today.year - max_experience - 1)
        except ValueError:
            cutoff = today.replace(year=today.year - max_experience - 1, day=28)
        query = query.filter(Employee.date_of_joining > cutoff)
    if search:
        term = f"%{search}%"
        query = query.filter(
            Employee.first_name.ilike(term) | Employee.last_name.ilike(term)
        )

    if sort_by == "name_asc":
        query = query.order_by(Employee.first_name.asc(), Employee.last_name.asc())
    elif sort_by == "name_desc":
        query = query.order_by(Employee.first_name.desc(), Employee.last_name.desc())
    elif sort_by == "exp_desc":
        query = query.order_by(Employee.date_of_joining.asc())
    elif sort_by == "exp_asc":
        query = query.order_by(Employee.date_of_joining.desc())
    else:
        query = query.order_by(Employee.first_name.asc(), Employee.last_name.asc())

    total = query.count()
    employees = (
        query
        .offset((page - 1) * page_size)
        .limit(page_size)
        .all()
    )

    return EmployeeListResponse(
        data=[EmployeeRead(**enrich_employee(e)) for e in employees],
        total=total,
        page=page,
        page_size=page_size,
        total_pages=math.ceil(total / page_size) if total else 0,
    )


# ---------------------------------------------------------------------------
# GET /employees/{id}
# ---------------------------------------------------------------------------
@router.get("/{employee_id}", response_model=EmployeeRead)
def get_employee(
    employee_id: UUID,
    db: Session = Depends(get_db),
    _current_user: User = Depends(get_current_user),
):
    """Fetch a single employee by UUID."""
    employee = db.query(Employee).filter(Employee.id == employee_id).first()
    if not employee:
        raise HTTPException(status_code=404, detail="Employee not found")
    return EmployeeRead(**enrich_employee(employee))


# ---------------------------------------------------------------------------
# POST /employees  (admin only)
# ---------------------------------------------------------------------------
@router.post("", response_model=EmployeeRead, status_code=status.HTTP_201_CREATED)
def create_employee(
    payload: EmployeeCreate,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
):
    """Create a new employee record (admin only)."""
    if db.query(Employee).filter(Employee.email == payload.email).first():
        raise HTTPException(status_code=409, detail="Email already in use")

    employee = Employee(**payload.model_dump())
    db.add(employee)
    db.commit()
    db.refresh(employee)
    return EmployeeRead(**enrich_employee(employee))


# ---------------------------------------------------------------------------
# PUT /employees/{id}  (admin only)
# ---------------------------------------------------------------------------
@router.put("/{employee_id}", response_model=EmployeeRead)
def update_employee(
    employee_id: UUID,
    payload: EmployeeUpdate,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
):
    """Update an existing employee (admin only)."""
    employee = db.query(Employee).filter(Employee.id == employee_id).first()
    if not employee:
        raise HTTPException(status_code=404, detail="Employee not found")

    # Only update fields that were explicitly provided
    update_data = payload.model_dump(exclude_unset=True)
    if "email" in update_data:
        existing = db.query(Employee).filter(
            Employee.email == update_data["email"], Employee.id != employee_id
        ).first()
        if existing:
            raise HTTPException(status_code=409, detail="Email already in use")

    for key, value in update_data.items():
        setattr(employee, key, value)

    db.commit()
    db.refresh(employee)
    return EmployeeRead(**enrich_employee(employee))


# ---------------------------------------------------------------------------
# DELETE /employees/{id}  (admin only)
# ---------------------------------------------------------------------------
@router.delete("/{employee_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_employee(
    employee_id: UUID,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
):
    """Hard-delete an employee record (admin only)."""
    employee = db.query(Employee).filter(Employee.id == employee_id).first()
    if not employee:
        raise HTTPException(status_code=404, detail="Employee not found")
    db.delete(employee)
    db.commit()
