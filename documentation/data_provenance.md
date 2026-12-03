# Data provenance record

All fields are filled in. Nothing is marked UNVERIFIED (resolved 2026-12-02).

| Field | Record |
| --- | --- |
| Source and publisher | Form EIA-923 Power Plant Operations Report, "EIA-923 detailed data with previous form data (EIA-906/920)". Schedule 2 (Fuel Receipts and Costs) is the part used. Collected and published by the U.S. Energy Information Administration (EIA), U.S. Department of Energy. |
| Address and date | Landing page: https://www.eia.gov/electricity/data/eia923/ . File: https://www.eia.gov/electricity/data/eia923/archive/xls/f923_2024.zip (the ZIP link in the "2024: EIA-923" row of the landing page's file table; checked 2026-12-02). Downloaded by Trevor on 2026-11-23, about 5:10 p.m. Pacific: the unzipped folder f923_2024 was created then (file system timestamp), and at 5:13 p.m. Trevor told the assistant he had the spreadsheets. |
| Version | 2024 final data. EIA's release notes (https://www.eia.gov/electricity/data/eia923/correction.php) give the annual release of final 2024 data as September 18, 2025, and say the 2024 files were re-released on January 12, 2026 to add plant-level coal and petroleum coke stocks data. The workbook this project uses is dated 2026-01-12, matching the re-release; the other two workbooks are dated 2025-09-18. Title row of sheet Page 5: "Fuel Receipts and Cost Time Series File, 2024 Final Data". |
| License and citation | Public domain. EIA Copyrights and Reuse page (https://www.eia.gov/about/copyrights_reuse.php, read 2026-11-30): "U.S. government publications are in the public domain and are not subject to copyright protection." EIA asks for an acknowledgment that includes the publication date, in the form "Source: U.S. Energy Information Administration (Oct 2008)." Citation for this project: U.S. Energy Information Administration, Form EIA-923 Power Plant Operations Report, 2024 final data (released September 18, 2025; re-released January 12, 2026), https://www.eia.gov/electricity/data/eia923/ . |
| How obtained | Manual download through the browser: the 2024 ZIP from the landing page's file table (the only file EIA offers for 2024), unzipped on Trevor's Mac into the folder f923_2024, then moved unchanged into data/raw/. The ZIP itself was not kept (no copy remains in Downloads, checked 2026-12-02), and the exact clicks were not written down at the time. The file names, sizes and dates match EIA's 2024 release. A stranger can repeat the download with scripts/01_get_data.R, which takes the same ZIP and checks every checksum. |
| File facts | See the table below and the AUTO block. |
| What it covers | One row = one fuel receipt record at one power plant in one month (EIA instructs plants to report contract and spot purchases separately). Plant + month + supplier + purchase type + fuel is not unique: 2,466 combinations repeat (Part 2 screen). Period: January–December 2024. Place: U.S. plants reporting to EIA-923. Collected by EIA on Form EIA-923, Schedule 2. |
| Known limits | EIA treats some cost data as protected (non-utility delivered and commodity cost), shown as "." in the file; annual respondents may aggregate purchases for the year; EIA revises files after release (the 2024 files were re-released once already); one coal row has cost = 0 and 11 coal rows have no transport mode (Part 5). |
| Rows vs. publisher | Sheet Page 5 has 36,356 rows × 32 columns. EIA publishes no row count for the file: the landing page (checked 2026-12-02) gives plant counts only ("approximately 3,034 monthly plants + 9,528 plants from the annual survey" for annual final data). The row and column counts therefore come from the file itself, confirmed by scripts/01_get_data.R. |

## File facts (recorded 2026-11-23)

| File | Size (bytes) | SHA-256 checksum |
| --- | --- | --- |
| data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx | 20,132,894 | c7c4d3d3dc79ba136920a38563ff28bad156fe35aa9d18d4a740fdf650f8e395 |
| data/raw/f923_2024/EIA923_Schedule_8_Annual_Envir_Infor_2024_Final.xlsx | 2,665,689 | 6bfc6dc266eab847da37d8c1220e25ac08666e713ae876f9981398cb19a68cc3 |
| data/raw/f923_2024/EIA923_Schedules_6_7_NU_SourceNDisposition_2024_Final.xlsx | 1,296,428 | acee49f8ccbc578b46f623c16429f476628505f0d6d94519bd373b608711831b |

**Sheet used:** "Page 5 Fuel Receipts and Costs" (headers on row 5). Data dictionary: sheet "Page 7 File Layout". Only the first workbook is used; the other two came in the same ZIP and are kept untouched.

## Download check (from scripts/01_get_data.R)

<!-- AUTO:START -->
*Written by scripts/01_get_data.R. Do not edit by hand.*

- Last run: 2026-12-02 16:01 PST
- Landing page: https://www.eia.gov/electricity/data/eia923/
- File address: https://www.eia.gov/electricity/data/eia923/archive/xls/f923_2024.zip
- Downloaded on this run: no (files already present with matching checksums)
- Sheet used: Page 5 Fuel Receipts and Costs, 36356 rows x 32 columns

| File | Size (bytes) | MD5 checksum | Matches record |
| --- | --- | --- | --- |
| EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx | 20,132,894 | 6ea34338512d56e09a30345101d27d6a | yes |
| EIA923_Schedule_8_Annual_Envir_Infor_2024_Final.xlsx |  2,665,689 | dc4df4a051e7a99ff7a8f357b16805a9 | yes |
| EIA923_Schedules_6_7_NU_SourceNDisposition_2024_Final.xlsx |  1,296,428 | 48fba0a51d779a3fb490c63b65dfc214 | yes |
<!-- AUTO:END -->
