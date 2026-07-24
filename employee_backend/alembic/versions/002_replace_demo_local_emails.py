"""Replace reserved demo.local addresses with valid example.com addresses.

Revision ID: 002
Revises: 001
Create Date: 2026-07-24
"""

from alembic import op


revision = "002"
down_revision = "001"
branch_labels = None
depends_on = None


def upgrade() -> None:
    for table in ("users", "employees"):
        op.execute(
            f"UPDATE {table} "
            "SET email = replace(email, '@demo.local', '@example.com') "
            "WHERE email LIKE '%@demo.local'"
        )


def downgrade() -> None:
    for table in ("users", "employees"):
        op.execute(
            f"UPDATE {table} "
            "SET email = replace(email, '@example.com', '@demo.local') "
            "WHERE email LIKE '%@example.com'"
        )
