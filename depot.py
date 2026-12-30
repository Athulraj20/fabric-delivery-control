"""Python 3.10+ | synthetic depot experiment | no network or files."""
from fractions import Fraction


def scores(on_time, late, pending):
    if min(on_time, late, pending) < 0:
        raise ValueError("Negative parcel count")
    complete = on_time + late
    due = complete + pending
    return (Fraction(on_time, complete) if complete else None,
            Fraction(on_time, due) if due else None)


if __name__ == "__main__":
    south = scores(8, 2, 0)[0]
    for pending in range(5):
        closed, due = scores(6, 4 - pending, pending)
        if due != Fraction(3, 5) or (closed > south) != (pending >= 3):
            raise AssertionError(pending)
        print(pending, format(float(closed), ".1%"), format(float(due), ".0%"),
              "North" if closed > south else "South")
    if scores(0, 0, 0) != (None, None) or scores(0, 0, 3) != (None, 0):
        raise AssertionError("Empty cohorts")
