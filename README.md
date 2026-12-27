# Microsoft Fabric | Delivery promise control tower

Which depot needs intervention? A parcel can miss its promise before a delivery scan ever arrives. This Warehouse SQL model keeps overdue open parcels in the denominator.

## Run the model

Run `python verify.py` with Python 3.10+. It executes the same window and aggregation SQL in an in-memory SQLite database. No services or credentials are required.

For a Fabric Warehouse sandbox, run setup.sql once in an empty schema, then run performance.sql. The SQL uses UTC minute offsets from the beginning of a shift. Change the single cutoff to replay a shift.

```text
append-only scans -> latest visible scan per parcel -> due cohort -> depot SLA
```

| Depot | Due | On time | Open overdue | Late delivered | On time % |
|---|---:|---:|---:|---:|---:|
| Kochi | 3 | 1 | 1 | 1 | 33.33 |
| Pune | 2 | 2 | 0 | 0 | 100 |

Kochi needs a recovery list for outstanding parcels. A delivered-only metric would report 50%. A parcel due exactly at the cutoff is still in its grace minute. Delivery at the promise minute counts as on time.

## Operational handoff

In Fabric Data Factory, land immutable scan batches, validate scan IDs and stable promises, then refresh the Warehouse report. Stop publication on a conflicting scan ID. Monitor the gap between the latest source arrival and the cutoff. The exercise assumes one clock and one stable depot per parcel. A real network needs separate event and ingestion timestamps to replay late arrivals accurately.

## Portfolio summary

Designed a Fabric Warehouse SLA model using SQL window functions and point-in-time tests. Identified a 16.67 percentage point reporting bias in the sample depot.

All results use synthetic data. No production impact is claimed. Built for [Analyticliya](https://analyticliya.in/free-practice-tests).
