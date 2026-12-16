# What Drives the Price Utilities Pay for Coal? Quality, Shipping and Purchase Type, 2024

**Trevor Schroeder** · BUAN 314-370 · University of San Diego

| Deliverable | Link |
| --- | --- |
| Static report (PDF) | [report/static_report.pdf](report/static_report.pdf) |
| Interactive report | https://trevorschroeder3605-max.github.io/buan314-370-project-schroeder/ (source: [docs/index.html](docs/index.html)) |
| Recorded presentation | *added at Part 12* |
| Repository | https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Problem statements

*In Trevor's own words (same as section 1 of both reports).*

- **Descriptive:** From a descriptive standpoint, a procurement manager at the U.S. electric utility plant needs to be able to describe how the final price of coal in dollars per million Btu differentiates by coal type, heat content, moisture, ash, sulfur, how it's shipped, and how it was originally bought across the 5,128 coal delivery data rows to understand better which of these goes with higher prices.
- **Predictive:** Looking at it from a predictive way, procurement managers can benefit from understanding while the coal delivery is being arranged. If the variables of heat content, ash, transport mode and purchase type are known, able to estimate what the delivery price will most likely be (regression), and if it's going to cost more than the current month's median.
- **Prescriptive:** Analyzing the data from a prescriptive standpoint, given the estimates, a purchasing manager can understand what share of next year's coal should be split up between contract and spot purchasing, which shipping modes, and which suppliers, to try and minimize the total cost while also keeping a minimum share under contract for security if market rates increase significantly, and also staying within each of the suppliers' capacity.

## Data

- **Source:** U.S. Energy Information Administration (EIA), Form EIA-923 Power Plant Operations Report, Schedule 2 (Fuel Receipts and Costs), 2024 final data (released September 18, 2025; re-released January 12, 2026). https://www.eia.gov/electricity/data/eia923/
- **License:** public domain. EIA: "U.S. government publications are in the public domain and are not subject to copyright protection" (https://www.eia.gov/about/copyrights_reuse.php).
- **How to obtain it:** the three raw Excel files are already in `data/raw/f923_2024/`, unchanged. If they are missing, `scripts/01_get_data.R` downloads them from https://www.eia.gov/electricity/data/eia923/archive/xls/f923_2024.zip and checks them against the recorded checksums.
- **One row (processed data):** one coal delivery to a regulated U.S. utility plant in one month, from one supplier, under one purchase type. 5,128 rows.
- **Full record:** [documentation/data_provenance.md](documentation/data_provenance.md).

## Software needed

- R (developed with R 4.6.1) and RStudio.
- R packages: readxl, ggplot2 and jsonlite. The exact versions are in [documentation/software_versions.txt](documentation/software_versions.txt) and [documentation/package_versions.csv](documentation/package_versions.csv).

## How to run (5 steps)

1. Download this repository: on GitHub click **Code → Download ZIP** and unzip it (or clone it).
2. Open `buan314-370-project-schroeder.Rproj` in RStudio. This sets the working folder, and every script uses paths relative to it.
3. Install the packages once. In the RStudio Console, run `source("scripts/install_packages.R")`.
4. Run everything: `source("scripts/00_run_all.R")`. It runs scripts 01 to 12 in order and prints the time each one took and every file it wrote.
5. The results are in `data/processed/`, `output/tables/`, `output/figures/`, `documentation/`, `report/static/` (LaTeX inputs and `report/overleaf_upload.zip`) and `docs/index.html` (the interactive report, with its data rebuilt).

**Expected run time:** under 1 minute (about 20 seconds on a laptop; most of it is reading the raw Excel file).

To check that a fresh download reproduces every output, run `source("scripts/fresh_copy_test.R")`. The latest result is in [documentation/fresh_copy_test.md](documentation/fresh_copy_test.md).

## Folder map

| Folder | What's in it |
| --- | --- |
| data/raw/ | The EIA files exactly as downloaded; never edited |
| data/processed/ | The analysis-ready file written by the scripts |
| scripts/ | Numbered R scripts (01-12), the master script (00), package installer and fresh-copy test |
| output/tables/ | Summary tables (q01-q12 exploration, m01-m04 models) |
| output/figures/ | Report figures (fig01-fig12, figm1-figm3) as PNG and PDF |
| output/style/ | Project colors for the HTML report (`colors.json`) |
| documentation/ | Proposal, provenance, audit, cleaning plan, codebook, wrangling log, validation, exploration plan, model plan and results, figure review, interactive plan, software versions, prompt log, postmortem |
| report/ | `static_report.pdf` (compiled in Overleaf); `static/` holds the LaTeX source |
| docs/ | The interactive report (`index.html`), served by GitHub Pages |
| presentation/ | Slides (PDF) and the link to the recording |
| tracker/ | Working trackers: progress checklist, charts list, findings, decisions, open questions |

## Scripts

<!-- SCRIPTS:START -->
*Built by scripts/00_run_all.R from each script's header.*

| Order | Script | What it does | Reads | Writes | Packages |
| --- | --- | --- | --- | --- | --- |
| before | install_packages.R | Installs the R packages this project's scripts load, at the versions recorded in documentation/package_versions.csv. | documentation/package_versions.csv | nothing in the project (installs packages into your R library) | none needed to start; installs readxl, ggplot2, jsonlite |
| 0 | 00_run_all.R | Master script: runs every numbered script in order from a clean session, reports each step as it finishes, and lists every file the run wrote. | scripts/01_... to scripts/10_... (and everything they read) | everything the numbered scripts write, plus documentation/software_versions.txt and documentation/package_versions.csv (Prompt 9.2) the script table in README.md | none itself; the numbered scripts need readxl and ggplot2 (jsonlite optional). Install them first with source("scripts/install_packages.R") |
| 1 | 01_get_data.R | Get the raw data and record its facts. | data/raw/f923_2024/*.xlsx (or the EIA website, only if files are missing) | documentation/data_provenance.md (the AUTO block only) | readxl (plus base R) |
| 2 | 02_audit_raw.R | Audit the raw data BEFORE touching anything. | data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx (sheet "Page 5 Fuel Receipts and Costs"; dictionary in sheet "Page 7 File Layout") | documentation/data_audit.md | readxl (plus base R) |
| 3 | 03_clean.R | Carry out the APPROVED cleaning plan, and nothing else. | data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx (sheet "Page 5 Fuel Receipts and Costs") | data/processed/coal_receipts_2024.csv documentation/wrangling_log.md (the AUTO block: one row per step) | readxl (plus base R) |
| 4 | 04_codebook.R | Write the codebook, one row per variable in the processed data. | data/processed/coal_receipts_2024.csv | documentation/codebook.md | base R only |
| 5 | 05_validate.R | Tests that guard the processed data. | data/processed/coal_receipts_2024.csv, documentation/codebook.md, documentation/wrangling_log.md, data/raw/f923_2024/ (checksum only) | documentation/validation.md | base R only |
| 6 | 06_explore.R | Compute the summary table that answers each sub-question in documentation/eda_plan.md, and save it in output/tables under a name that starts with the sub-question number (q01_..., q02_..., ...). | data/processed/coal_receipts_2024.csv; data/raw/f923_2024/ (Prompt 6.4 check only) | output/tables/q01_... to q12_... (.csv); output/figures/q12_correlation_heatmap.png (Prompt 6.4) | base R; readxl for the Prompt 6.4 check against the raw file |
| 7 | 07_style.R | One figure style and one fixed palette for the whole project. | nothing (defines the style; no data) | output/style/colors.json      (same colors for the HTML report) output/figures/fig00_palette_check.png / .pdf   (every category in its color) | ggplot2, jsonlite (only to write colors.json) |
| 8 | 08_figures.R | The six report figures, each tied to a sub-question in documentation/eda_plan.md and numbered to match it. | data/processed/coal_receipts_2024.csv (processed data only) | output/figures/fig01_... to fig12_... (.png and .pdf) | ggplot2 |
| 9 | 09_model_candidates.R | Candidate predictors for the two models, with the evidence behind each. | data/processed/coal_receipts_2024.csv | output/tables/m01_candidates_numeric.csv, m01_candidates_categorical.csv, m01_candidate_pairs.csv, m01_not_allowed.csv | base R |
| 10 | 10_models.R | The two linear models, fitted on all rows of the processed data. | data/processed/coal_receipts_2024.csv | output/tables/m02_* (model 1), m03_* (model 2), m04_scenarios.csv output/figures/figm1_*, figm2_*, figm3_* (PNG + PDF) documentation/model_results.md (AUTO block: equations and fit, numbers only) | ggplot2 (figures, through scripts/07_style.R) |
| 11 | 11_report_tables.R | Build everything the LaTeX report takes from the project's output files, so that no number in the report is typed by hand. | output/tables/*.csv, output/figures/*.pdf, documentation/codebook.md, documentation/wrangling_log.md | report/static/generated/*.tex, report/static/figures/*.pdf, report/overleaf_upload.zip | base R |
| 12 | 12_page_data.R | Builds, from the processed data, exactly the data each view of the interactive report needs, and writes them into the marked data block inside docs/index.html, so the page is rebuilt whenever the data change. | data/processed/coal_receipts_2024.csv; output/tables/q03_..., q05_..., m02_..., m03_..., m04_...; output/style/colors.json; docs/index.html (the page itself) | docs/index.html (the PAGE-DATA block only); documentation/wrangling_log.md (the PAGEDATA block only) | jsonlite |
<!-- SCRIPTS:END -->

## AI-use statement

*Written by Trevor (same as Appendix C of the PDF report and the end of the interactive report).*

For my AI assistant, I used Claude (Anthropic). I had Anthropic write me the code that I would run in RStudio. It would help me keep and organize all the documentation. It then built the report tables, and I requested it to choose the model predictors that would fit the best. It also drafted example wording, which I rewrote in my own words. I then checked all of its work by writing my own expectations before each of the analyses, and then running the scripts myself.

The full record of every prompt is in [documentation/prompt_log.md](documentation/prompt_log.md).
