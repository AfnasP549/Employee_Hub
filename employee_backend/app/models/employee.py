import uuid
import enum
from sqlalchemy import Column, String, Date, DateTime, Enum as SAEnum
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func
from app.database import Base


class EmployeeStatus(str, enum.Enum):
    active = "active"
    inactive = "inactive"


class Employee(Base):
    __tablename__ = "employees"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4, index=True)
    first_name = Column(String(100), nullable=False)
    last_name = Column(String(100), nullable=False)
    email = Column(String(255), unique=True, nullable=False, index=True)
    designation = Column(String(100), nullable=False)
    department = Column(String(100), nullable=False)
    date_of_joining = Column(Date, nullable=False)
    status = Column(
        SAEnum(EmployeeStatus, name="employeestatus", create_type=True),
        nullable=False,
        default=EmployeeStatus.active,
    )
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False,
    )
