import sqlite3
from pathlib import Path

db = sqlite3.connect(":memory:")
db.executescript(Path("setup.sql").read_text())
sql = Path("performance.sql").read_text()


def at(minute):
    return db.execute(sql.replace("90 AS cutoff", f"{int(minute)} AS cutoff")).fetchall()


assert at(20) == []
assert at(90) == [("Kochi", 3, 1, 1, 1, 33.33), ("Pune", 2, 2, 0, 0, 100)]
assert at(106)[0][1:5] == (3, 1, 0, 2)
db.execute("INSERT INTO scans SELECT * FROM scans WHERE scan_id=2")
assert at(90)[0][1] == 3
print("PASS: empty cohort, cutoff, late delivery and replay")
