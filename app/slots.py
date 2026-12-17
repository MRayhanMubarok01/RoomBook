"""Konversi kolom bookings.time_slot (VARCHAR 50) ke waktu mulai dan selesai.

Format baru: 2026-12-18T10:00/2026-12-18T12:00
Format seed: 08:00 - 10:00 (tanpa tanggal, dianggap berlaku setiap hari)
"""
from datetime import datetime, timedelta, timezone

WIB = timezone(timedelta(hours=7))
FMT = "%Y-%m-%dT%H:%M"


def now():
    return datetime.now(WIB).replace(tzinfo=None)


def to_local(value):
    if value.tzinfo:
        value = value.astimezone(WIB).replace(tzinfo=None)
    return value.replace(second=0, microsecond=0)


def encode(start, end):
    return f"{start.strftime(FMT)}/{end.strftime(FMT)}"


def decode(slot):
    """Kembalikan (mulai, selesai): datetime, atau time untuk format seed."""
    if "/" in slot:
        return tuple(datetime.strptime(p, FMT) for p in slot.split("/"))
    return tuple(datetime.strptime(p.strip(), "%H:%M").time() for p in slot.split("-"))


def overlaps(start, end, slot):
    old_start, old_end = decode(slot)
    if isinstance(old_start, datetime):
        return start < old_end and end > old_start
    day = start.date() - timedelta(days=1)
    while day <= end.date():
        if start < datetime.combine(day, old_end) and end > datetime.combine(day, old_start):
            return True
        day += timedelta(days=1)
    return False


def is_current(slot):
    """Booking masih berlaku (sedang berjalan atau akan datang)."""
    end = decode(slot)[1]
    return not isinstance(end, datetime) or end > now()


def as_text(value):
    return value.strftime(FMT if isinstance(value, datetime) else "%H:%M")
