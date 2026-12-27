"""Keep the latest complete snapshot in each retained calendar period."""
import sys
from datetime import date


def expired(markers):
    days = set()
    for marker in markers:
        name, _, leaf = marker.strip().partition('/')
        if leaf == 'complete':
            day = date.fromisoformat(name)
            if day.isoformat() == name:
                days.add(day)
    ordered = sorted(days, reverse=True)
    keep = set(ordered[:7])
    for count, key in [(4, lambda d: d.isocalendar()[:2]), (3, lambda d: (d.year, d.month))]:
        periods = {}
        for day in ordered:
            periods.setdefault(key(day), day)
        keep.update(list(periods.values())[:count])
    return sorted(days - keep)


if __name__ == '__main__':
    for day in expired(sys.stdin):
        print(day)
