# Wrangling log

One row per cleaning step. Rows before minus rows removed must equal rows after, step by step. Steps and decisions come from documentation/cleaning_plan.md.

<!-- AUTO:START -->
*Written by scripts/03_clean.R. Do not edit by hand.*

| Step | Date | What changed | Why | Rows before | Rows after | Script | Approved by Trevor |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2026-12-07 | S1: Kept coal rows at regulated utility plants (fuel_group = Coal, regulated = REG) | Matches the decision-maker; non-regulated coal rows have no cost | 36,356 | 5,128 | scripts/03_clean.R | Yes (S1) |
| 2 | 2026-12-07 | P1: Added flag exact_copy = 1 for 84 rows that match another row in all 32 columns (no rows removed) | No evidence they are errors; Part 6 checks whether they move results | 5,128 | 5,128 | scripts/03_clean.R | Yes (P1) |
| 3 | 2026-12-07 | S4, P6: Dropped 8 columns: year, fuel_group, regulated, natural_gas_supply_contract_type, natural_gas_delivery_contract_type, balancing_authority_code, average_mercury_content, chlorine_content | Constant, empty or undocumented after S1 (S4); mercury and chlorine mostly not measured and not in the question (P6) | 5,128 | 5,128 | scripts/03_clean.R | Yes (S4, P6) |
| 4 | 2026-12-07 | S2: Renamed 14 columns to clear names (e.g. average_heat_content -> heat_mmbtu_per_ton, fuel_cost -> fuel_cost_cents) | Readable names; the codebook keeps each raw name | 5,128 | 5,128 | scripts/03_clean.R | Yes (S2) |
| 5 | 2026-12-07 | S3: Converted fuel_cost_cents and moisture_pct from text to numbers; stored plant_id, operator_id, mine_msha_id, mine_county and contract_exp_mmyy as text | Numbers stored as text can't be averaged; IDs are labels, not quantities | 5,128 | 5,128 | scripts/03_clean.R | Yes (S3) |
| 6 | 2026-12-07 | P3: Set fuel cost to missing in 1 row where it was 0 (row kept) | A delivered fuel with no cost is implausible; course rule: keep the row, mark the value missing | 5,128 | 5,128 | scripts/03_clean.R | Yes (P3) |
| 7 | 2026-12-07 | P4: Added flag cost_over_10 = 1 for 3 rows above $10 per MMBtu (values kept) | May be real; Part 6 checks whether they move results | 5,128 | 5,128 | scripts/03_clean.R | Yes (P4) |
| 8 | 2026-12-07 | P5: Set moisture to missing in 12 rows where it was 0 (rows kept) | Coal always holds some moisture; a false 0 would distort the strongest driver | 5,128 | 5,128 | scripts/03_clean.R | Yes (P5) |
| 9 | 2026-12-07 | P7: Padded 574 three-digit MMYY dates, built contract_expiration (date) and months_to_expiration; 509 rows have no date (spot purchases and 4 undated contracts) and 80 rows show a negative value (contract date before the delivery month), left as reported | Months left on the contract is known when buying, so it is a fair driver | 5,128 | 5,128 | scripts/03_clean.R | Yes (P7) |
| 10 | 2026-12-07 | P8: Added purchase_group: Contract (C + NC, 4,623 rows) or Spot (S, 505 rows); purchase_type kept | New contract is a contract; 50 rows is too few for its own group | 5,128 | 5,128 | scripts/03_clean.R | Yes (P8) |
| 11 | 2026-12-07 | P9: Labeled 11 missing primary transport modes "Not reported" (rows kept) | Keeps the rows and shows the gap in charts | 5,128 | 5,128 | scripts/03_clean.R | Yes (P9) |
| 12 | 2026-12-07 | P10: Labeled 24 missing mine types and 18 missing mine states "Not reported" (rows kept) | Same reason as P9 | 5,128 | 5,128 | scripts/03_clean.R | Yes (P10) |
| 13 | 2026-12-07 | P11: Trimmed and collapsed spaces and standardized ", " in supplier names: 676 values changed, 125 -> 124 names | One supplier spelled two ways would count as two | 5,128 | 5,128 | scripts/03_clean.R | Yes (P11) |
| 14 | 2026-12-07 | P13: Added coal_type: Bituminous, Subbituminous, Lignite, Other coal (refined + waste coal, 19 rows); energy_source kept | Groups under 30 rows give unreliable averages | 5,128 | 5,128 | scripts/03_clean.R | Yes (P13) |
| 15 | 2026-12-07 | N1-N3: Added cost_per_mmbtu (dollars), above_median (1 = above that month's median, 2,558 rows; 0 = 2,569; missing = 1) and spot (1 = spot purchase) | Numeric target, yes/no target, and purchase type as 0/1 for the correlation matrix | 5,128 | 5,128 | scripts/03_clean.R | Yes (N1-N3) |

**Row accounting:** raw 36,356 rows, minus 31,228 removed at step 1 (S1), equals 5,128 processed rows. No other step removed rows.
**Processed file:** data/processed/coal_receipts_2024.csv, 5,128 rows x 33 columns.
<!-- AUTO:END -->

<!-- PAGEDATA:START -->
*Written by scripts/12_page_data.R. Do not edit by hand.*

**Page data for the interactive report (docs/index.html).** No rows are removed from the processed file. The page holds:
- fig02, figm1, figm2: one value per delivery with a cost (5,127 rows), rounded to 3 decimals. The 1 row with no cost is left out, as in the static figures.
- fig01 and the explorer: counts per $0.25 band from $0 to $10; deliveries above $10 are counted separately, not drawn.
- fig05, fig06, fig09, fig12, figm3: summaries only (box-plot numbers, medians, correlations with their row counts, probability bands of 0.05), rounded to 3 decimals.
- Plant and supplier names are businesses, not people; no identifiers of people are included.
<!-- PAGEDATA:END -->
