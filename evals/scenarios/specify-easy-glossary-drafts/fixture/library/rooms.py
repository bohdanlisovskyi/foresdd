"""Study rooms."""

from dataclasses import dataclass
from datetime import datetime


@dataclass
class Reservation:
    """A study room booked by a member for a fixed time slot."""

    room: str
    member_id: str
    start: datetime
    end: datetime
