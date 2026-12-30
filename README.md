# Microsoft Fabric | Delivery promise control tower

Which depot needs intervention? A parcel can miss its promise before a delivery scan ever arrives. This Warehouse SQL model keeps overdue open parcels in the denominator.

**Try the edge case** — [Would yesterday’s report change today?](FIELD-NOTE.md) · Reproducible Python exercise

**Downloadable experiment** · [Why the worst depot can top your delivery leaderboard](depot.md) · [Python source](depot.py)

## Scale lab

Import [Delivery.ipynb](Delivery.ipynb) into a Fabric PySpark notebook or run `python scale.py` with PySpark 3.5.6 and Java 17. No Lakehouse writes. Eight hubs each have 12,500 due parcels. Of 200,000 scans, 20,000 are duplicate deliveries. The latest scan per parcel yields 60% on time, 20% overdue and 20% late. Counting only completed deliveries inflates the rate to 75%. Ties here are identical copies. Use a source sequence to resolve real same-minute changes.

```mermaid
flowchart LR
  N0["100k parcels"]
  N1["200k scan events"]
  N2["Window by parcel"]
  N3["8 hub controls"]
  N0 --> N1 --> N2 --> N3
```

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

## Execution evidence

Delivery.ipynb passed on Microsoft Fabric Spark and local Spark with 200,000 scans. Each of eight depots returned 12,500 due, 7,500 on time and 2,500 still open. Excluding open parcels inflates the rate from 60% to 75%. This run validates the notebook only. It does not test the separate Warehouse SQL runtime.

## Native SQL validation

In a fresh Microsoft Fabric Warehouse on trial capacity, setup.sql and performance.sql succeeded together. Eight synthetic scans for six parcels produced the following results at minute 90.

| Depot | Due | On time | Overdue | Late | SLA |
|---|---:|---:|---:|---:|---:|
| Kochi | 3 | 1 | 1 | 1 | 33.33% |
| Pune | 2 | 2 | 0 | 0 | 100.00% |

The minute 105 delivery remains invisible at cutoff, the parcel due exactly at minute 90 is excluded, and delivery exactly at the promise counts as on time. Reproduce by running setup once in an empty Warehouse and rerunning only performance.sql.

[Hands-on tutorial — How a depot scored 100% with two overdue parcels](TUTORIAL.md)
