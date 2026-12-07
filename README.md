# What Drives the Price Utilities Pay for Coal? Quality, Shipping and Purchase Type, 2024

**Trevor Schroeder** · BUAN 314-370 · University of San Diego

| Deliverable | Link |
| --- | --- |
| Static report (PDF) | *added at Part 10* |
| Interactive report | *added at Part 11 (GitHub Pages)* |
| Recorded presentation | *added at Part 12* |
| Repository | https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Problem statements

*Drafts. Final wording will be Trevor's own; see [documentation/proposal.md](documentation/proposal.md).*

- **Descriptive:** how the delivered price of coal ($ per MMBtu) differed by what was bought (coal quality), how it was shipped (transport mode) and how it was bought (contract vs. spot, supplier) across coal deliveries to U.S. regulated utility plants in 2024.
- **Predictive:** at the time a delivery is arranged, estimate its price ($ per MMBtu) and whether it will cost more than that month's median (yes/no).
- **Prescriptive:** how to split next year's coal between contract and spot, and across suppliers, to minimize cost within supply-security and capacity limits.

## Data

- **Source:** U.S. Energy Information Administration (EIA), Form EIA-923 Power Plant Operations Report, Schedule 2 (Fuel Receipts and Costs), 2024 final data (released September 18, 2025; re-released January 12, 2026). https://www.eia.gov/electricity/data/eia923/
- **License:** public domain. EIA: "U.S. government publications are in the public domain and are not subject to copyright protection" (https://www.eia.gov/about/copyrights_reuse.php).
- **How to obtain it:** the three raw Excel files are already in `data/raw/f923_2024/`, unchanged. If they are missing, `scripts/01_get_data.R` downloads them from https://www.eia.gov/electricity/data/eia923/archive/xls/f923_2024.zip and checks them against the recorded checksums.
- **One row (processed data):** one coal delivery to a regulated U.S. utility plant in one month, from one supplier, under one purchase type. 5,128 rows.
- **Full record:** [documentation/data_provenance.md](documentation/data_provenance.md).

## Software needed

- R (developed with R 4.6.1) and RStudio.
- R packages: readxl and ggplot2 (jsonlite optional). The exact versions are in [documentation/software_versions.txt](documentation/software_versions.txt) and [documentation/package_versions.csv](documentation/package_versions.csv).

## How to run (5 steps)

1. Download this repository: on GitHub click **Code → Download ZIP** and unzip it (or clone it).
2. Open `buan314-370-project-schroeder.Rproj` in RStudio. This sets the working folder, and every script uses paths relative to it.
3. Install the packages once. In the RStudio Console, run `source("scripts/install_packages.R")`.
4. Run everything: `source("scripts/00_run_all.R")`. It runs scripts 01 to 10 in order and prints the time each one took and every file it wrote.
5. The results are in `data/processed/`, `output/tables/`, `output/figures/` and `documentation/`.

**Expected run time:** under 1 minute (about 20 seconds on a laptop; most of it is reading the raw Excel file).

To check that a fresh download reproduces every output, run `source("scripts/fresh_copy_test.R")`. The latest result is in [documentation/fresh_copy_test.md](documentation/fresh_copy_test.md).

## Folder map

| Folder | What's in it |
| --- | --- |
| data/raw/ | The EIA files exactly as downloaded; never edited |
| data/processed/ | The analysis-ready file written by the scripts |
| scripts/ | Numbered R scripts (01-10), the master script (00), package installer and fresh-copy test |
| output/tables/ | Summary tables (q01-q12 exploration, m01-m04 models) |
| output/figures/ | Report figures (fig01-fig12, figm1-figm3) as PNG and PDF |
| output/style/ | Project colors for the HTML report (`colors.json`) |
| documentation/ | Proposal, provenance, audit, cleaning plan, codebook, wrangling log, validation, exploration plan, model plan and results, figure review, interactive plan, software versions, prompt log, postmortem |
| report/static/ | LaTeX source for Overleaf and the compiled PDF |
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
<!-- SCRIPTS:END -->

## AI-use statement

*Written by Trevor at the end of the project.*
