# Would yesterday’s report change today?

A depot promises two parcels by minute 60. Both arrive on time, but one scan reaches the warehouse at minute 80. A snapshot using only delivery time silently changes what the duty manager saw at minute 60.

Keep the due cutoff fixed. Vary the knowledge cutoff to produce an as-reported view and a restated view.

## Reproduce locally

Copy this block into a Python 3.10+ shell or run it as a script. It uses synthetic data and the standard library. Keep assertions enabled.

```python
manifest = {"A": 60, "B": 60, "C": 90}
# parcel, delivery minute, arrival in warehouse
scans = [("A", 50, 55), ("B", 58, 80)]

def snapshot(due_cutoff, known_by):
    due = {k for k, due_at in manifest.items() if due_at <= due_cutoff}
    good = {k for k, event, arrival in scans
            if k in due and arrival <= known_by and event <= manifest[k]}
    return len(good), len(due)

assert snapshot(60, 60) == (1, 2)
assert snapshot(60, 79) == (1, 2)
assert snapshot(60, 80) == (2, 2)
assert snapshot(30, 30) == (0, 0)
print("As reported: 1/2. Restated: 2/2.")
```

## Interpret the result

Treat zero due parcels as an undefined rate. In Warehouse SQL, filter the scans before the left join so missing scans stay in the denominator. This example assumes a fixed manifest and immutable delivery facts. Version corrections separately.

For a pipeline review, use the [DP-700 worked examples](https://analyticliya.in/dp-700/practice-questions) and explain where to capture arrival time so a replay preserves the first report.

Published by Analyticliya as a companion to [the original lab](TUTORIAL.md).
