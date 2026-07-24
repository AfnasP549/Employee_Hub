"""
Unit tests for the tenure/green-flag business logic in employee_service.py.

These tests are pure Python — no database, no HTTP calls needed.
Run with:  pytest tests/test_tenure_flag.py -v
"""
import pytest
from datetime import date, timedelta
from unittest.mock import MagicMock

from app.services.employee_service import compute_tenure_years, compute_flag_green
from app.models.employee import EmployeeStatus


def make_employee(date_of_joining: date, status: EmployeeStatus) -> MagicMock:
    emp = MagicMock()
    emp.date_of_joining = date_of_joining
    emp.status = status
    return emp


# ---------------------------------------------------------------------------
# compute_tenure_years
# ---------------------------------------------------------------------------
class TestComputeTenureYears:
    def test_exactly_6_years(self):
        joining = date.today().replace(year=date.today().year - 6)
        assert compute_tenure_years(joining) == 6

    def test_anniversary_not_yet_this_year(self):
        # Join on Dec 31 of 7 years ago → anniversary hasn't passed yet
        today = date.today()
        joining = date(today.year - 7, 12, 31)
        expected = 6 if (today.month, today.day) < (12, 31) else 7
        assert compute_tenure_years(joining) == expected

    def test_exactly_5_years_today(self):
        joining = date.today().replace(year=date.today().year - 5)
        assert compute_tenure_years(joining) == 5

    def test_joined_today(self):
        assert compute_tenure_years(date.today()) == 0

    def test_joined_tomorrow_would_be_negative_returns_zero(self):
        future = date.today() + timedelta(days=1)
        assert compute_tenure_years(future) == 0

    def test_10_years(self):
        joining = date(date.today().year - 10, 1, 1)
        assert compute_tenure_years(joining) == 10

    def test_just_over_5_years(self):
        # 5 years and 1 day → still 5 whole years
        joining = date.today() - timedelta(days=365 * 5 + 1)
        tenure = compute_tenure_years(joining)
        assert tenure >= 5


# ---------------------------------------------------------------------------
# compute_flag_green
# ---------------------------------------------------------------------------
class TestComputeFlagGreen:
    def _long_active(self):
        joining = date(date.today().year - 8, 1, 1)  # 8 years ago → 8 yrs tenure
        return make_employee(joining, EmployeeStatus.active)

    def _long_inactive(self):
        joining = date(date.today().year - 8, 1, 1)
        return make_employee(joining, EmployeeStatus.inactive)

    def _short_active(self):
        joining = date.today().replace(year=date.today().year - 3)  # 3 years
        return make_employee(joining, EmployeeStatus.active)

    def _exactly_5_active(self):
        joining = date.today().replace(year=date.today().year - 5)
        return make_employee(joining, EmployeeStatus.active)

    def test_long_tenured_active_is_green(self):
        assert compute_flag_green(self._long_active()) is True

    def test_long_tenured_inactive_is_not_green(self):
        assert compute_flag_green(self._long_inactive()) is False

    def test_short_tenured_active_is_not_green(self):
        assert compute_flag_green(self._short_active()) is False

    def test_exactly_5_years_active_is_not_green(self):
        """Boundary: exactly 5 years must NOT be flagged (rule is strictly > 5)."""
        assert compute_flag_green(self._exactly_5_active()) is False

    def test_6_years_active_is_green(self):
        joining = date(date.today().year - 6, 1, 1)
        emp = make_employee(joining, EmployeeStatus.active)
        assert compute_flag_green(emp) is True
