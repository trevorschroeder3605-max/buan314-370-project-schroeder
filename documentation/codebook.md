# Codebook (Prompt 5.4)

*Written by scripts/04_codebook.R from the processed data. Do not edit by hand.*

- Data: data/processed/coal_receipts_2024.csv, 5,128 rows x 33 columns
- Codebook rows: 33. Columns in the processed file: 33 (they match).
- "Missing" counts blank, NA and "." values, shown as count (percent). "Observed values or range" and "Missing" are computed from the processed file. Definitions come from EIA's data dictionary (workbook sheet "Page 7 File Layout") or, for variables this project created, from documentation/cleaning_plan.md.

| Name | Label | Type | Units | Observed values or range | Missing | From (raw column) | Transformation | Definition source |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| month | Month the fuel was received | Whole number | month (1-12) | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | 0 (0.0%) | MONTH | None | EIA dictionary (Page 7) "Month" |
| plant_id | EIA plant identification number | Text ID | none | 153 distinct values | 0 (0.0%) | Plant Id | Stored as text (S3) | EIA dictionary (Page 7) "Plant ID" |
| plant_name | Plant name | Text | none | 153 distinct values | 0 (0.0%) | Plant Name | None | EIA dictionary (Page 7) "Plant Name" |
| plant_state | State the plant is located in | Category | postal code | 33 distinct values | 0 (0.0%) | Plant State | None | EIA dictionary (Page 7) "State" |
| purchase_type | Purchase type: C = contract, NC = new contract, S = spot purchase | Category | none | C, NC, S | 0 (0.0%) | Purchase Type | None | EIA dictionary (Page 7) "Contract_Type" |
| contract_exp_mmyy | Date the contract expires, as reported (MMYY; 3 digits where the leading zero was dropped; "." = no date) | Text | MMYY | 50 distinct values | 509 (9.9%) | Contract Expiration Date | None: kept as reported (the cleaned date is contract_expiration) | EIA dictionary (Page 7) "Contract Exp_Date" |
| energy_source | Fuel code: BIT bituminous, SUB subbituminous, LIG lignite, RC refined coal, WC waste/other coal | Category | none | BIT, LIG, RC, SUB, WC | 0 (0.0%) | ENERGY_SOURCE | None | EIA dictionary (Page 7) "Energy Source" |
| mine_type | Type of coal mine: P preparation plant, S surface, U underground, U/S or S/U both | Category | none | Not reported, P, S, U | 0 (0.0%) | Coalmine Type | Missing labeled "Not reported" (P10) | EIA dictionary (Page 7) "CoalMine_Type" |
| mine_state | State (or country code) where the coal was mined | Category | postal or country code | 19 distinct values | 0 (0.0%) | Coalmine State | Missing labeled "Not reported" (P10) | EIA dictionary (Page 7) "CoalMine_State" |
| mine_county | County where the coal was mined (FIPS code) | Text ID | FIPS code | 59 distinct values | 23 (0.4%) | Coalmine County | Stored as text (S3) | EIA dictionary (Page 7) "CoalMine_County" |
| mine_msha_id | Mine Safety and Health Administration mine ID; NA = not available (foreign mines, docks, multiple mines) | Text ID | none | 134 distinct values | 55 (1.1%) | Coalmine Msha Id | Stored as text (S3) | EIA dictionary (Page 7) "CoalMine_MSHA ID" |
| mine_name | Name of the mine | Text | none | 142 distinct values | 23 (0.4%) | Coalmine Name | None | EIA dictionary (Page 7) "CoalMine_Name" |
| supplier | Company that sold the fuel to the plant | Category | none | 124 distinct values | 0 (0.0%) | SUPPLIER | Spaces trimmed/collapsed, ", " standardized: 676 values, 125 -> 124 names (P11) | EIA dictionary (Page 7) "Supplier" |
| quantity_tons | Quantity of coal received | Decimal | tons | 10 to 733998 | 0 (0.0%) | QUANTITY | None | EIA dictionary (Page 7) "Quantity" (tons for coal) |
| heat_mmbtu_per_ton | Average heat content of the fuel | Decimal | million Btu per ton | 10.01 to 28.78 | 0 (0.0%) | Average Heat Content | Renamed (S2) | EIA dictionary (Page 7) "Average_Heat Content" |
| sulfur_pct | Average sulfur content by weight | Decimal | percent | 0.13 to 5.63 | 0 (0.0%) | Average Sulfur Content | Renamed (S2) | EIA dictionary (Page 7) "Average_Sulfur_Content" |
| ash_pct | Average ash content by weight | Decimal | percent | 2.8 to 36.7 | 0 (0.0%) | Average Ash Content | Renamed (S2) | EIA dictionary (Page 7) "Average_Ash_Content" |
| fuel_cost_cents | All costs to buy and deliver the fuel to the plant | Decimal | cents per million Btu | 69.1 to 2412.4 | 1 (0.0%) | FUEL_COST | Text to number (S3); 1 value of 0 set to missing (P3) | EIA dictionary (Page 7) "Fuel-Cost" |
| operator_name | Utility or company that operates the plant | Text | none | 93 distinct values | 0 (0.0%) | Operator Name | None | EIA dictionary (Page 7) "Operator Name" |
| operator_id | EIA utility identification number | Text ID | none | 93 distinct values | 0 (0.0%) | Operator Id | Stored as text (S3) | EIA dictionary (Page 7) "Operattor ID" |
| reporting_frequency | Plant's reporting frequency: M monthly, A annual | Category | none | A, M | 0 (0.0%) | Reporting Frequency | None | EIA dictionary (Page 7) "Respondent Frequency" |
| transport_primary | Transport mode for the longest distance: RR rail, RV river, GL Great Lakes, TP tidewater piers, WT other water, TR truck, TC tramway/conveyor, SP slurry pipeline, PL pipeline | Category | none | Not reported, RR, RV, TC, TP, TR, WT | 0 (0.0%) | Primary Transportation Mode | Missing labeled "Not reported" (P9) | EIA dictionary (Page 7) "Primary/Secondary Mode of Transportation" |
| transport_secondary | Transport mode for the second-longest distance (same codes); blank if none | Category | none | GL, RR, RV, TC, TR | 4,904 (95.6%) | Secondary Transportation Mode | None | EIA dictionary (Page 7) "Primary/Secondary Mode of Transportation" |
| moisture_pct | Moisture content by weight | Decimal | percent | 0.96 to 38.4 | 12 (0.2%) | Moisture Content | Text to number (S3); 12 values of 0 set to missing (P5) | EIA dictionary (Page 7) "Moisture Content" |
| exact_copy | Row matches another row in all 32 raw columns (1 = yes, 0 = no) | 0/1 | none | 0, 1 | 0 (0.0%) | all raw columns | Created (P1) | Created in this project (cleaning plan P1) |
| cost_over_10 | Cost above $10 per million Btu (1 = yes, 0 = no) | 0/1 | none | 0, 1 | 0 (0.0%) | FUEL_COST | Created (P4) | Created in this project (cleaning plan P4) |
| contract_expiration | Contract expiration as a date (first day of the expiration month) | Date | date | 2012-03-01 to 2060-06-01 | 509 (9.9%) | Contract Expiration Date | 3-digit MMYY padded to 4, then MMYY -> date (P7) | Created in this project (cleaning plan P7) |
| months_to_expiration | Months from the delivery month to the contract's expiration month; negative = contract date before delivery (80 rows, as reported) | Whole number | months | -145 to 437 | 509 (9.9%) | Contract Expiration Date, MONTH | Created (P7) | Created in this project (cleaning plan P7) |
| purchase_group | Contract (C + NC) or Spot (S) | Category | none | Contract, Spot | 0 (0.0%) | Purchase Type | Created (P8) | Created in this project (cleaning plan P8) |
| coal_type | Coal type with small groups combined: Bituminous, Subbituminous, Lignite, Other coal (RC + WC) | Category | none | Bituminous, Lignite, Other coal, Subbituminous | 0 (0.0%) | ENERGY_SOURCE | Created (P13) | Created in this project (cleaning plan P13) |
| cost_per_mmbtu | Delivered cost of the coal. NUMERIC TARGET | Decimal | dollars per million Btu | 0.691 to 24.124 | 1 (0.0%) | FUEL_COST | fuel_cost_cents / 100 (N1) | Created in this project (cleaning plan N1) |
| above_median | Cost above that month's median cost (1 = yes, 0 = no; equal to median = 0). YES/NO TARGET | 0/1 | none | 0, 1 | 1 (0.0%) | FUEL_COST, MONTH | Created after all row steps (N2) | Created in this project (cleaning plan N2) |
| spot | Spot purchase (1 = yes, 0 = contract or new contract) | 0/1 | none | 0, 1 | 0 (0.0%) | Purchase Type | Created (N3) | Created in this project (cleaning plan N3) |

## Observed values outside the allowed values

None: every category variable takes only its documented values.
