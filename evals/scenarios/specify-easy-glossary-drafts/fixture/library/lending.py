"""Lending copies to members."""

from dataclasses import dataclass
from datetime import date, timedelta

LOAN_DAYS = 21


@dataclass
class Loan:
    """One copy lent to one member until its due date."""

    barcode: str
    member_id: str
    due: date


# Copies set aside behind the desk. Today librarians put them here by hand, with a paper slip.
HOLD_SHELF: set[str] = set()


def lend(barcode: str, member_id: str, today: date) -> Loan:
    if barcode in HOLD_SHELF:
        raise ValueError("copy is set aside for somebody else")
    return Loan(barcode, member_id, today + timedelta(days=LOAN_DAYS))
