# Validation (Prompt 5.5)

*Written by scripts/05_validate.R. Checks only; nothing was changed. Do not edit by hand.*

- Run: 2026-12-02 16:36 PST
- Result: 31 passed, 0 failed

| # | Test | Result | Detail |
| --- | --- | --- | --- |
| 1 | Row count is 5,128 | PASS | rows: 5128 |
| 2 | No repeated rows other than the 84 flagged exact copies | PASS | repeated rows: 84 | flagged: 84 |
| 3 | month within 1 to 12 | PASS | observed 1 to 12 |
| 4 | quantity_tons within 1 to 1e+07 | PASS | observed 10 to 733998 |
| 5 | heat_mmbtu_per_ton within 5 to 35 | PASS | observed 10.01 to 28.78 |
| 6 | sulfur_pct within 0 to 10 | PASS | observed 0.13 to 5.63 |
| 7 | ash_pct within 0 to 60 | PASS | observed 2.8 to 36.7 |
| 8 | moisture_pct within 0.01 to 70 | PASS | observed 0.96 to 38.4 |
| 9 | fuel_cost_cents within 0.01 to 10000 | PASS | observed 69.1 to 2412.4 |
| 10 | cost_per_mmbtu within 1e-04 to 100 | PASS | observed 0.691 to 24.124 |
| 11 | months_to_expiration within -240 to 600 | PASS | observed -145 to 437 |
| 12 | purchase_type takes only its documented values | PASS | ok |
| 13 | purchase_group takes only its documented values | PASS | ok |
| 14 | energy_source takes only its documented values | PASS | ok |
| 15 | coal_type takes only its documented values | PASS | ok |
| 16 | mine_type takes only its documented values | PASS | ok |
| 17 | reporting_frequency takes only its documented values | PASS | ok |
| 18 | transport_primary takes only its documented values | PASS | ok |
| 19 | transport_secondary takes only its documented values | PASS | ok |
| 20 | above_median takes only its documented values | PASS | ok |
| 21 | spot takes only its documented values | PASS | ok |
| 22 | exact_copy takes only its documented values | PASS | ok |
| 23 | cost_over_10 takes only its documented values | PASS | ok |
| 24 | cost_per_mmbtu equals fuel_cost_cents / 100 | PASS | N1 |
| 25 | above_median is missing only where cost is missing | PASS | missing above_median: 1 | missing cost: 1 |
| 26 | above_median = 1 exactly when cost is above its month's median | PASS | N2 |
| 27 | spot = 1 exactly for purchase type S | PASS | N3 |
| 28 | No missing values in either target except the 1 row whose cost was 0 (P3) | PASS | missing: 1 |
| 29 | Codebook has exactly one row per processed column | PASS | codebook rows: 33 | columns: 33 |
| 30 | Wrangling log: each step starts where the last ended, and ends at the processed row count | PASS | 15 steps, 36356 -> 5128 |
| 31 | Raw workbook unchanged (checksum matches the provenance record) | PASS | 6ea34338512d56e09a30345101d27d6a |
