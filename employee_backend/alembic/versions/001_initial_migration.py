"""Initial migration — create users and employees tables

Drops the pre-existing employees table (old schema) and recreates both
tables from scratch with the final schema defined in the ORM models.

Revision ID: 001
Revises: (none — initial migration)
Create Date: 2026-07-23
"""
from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "001"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # ── 1. Drop the existing employees table if it exists (old schema) ────────
    # This was created manually with: id integer, name, email, designation,
    # joining_date, is_active, created_at.  We replace it with the new schema.
    op.execute("DROP TABLE IF EXISTS employees CASCADE")

    # ── 2. Create PostgreSQL enum type for employee status ──────────────────
    employeestatus = postgresql.ENUM("active", "inactive", name="employeestatus")
    employeestatus.create(op.get_bind(), checkfirst=True)

    # ── 3. Create users table ───────────────────────────────────────────────
    op.create_table(
        "users",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column("username", sa.String(50), unique=True, nullable=False),
        sa.Column("email", sa.String(255), unique=True, nullable=False),
        sa.Column("hashed_password", sa.String(255), nullable=False),
        sa.Column("role", sa.String(20), nullable=False, server_default="viewer"),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
    )
    op.create_index("ix_users_username", "users", ["username"])
    op.create_index("ix_users_email", "users", ["email"])

    # ── 4. Create new employees table ──────────────────────────────────────
    # Use explicit SQL for the status column to avoid SQLAlchemy re-creating
    # the employeestatus enum type that was already created in step 2.
    op.execute("""
        CREATE TABLE employees (
            id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
            first_name  VARCHAR(100) NOT NULL,
            last_name   VARCHAR(100) NOT NULL,
            email       VARCHAR(255) NOT NULL,
            designation VARCHAR(100) NOT NULL,
            department  VARCHAR(100) NOT NULL,
            date_of_joining DATE NOT NULL,
            status      employeestatus NOT NULL DEFAULT 'active',
            created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
            updated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
            CONSTRAINT employees_email_key UNIQUE (email)
        )
    """)
    op.create_index("ix_employees_email", "employees", ["email"])


def downgrade() -> None:
    # ── Drop new schema ─────────────────────────────────────────────────────
    op.drop_index("ix_employees_email", table_name="employees")
    op.drop_table("employees")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_index("ix_users_username", table_name="users")
    op.drop_table("users")
    op.execute("DROP TYPE IF EXISTS employeestatus")

    # ── Restore original employees table ────────────────────────────────────
    op.create_table(
        "employees",
        sa.Column(
            "id", sa.Integer, primary_key=True, autoincrement=True
        ),
        sa.Column("name", sa.String(100), nullable=False),
        sa.Column("email", sa.String(255), unique=True, nullable=False),
        sa.Column("designation", sa.String(100), nullable=False),
        sa.Column("joining_date", sa.Date, nullable=False),
        sa.Column("is_active", sa.Boolean, server_default=sa.text("true")),
        sa.Column(
            "created_at",
            sa.DateTime,
            server_default=sa.text("CURRENT_TIMESTAMP"),
        ),
    )
