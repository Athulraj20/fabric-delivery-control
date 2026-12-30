# Why the worst depot can top your delivery leaderboard

At 2 pm, dispatch reviews ten parcels per depot that were due by noon. North has six on-time deliveries, no confirmed late deliveries and four parcels still open. South has eight on-time deliveries and two confirmed late deliveries. A completed-only dashboard ranks North first.

## Ask which decision the report supports

If the question is “What share of completed deliveries arrived on time?”, North scores 6/6 and South scores 8/10. If dispatch wants to know which team met more promises by the cutoff, North scores 6/10 and South scores 8/10. The same observations now put South first.

The second question needs an independent list of promises. A scan log alone cannot identify parcels that never emitted an event.

## Run a controlled change

Keep the six successes at North fixed. Convert one confirmed miss at a time into an open parcel. Each step removes evidence of completion without fixing a single delivery.

| Open at North | Completed-only | All due | Completed-only leader |
|---:|---:|---:|---|
| 0 | 60.0% | 60% | South |
| 1 | 66.7% | 60% | South |
| 2 | 75.0% | 60% | South |
| 3 | 85.7% | 60% | North |
| 4 | 100.0% | 60% | North |

The ranking flips at three open deliveries because 6/7 exceeds 8/10. The apparent gain is entirely due to a shrinking denominator.

## Implement the check

Build one record per due parcel from the manifest. Select only scans known at the reporting cutoff, resolve duplicates and left join them to that manifest. Put scan filters in the scan subquery or join condition. Filtering unmatched scan timestamps in the final WHERE clause silently removes open parcels.

Publish on-time, confirmed late and open counts alongside the rate. Check that they sum to all due parcels. With zero due parcels, leave the rate undefined. A missing scan means the system lacks confirmation, so distinguish an open record from proof of late delivery.

## A useful regression test

Ask a reviewer to delete a late scan from a synthetic copy. The all-due KPI should remain stable, while the open count rises. If the headline improves, inspect the join and denominator before investigating depot performance.

The exercise uses standard Python and synthetic counts. It tests metric semantics independently of the warehouse engine.

## Download and reproduce

Run [the standalone SQLite query](depot-check.sql) in a local SQLite 3 editor. It creates no tables. Change the cutoff from 840 to 870 minutes after midnight. North receives a late delivery scan at 2:30 pm. Its completed-only score drops from 100% to 85.7%, while its all-due score stays at 60%. A repeat scan for parcel 1 should never increase the denominator. This SQL exercise is independent of the Fabric Warehouse setup.

[Download the project ZIP](https://github.com/Athulraj20/fabric-delivery-control/archive/refs/heads/main.zip) or open the [single Python file](depot.py) and choose Download raw file. Run `python depot.py` from the extracted folder with Python 3.10 or later. No account, packages or cloud resources are required.

For a companion exercise, [trace the ingestion and reporting stages in Fabric](https://analyticliya.in/tools/fabric).

Analyticliya engineering lab · AI-assisted article and code. Results checked against the included Python program.
