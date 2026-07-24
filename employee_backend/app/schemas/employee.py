from pydantic import BaseModel, EmailStr
from uuid import UUID
from datetime import date, datetime
from typing import Optional, List
from app.models.employee import EmployeeStatus


class EmployeeCreate(BaseModel):
    first_name: str
    last_name: str
    email: EmailStr
    designation: str
    department: str
    date_of_joining: date
    status: EmployeeStatus = EmployeeStatus.active


class EmployeeUpdate(BaseModel):
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    email: Optional[EmailStr] = None
    designation: Optional[str] = None
    department: Optional[str] = None
    date_of_joining: Optional[date] = None
    status: Optional[EmployeeStatus] = None


class EmployeeRead(BaseModel):
    id: UUID
    first_name: str
    last_name: str
    # Keep API reads compatible with existing legacy seed data.  New employee
    # creation and updates remain validated by EmployeeCreate/EmployeeUpdate.
    email: str
    designation: str
    department: str
    date_of_joining: date
    status: EmployeeStatus
    created_at: datetime
    updated_at: datetime
    # ── Server-computed business logic fields ──────────────────────────────
    tenure_years: int      # whole years of service as of today
    flag_green: bool       # true iff tenure_years > 5 AND status == active

    model_config = {"from_attributes": True}


class EmployeeListResponse(BaseModel):
    data: List[EmployeeRead]
    total: int
    page: int
    page_size: int
    total_pages: int
