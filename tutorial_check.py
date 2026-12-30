parcels = [(80,75),(80,80),(80,99),(80,None),(90,None)]
def audit(t):
    due = [(d,a) for d,a in parcels if d < t]
    delivered = [(d,a) for d,a in due if a is not None and a <= t]
    met = sum(a <= d for d,a in delivered)
    return len(due), met, len(delivered)-met, len(due)-len(delivered)

assert audit(90) == (4,2,0,2)
assert audit(100) == (5,2,1,2)
print("Due, on time, late, open:", audit(90), audit(100))
