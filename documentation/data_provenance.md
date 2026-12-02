# Data provenance record

Fields marked UNVERIFIED need Trevor to confirm from the publisher's page before the Part 4 checkpoint.

| Field | Record |
| --- | --- |
| Source and publisher | Form EIA-923 Power Plant Operations Report, Schedule 2 (Fuel Receipts and Costs). U.S. Energy Information Administration (EIA), U.S. Department of Energy. |
| Address and date | Landing page: https://www.eia.gov/electricity/data/eia923/ . File: f923_2024.zip in the page's archive folder (exact file address UNVERIFIED). Downloaded by Trevor on 2026-11-23 (time UNVERIFIED). |
| Version | "Fuel Receipts and Cost Time Series File, 2024 Final Data" (title row of sheet Page 5). EIA states all data before 2025 are final. |
| License and citation | Public domain. EIA Copyrights and Reuse page (https://www.eia.gov/about/copyrights_reuse.php, read 2026-11-30): "U.S. government publications are in the public domain and are not subject to copyright protection." EIA asks for an acknowledgment that includes the publication date, in the form "Source: U.S. Energy Information Administration (Oct 2008)." Suggested citation for this project: Source: U.S. Energy Information Administration, Form EIA-923 Power Plant Operations Report, 2024 Final Data. Release date UNVERIFIED: Trevor to note the date shown on the EIA-923 page. |
| How obtained | Manual download from the landing page, then unzipped (exact clicks UNVERIFIED: Trevor to record). |
| File facts | See table below. |
| What it covers | One row = one fuel receipt at one power plant in one month, by supplier and purchase type (EIA instructs plants to report contract and spot purchases separately). Period: January–December 2024. Place: U.S. plants reporting to EIA-923. |
| Known limits | EIA treats some cost data as protected (non-utility delivered and commodity cost); annual respondents may aggregate purchases for the year; some coal rows show a cost of 0 (to check in Part 5). |

## File facts

| File | Size (bytes) | SHA-256 checksum |
| --- | --- | --- |
| data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx | 20,132,894 | c7c4d3d3dc79ba136920a38563ff28bad156fe35aa9d18d4a740fdf650f8e395 |
| data/raw/f923_2024/EIA923_Schedule_8_Annual_Envir_Infor_2024_Final.xlsx | 2,665,689 | 6bfc6dc266eab847da37d8c1220e25ac08666e713ae876f9981398cb19a68cc3 |
| data/raw/f923_2024/EIA923_Schedules_6_7_NU_SourceNDisposition_2024_Final.xlsx | 1,296,428 | acee49f8ccbc578b46f623c16429f476628505f0d6d94519bd373b608711831b |

**Sheet used:** "Page 5 Fuel Receipts and Costs": 36,356 data rows × 32 columns as downloaded (headers on row 5). Confirmed in R on 2026-11-30 with readxl (`skip = 4`). Data dictionary: sheet "Page 7 File Layout".

**Only the first workbook is used.** The other two came in the same ZIP and are kept untouched.
