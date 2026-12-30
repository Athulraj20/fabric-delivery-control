# How a depot scored 100% with two overdue parcels

A dashboard turns green while customers are still waiting. Rebuild the denominator at a fixed reporting time.

## Predict the result

At minute 90, four parcels were due at minute 80. Two arrived at 75 and 80. One arrives at 99 and one has no delivery. A fifth parcel is due exactly at 90. Which parcels count?

## Run a small counterexample

From the repository root run `python tutorial_check.py` with Python 3 and assertions enabled. This is a local logic check using synthetic records. It does not execute the platform engine.

Only the two delivered parcels are visible in a delivered-only report. Both were on time. The due cohort contains four parcels, two on time and two open. Its score is 50%. At minute 100 the third parcel is late and the fifth enters the cohort.

## Compare with the project

[performance.sql](performance.sql) removes future scans before ranking by parcel. Filtering after ranking could discard the earlier open scan. The strict due-time boundary excludes the fifth parcel at minute 90.

## Extend the exercise

Reconcile due = on time + late + open at each cutoff. If due parcels can have no scans at all, start from a manifest and left join the latest eligible scan. A scan-only source cannot reveal those missing parcels.

[Analyticliya project walkthrough](https://analyticliya.in/projects/fabric-delivery-control) · [Project setup](README.md)
