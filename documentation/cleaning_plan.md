# Cleaning plan (Prompt 5.2)

**Status:** decided 2026-12-02. Trevor asked the assistant to make each decision by the rules in the course instructions; each "My decision" cell names the rule it rests on. Trevor approved the plan on that basis. Nothing has been carried out yet; only these steps go into the cleaning script (Prompt 5.3).

Evidence comes from `documentation/data_audit.md` and a read-only count on the raw sheet. "Scope" means coal rows at regulated plants (5,128 rows), which is itself step S1.

Expected result with these decisions: **5,128 rows** (no rows dropped after S1).

## A. Scope and structure

| Step | What | Evidence | Options (rows affected) | Recommended, and why | My decision |
| --- | --- | --- | --- | --- | --- |
| S1 | Keep only coal rows at regulated utility plants | Sheet has 36,356 rows of all fuels. Coal: 6,835. Coal at regulated (REG) plants: 5,128, all with a cost. The 1,707 non-regulated coal rows all have cost withheld (".") | **A.** Keep coal + REG (removes 31,228; leaves 5,128). **B.** Keep all coal (leaves 6,835, but 1,707 have no cost, so they can't be used for either target). **C.** Keep all fuels (no) | **A.** It matches the decision-maker (a regulated utility's fuel buyer), and the other coal rows have no price | |
| S2 | Rename columns to short, clear names | Raw names have line breaks and mixed styles (e.g. "Average Heat\nContent", "FUEL_COST") | **A.** Rename all to snake_case, e.g. `heat_mmbtu_per_ton`, `sulfur_pct`, `ash_pct`, `moisture_pct`, `fuel_cost_cents` (no rows affected). **B.** Keep raw names | **A.** Easier to read and type; codebook keeps the raw name of each | |
| S3 | Set column types | `fuel_cost`, `moisture_content` and `chlorine_content` load as text because other fuels hold "." | **A.** Convert those to numbers; keep `plant_id`, `operator_id`, mine ID and county as text IDs (no rows affected). **B.** Leave as is | **A.** Numbers stored as text can't be averaged or modeled | |
| S4 | Drop columns that carry nothing after S1 | After S1 these are constant or empty: `year` (all 2024), `fuel_group` (all Coal), `regulated` (all REG), both natural-gas contract columns (all empty). `balancing_authority_code` is not in the data dictionary | **A.** Drop those 6 columns (no rows affected). **B.** Keep them | **A.** They add nothing to the analysis; they stay in the raw file | |

## B. Problems from the audit

| Step | Problem | Evidence | Options (rows affected) | Recommended, and why | My decision |
| --- | --- | --- | --- | --- | --- |
| P1 | Rows that are exact copies of another row | 84 rows in scope (42 pairs) match another row in all 32 columns. The file has no receipt ID, and EIA tells plants to report purchases separately | **A.** Keep all as separate deliveries (0 rows). **B.** Drop the second copy of each pair (removes 42). **C.** Keep all and add a flag column `exact_copy` (0 rows removed; 84 flagged) | **C.** There is no evidence they are errors. The flag lets Part 6 check whether they change any result | |
| P2 | No unique ID for a row | Plant + month + supplier + purchase type + fuel + mine + contract date still repeats for 1,026 scope rows | **A.** Accept and document: one row = one receipt record as reported (0 rows). **B.** Combine rows to one per plant-month-supplier-purchase type, summing tons and averaging cost (changes the unit of analysis) | **A.** Combining would change what a row means and mix different shipments | |
| P3 | Fuel cost = 0 | 1 row: Columbia (WI), September, supplier "COAL SALES", 15,596 tons | **A.** Keep the row, set cost to missing (it then drops out of every cost calculation). **B.** Drop the row (removes 1). **C.** Keep cost = 0 | **B.** Cost is the outcome; a row with no usable outcome adds nothing to either model. Logged with its count | |
| P4 | Coal cost above $10 per MMBtu | 3 rows: Welsh (Feb), Northside Generating Station (Jul, Aug). Max $24.12. Median $2.35 | **A.** Keep as is. **B.** Keep the rows, set cost to missing. **C.** Drop (removes 3). **D.** Keep and add a flag `cost_over_10` (3 flagged) | **D.** They may be real (small or special deliveries). Part 6 checks whether they move results, as the course asks | |
| P5 | Moisture = 0% | 12 rows (6 bituminous, 6 subbituminous). Coal always holds some moisture | **A.** Keep the rows, set moisture to missing (12 values). **B.** Drop the rows (removes 12). **C.** Keep 0 | **A.** Moisture is the strongest driver (−0.56); a false 0 would pull its pattern. Keeping the rows keeps their price for other comparisons | |
| P6 | Mercury = 0 and chlorine = 0 in most rows | Mercury 0 in 4,134 rows (80.6%); chlorine 0 in 4,803 (93.7%). Likely "not tested." Weak links with price (−0.15, 0.05) | **A.** Keep both columns unchanged and don't use them as drivers. **B.** Set 0 to missing (leaves 81% and 94% missing). **C.** Drop both columns (no rows affected) | **C.** Mostly not measured and not part of the question; they stay in the raw file | |
| P7 | Contract expiration date in MMYY with leading zero dropped | 574 rows have 3 digits (e.g. "125" = 01/25); 4,045 have 4 digits; 509 are "." (spot purchases have none); 4 contract rows have no date | **A.** Rebuild as a real date (pad to 4 digits, MMYY → first day of that month) and create `months_to_expiration` from the delivery month; spot and the 4 undated contracts get missing (0 rows removed). **B.** Drop the column | **A.** "Months left on the contract" is known when buying, so it's a fair driver for the predictive models | |
| P8 | "New contract" is a small third purchase type | C 4,573 · NC 50 · S 505 | **A.** Keep `purchase_type` as is and add `purchase_group` = Contract (C + NC) or Spot. **B.** Keep three types only | **A.** NC is a contract; 50 rows is too few for its own group. The original column stays | |
| P9 | Missing primary transport mode | 11 rows | **A.** Keep, label "Not reported" (0 rows removed). **B.** Keep, set missing. **C.** Drop (removes 11) | **A.** Keeps the rows and makes the gap visible in charts | |
| P10 | Missing mine type or mine state | 24 rows missing mine type, 18 missing mine state | **A.** Keep, label "Not reported". **B.** Drop (removes up to 24) | **A.** Same reason as P9 | |
| P11 | Supplier names with extra spaces or comma spacing | 676 rows have extra spaces or uneven comma spacing (corrected 2026-12-02 from 782, which wrongly counted an upper-casing step that is not part of option A); one supplier appears under two spellings ("IRON COAL SALES,LLC" / "IRON COAL SALES, LLC") | **A.** Trim and collapse spaces, standardize ", " (676 values tidied; 125 → 124 supplier names). **B.** Leave as is | **A.** Otherwise one supplier counts as two | |
| P12 | Heat content outside the reference ranges used in the audit | 582 rows: bituminous 14.1–21.0 MMBtu/ton (113 rows), subbituminous 15.7–17.0 (469 rows). The audit's ranges were general reference values, not from EIA's dictionary | **A.** No change (0 rows). **B.** Flag them. **C.** Drop (removes 582) | **A.** The values look like ordinary lower-grade coal rather than errors, and the ranges themselves were too strict. Not worth acting on without a verified source | |
| P13 | Very small coal-type groups | Refined coal (RC) 11 rows, waste coal (WC) 8 rows; lignite 93 | **A.** Keep five types. **B.** Add `coal_type` with RC + WC grouped as "Other coal" (19 rows); keep `energy_source` as is. **C.** Drop RC and WC (removes 19) | **B.** Groups under 30 rows give unreliable averages (the course flags them); grouping keeps the rows | |

## C. New variables the analysis needs

| Step | New variable | How it's built | Recommended | My decision |
| --- | --- | --- | --- | --- |
| N1 | `cost_per_mmbtu` | `fuel_cost_cents / 100` (dollars per million Btu) | Yes: the **numeric target** | |
| N2 | `above_median` | 1 if `cost_per_mmbtu` is above that month's median (computed after all row steps), else 0; a value equal to the median counts as 0 | Yes: the **yes/no target** | |
| N3 | `spot` | 1 if purchase type is S, else 0 | Yes: lets purchase type enter the correlation matrix | |
| N4 | `purchase_group`, `months_to_expiration`, `coal_type`, flags `exact_copy`, `cost_over_10` | From P1, P4, P7, P8, P13 | Only if those steps are approved | |

## Row accounting with these decisions

| Step | Rows before | Rows after |
| --- | --- | --- |
| Raw sheet | 36,356 | 36,356 |
| S1 keep coal + regulated | 36,356 | 5,128 |
| P3 cost = 0 set to missing (row kept) | 5,128 | 5,128 |
| **Processed file** | | **5,128** |
