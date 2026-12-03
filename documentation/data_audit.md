# Data audit (Prompt 5.1)

*Written by scripts/02_audit_raw.R. Report only: nothing was fixed, dropped or saved. Do not edit by hand.*

- Run: 2026-12-02 16:09 PST
- File: data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx, sheet "Page 5 Fuel Receipts and Costs"
- Rows: 36,356   Columns: 32
- Planned scope (coal at regulated plants), used only to count problems below: 5,128 rows
- One row should be: one fuel receipt at one plant in one month from one supplier under one purchase type. The file has no single ID column.

## Column profile (all rows)

Missing counts blanks and "." as missing. Numeric stats include columns stored as text that hold numbers.

| Column (raw name) | Name in R | Stored as | Missing | Distinct | Min | Median | Mean | Max | Most common values (count) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| YEAR | year | numeric | 0.0% | 1 | 2,024 | 2,024 | 2,024 | 2,024 |  |
| MONTH | month | numeric | 0.0% | 12 | 1 | 7 | 6.46 | 12 |  |
| Plant Id | plant_id | numeric | 0.0% | 967 | 3 | 7,917 | 25,241.85 | 67,766 |  |
| Plant Name | plant_name | character | 0.0% | 967 |  |  |  |  | Hartwell Energy Facility (624); Hawk Road Facility (572); Doyle Energy Facility (520) |
| Plant State | plant_state | character | 0.0% | 49 |  |  |  |  | GA (5,013); TX (3,668); LA (1,816) |
| Purchase Type | purchase_type | character | 0.0% | 5 |  |  |  |  | S (19,358); C (15,489); T ( 1,420) |
| Contract Expiration Date | contract_expiration_date | character | 57.2% | 128 |  |  |  |  | . (20,784); 1224 ( 8,361); 1225 ( 1,468) |
| ENERGY_SOURCE | energy_source | character | 0.0% | 10 |  |  |  |  | NG (27,217); BIT ( 3,215); SUB ( 2,949) |
| FUEL_GROUP | fuel_group | character | 0.0% | 4 |  |  |  |  | Natural Gas (27,217); Coal ( 6,835); Petroleum ( 2,267) |
| Coalmine Type | coalmine_type | character | 81.2% | 5 |  |  |  |  | NA (29,531); S ( 4,247); U ( 2,108) |
| Coalmine State | coalmine_state | character | 81.1% | 21 |  |  |  |  | NA (29,494); WY ( 2,831); WV (   926) |
| Coalmine County | coalmine_county | character | 81.1% | 74 |  |  |  |  | NA (29,501); 5 ( 2,566); 59 (   420) |
| Coalmine Msha Id | coalmine_msha_id | character | 81.4% | 188 |  |  |  |  | NA (29,578); 4801353 (   779); 4800977 (   773) |
| Coalmine Name | coalmine_name | character | 81.2% | 200 |  |  |  |  | NA (29,537); BLACK THUNDER (   773); NORTH ANTELOPE ROCHELLE MINE (   737) |
| SUPPLIER | supplier | character | 0.0% | 699 |  |  |  |  | VARIOUS (NATURAL GAS SPOT PURCHASES ONLY) (1,625); PEABODY COAL SALES (  924); TENASKA MARKETING VENTURES (  701) |
| QUANTITY | quantity | numeric | 0.0% | 27,918 | 1 | 31,980.5 | 388,540 | 15,263,613 |  |
| Average Heat Content | average_heat_content | numeric | 0.0% | 3,279 | 0.83 | 1.04 | 4.93 | 29.13 |  |
| Average Sulfur Content | average_sulfur_content | numeric | 0.0% | 477 | 0 | 0 | 0.26 | 8.44 |  |
| Average Ash Content | average_ash_content | numeric | 0.0% | 550 | 0 | 0 | 2.24 | 80.4 |  |
| Average Mercury Content | average_mercury_content | numeric | 0.0% | 121 | 0 | 0 | 0 | 0.57 |  |
| FUEL_COST | fuel_cost | character | 25.9% | 7,142 | -272.3 | 270 | 648.23 | 2,209,427 |  |
| Regulated | regulated | character | 0.0% | 2 |  |  |  |  | REG (27,031); UNR ( 9,325) |
| Operator Name | operator_name | character | 0.0% | 527 |  |  |  |  | Oglethorpe Power Corporation (4,520); Southwestern Electric Power Co (1,020); Duke Energy Progress - (NC) (1,000) |
| Operator Id | operator_id | numeric | 0.0% | 528 | 7 | 13,994 | 18,975.77 | 66,992 |  |
| Reporting Frequency | reporting_frequency | character | 0.0% | 2 |  |  |  |  | M (22,650); A (13,706) |
| Primary Transportation Mode | primary_transportation_mode | character | 0.2% | 9 |  |  |  |  | PL (27,405); RR ( 4,230); TR ( 3,002) |
| Secondary Transportation Mode | secondary_transportation_mode | character | 98.5% | 7 |  |  |  |  | NA (35,819); TR (   363); TC (    75) |
| Natural Gas Supply Contract Type | natural_gas_supply_contract_type | character | 25.1% | 3 |  |  |  |  | F (20,359); NA ( 9,127); I ( 6,870) |
| Natural Gas Delivery Contract Type | natural_gas_delivery_contract_type | character | 25.1% | 3 |  |  |  |  | F (20,677); NA ( 9,137); I ( 6,542) |
| Moisture Content | moisture_content | character | 81.2% | 1,735 | 0 | 13.99 | 17.73 | 43.41 |  |
| Chlorine Content | chlorine_content | character | 81.2% | 212 | 0 | 0 | 28.87 | 2,889 |  |
| Balancing Authority Code | balancing_authority_code | character | 3.2% | 52 |  |  |  |  | MISO (6,762); SOCO (5,529); PJM (5,222) |

## Problems found

| # | Problem | Rows in whole file | Rows in planned scope | Note |
| --- | --- | --- | --- | --- |
| 1 | Rows that are exact copies of another row (all 32 columns identical) | 106 (0.3%) | 84 (1.6%) | Could be true repeat deliveries reported on separate lines, or double-entered rows. The file has no receipt ID to tell them apart. |
| 2 | Rows not unique on plant + month + supplier + purchase type + fuel + mine ID + contract expiration + mine name | 5,043 (13.9%) | 1,026 (20.0%) | The file has no single identifier for a row. Excludes the exact copies above. |
| 3 | Year not 2024 or month outside 1-12 (dates outside the stated period) | 0 (0.0%) | 0 (0.0%) | Checks the period the record says the file covers. |
| 4 | Fuel cost withheld ("." instead of a number) | 9,423 (25.9%) | 0 (0.0%) | EIA protects some cost data. Also why fuel_cost is stored as text. |
| 5 | Fuel cost = 0 | 3 (0.0%) | 1 (0.0%) | A delivered fuel with no cost is implausible. |
| 6 | Coal fuel cost above 1,000 cents ($10.00) per MMBtu | 3 (0.0%) | 3 (0.1%) | Far above the coal median; may be a small or unusual delivery, or an entry error. |
| 7 | Coal moisture content = 0 | 12 (0.0%) | 12 (0.2%) | Coal always holds some moisture; 0 may mean not measured. |
| 8 | Coal mercury content = 0 | 5,516 (15.2%) | 4,134 (80.6%) | So common it may mean not tested rather than none. Dictionary gives no code for missing. |
| 9 | Coal chlorine content = 0 | 6,312 (17.4%) | 4,803 (93.7%) | Same concern as mercury. |
| 10 | Numbers stored as text: "." placeholders in moisture or chlorine | 29,521 (81.2%) | 0 (0.0%) | These columns hold "." for non-coal fuels, so R reads the whole column as text. |
| 11 | Contract expiration not in MMYY form (e.g. 3 digits like "125" with the leading zero dropped) | 2,897 (8.0%) | 574 (11.2%) | Dictionary says format MMYY. "125" likely means 01/25, but that is an inference to confirm. |
| 12 | Contract or new-contract purchase with no contract expiration date | 4 (0.0%) | 4 (0.1%) | Dictionary gives an expiration date for contracts. |
| 13 | Purchase type not in the dictionary (C, NC, S) | 1,422 (3.9%) | 0 (0.0%) | The dictionary lists C, NC and S only. |
| 14 | Missing primary transportation mode | 58 (0.2%) | 11 (0.2%) | Transport mode is one of the planned drivers. |
| 15 | Coal row with missing mine type or mine state | 26 (0.1%) | 24 (0.5%) | Mine fields apply to coal only. |
| 16 | Supplier name spelled more than one way (same letters, different spacing/punctuation) | 2,313 (6.4%) | 649 (12.7%) | Would split one supplier into two groups. |
| 17 | Coal heat content outside the usual range for its rank (to verify: bituminous 21-30, subbituminous 17-24, lignite 9-17 MMBtu/ton) | 770 (2.1%) | 582 (11.3%) | Ranges are general reference values, not from this file's dictionary; check against an EIA source before acting. |

## Columns the data dictionary does not explain

| Column | Note |
| --- | --- |
| Balancing Authority Code | Not in the Page 7 section for this sheet. |
| Natural Gas Delivery Contract Type | Dictionary has one entry, "Natural Gas Transportation Service" (F, I); unclear which of the two natural gas columns it describes. |
| Natural Gas Supply Contract Type | Same as above. |
| Purchase Type | Documented under a different name: "Contract_Type" (C, NC, S). |

## Three example rows per problem

Examples come from the planned scope where it has any; otherwise from the whole file.

### 1. Rows that are exact copies of another row (all 32 columns identical)

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 926 | 3935 | John E Amos | 1 | ALLIANCE  COAL | C | BIT | REG |
| 928 | 3935 | John E Amos | 1 | ALLIANCE  COAL | C | BIT | REG |
| 948 | 3948 | Mitchell (WV) | 1 | ALLIANCE  COAL | C | BIT | REG |

### 2. Rows not unique on plant + month + supplier + purchase type + fuel + mine ID + contract expiration + mine name

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | coalmine_name | quantity | fuel_cost |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 76 | 470 | Comanche (CO) | 1 | ARCH | C | SUB | REG | BLACK THUNDER | 42253 | 167.2 |
| 77 | 470 | Comanche (CO) | 1 | ARCH | C | SUB | REG | BLACK THUNDER | 14152 | 166.4 |
| 78 | 470 | Comanche (CO) | 1 | BLUEGRASS COMMODITIES LP | C | SUB | REG | BELLE AYR MINE | 13611 | 159.5 |

### 3. Year not 2024 or month outside 1-12 (dates outside the stated period)

No rows.

### 4. Fuel cost withheld ("." instead of a number)

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | fuel_cost |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 59 | 260 | Dynegy Moss Landing Power Plant Hybrid | 1 | PG&E | S | NG | UNR | . |
| 60 | 298 | Limestone | 1 | BLUEGRASS COMMODITIES LP | C | SUB | UNR | . |
| 61 | 298 | Limestone | 1 | BLUEGRASS COMMODITIES LP | C | SUB | UNR | . |

### 5. Fuel cost = 0

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | fuel_cost | quantity |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 26099 | 8023 | Columbia (WI) | 9 | COAL SALES | S | SUB | REG | 0 | 15596 |

### 6. Coal fuel cost above 1,000 cents ($10.00) per MMBtu

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | fuel_cost | quantity | average_heat_content |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 4297 | 6139 | Welsh | 2 | BLUEGRASS COMMODITIES LP | C | SUB | REG | 2412.4 | 243 | 17.290 |
| 18307 | 667 | Northside Generating Station | 7 | LCC COAL | C | BIT | REG | 1064.0999999999999 | 35947 | 20.582 |
| 21485 | 667 | Northside Generating Station | 8 | LCC COAL | C | BIT | REG | 1050.5 | 35865 | 22.590 |

### 7. Coal moisture content = 0

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | moisture_content | average_heat_content |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1020 | 6018 | East Bend | 1 | ALLIANCE  COAL | C | BIT | REG | 0 | 24.976 |
| 1021 | 6018 | East Bend | 1 | CASE COAL SALES,LLC | C | BIT | REG | 0 | 23.374 |
| 1023 | 6018 | East Bend | 1 | ALLIANCE  COAL | C | BIT | REG | 0 | 22.946 |

### 8. Coal mercury content = 0

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | average_mercury_content |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 6 | 3 | Barry | 1 | INTEROCEAN COAL SALES | C | BIT | REG | 0 |
| 10 | 26 | E C Gaston | 1 | ALABAMA COAL COOPERATIVE | C | BIT | REG | 0 |
| 11 | 26 | E C Gaston | 1 | BLACKHAWK COAL SALES | S | BIT | REG | 0 |

### 9. Coal chlorine content = 0

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | chlorine_content |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 6 | 3 | Barry | 1 | INTEROCEAN COAL SALES | C | BIT | REG | 0 |
| 10 | 26 | E C Gaston | 1 | ALABAMA COAL COOPERATIVE | C | BIT | REG | 0 |
| 11 | 26 | E C Gaston | 1 | BLACKHAWK COAL SALES | S | BIT | REG | 0 |

### 10. Numbers stored as text: "." placeholders in moisture or chlorine

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | moisture_content | chlorine_content | fuel_group |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 7 | 3 | Barry | 1 | VARIOUS (NATURAL GAS SPOT PURCHASES ONLY) | S | NG | REG | . | . | Natural Gas |
| 8 | 3 | Barry | 1 | VARIOUS (NATURAL GAS SPOT PURCHASES ONLY) | S | NG | REG | . | . | Natural Gas |
| 9 | 10 | Greene County | 1 | VARIOUS (NATURAL GAS SPOT PURCHASES ONLY) | S | NG | REG | . | . | Natural Gas |

### 11. Contract expiration not in MMYY form (e.g. 3 digits like "125" with the leading zero dropped)

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | contract_expiration_date |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 6 | 3 | Barry | 1 | INTEROCEAN COAL SALES | C | BIT | REG | 624 |
| 45 | 136 | Seminole (FL) | 1 | ALLIANCE  COAL | C | BIT | REG | 625 |
| 46 | 136 | Seminole (FL) | 1 | ALLIANCE  COAL | C | BIT | REG | 625 |

### 12. Contract or new-contract purchase with no contract expiration date

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | contract_expiration_date |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1030 | 6030 | Coal Creek | 1 | FALKIRK | C | LIG | REG | . |
| 10060 | 6030 | Coal Creek | 4 | FALKIRK | C | LIG | REG | . |
| 16090 | 6030 | Coal Creek | 6 | FALKIRK | C | LIG | REG | . |

### 13. Purchase type not in the dictionary (C, NC, S)

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 67 | 358 | Mountainview Generating Station | 1 | SOUTHERN CALIFORNIA GAS | T | NG | REG |
| 105 | 562 | Middletown | 1 | SHELL TRADING | T | RFO | UNR |
| 111 | 593 | Edge Moor | 1 | CALPINE ENERGY | T | NG | UNR |

### 14. Missing primary transportation mode

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | primary_transportation_mode |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 3000 | 56786 | Spiritwood Station | 1 | RAINBOW ENERGY MARKETING CORP | C | RC | REG | NA |
| 6045 | 56786 | Spiritwood Station | 2 | RAINBOW ENERGY MARKETING CORP | C | RC | REG | NA |
| 8903 | 56786 | Spiritwood Station | 3 | RAINBOW ENERGY MARKETING CORP | C | RC | REG | NA |

### 15. Coal row with missing mine type or mine state

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | coalmine_type | coalmine_state |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 525 | 2442 | Four Corners | 1 | BHP BILLITON MARKETING | C | BIT | REG | NA | NA |
| 1086 | 6071 | Trimble County | 1 | ALLIANCE  COAL | C | BIT | REG | NA | NA |
| 1166 | 6165 | Hunter | 1 | BLUE MOUNTAIN ENERGY | S | BIT | REG | NA | CO |

### 16. Supplier name spelled more than one way (same letters, different spacing/punctuation)

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 40 | 130 | Cross | 1 | ALLIANCE  COAL | C | BIT | REG |
| 44 | 130 | Cross | 1 | ALLIANCE  COAL | S | BIT | REG |
| 45 | 136 | Seminole (FL) | 1 | ALLIANCE  COAL | C | BIT | REG |

### 17. Coal heat content outside the usual range for its rank (to verify: bituminous 21-30, subbituminous 17-24, lignite 9-17 MMBtu/ton)

| sheet row | plant_id | plant_name | month | supplier | purchase_type | energy_source | regulated | average_heat_content | moisture_content |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 6 | 3 | Barry | 1 | INTEROCEAN COAL SALES | C | BIT | REG | 20.310 | 16 |
| 21 | 59 | Platte | 1 | PEABODY COAL SALES | C | SUB | REG | 16.855 | 24.88 |
| 22 | 60 | Whelan Energy Center | 1 | PEABODY COAL SALES | C | SUB | REG | 16.368 | 30.79 |

"sheet row" is the row number in the Excel sheet (data start on row 6), so you can find each example yourself.
