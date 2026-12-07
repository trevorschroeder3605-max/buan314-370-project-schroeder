# What Drives the Price Utilities Pay for Coal? Quality, Shipping and Purchase Type, 2024

**Trevor Schroeder** · BUAN 314-370 · University of San Diego

| Deliverable | Link |
| --- | --- |
| Static report (PDF) | *coming in Part 10* |
| Interactive report | *coming in Part 11 (GitHub Pages)* |
| Recorded presentation | *coming in Part 12* |
| Repository | https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Problem statements

*Drafts. Final wording will be Trevor's own; see [documentation/proposal.md](documentation/proposal.md).*

- **Descriptive:** how the delivered price of coal ($ per MMBtu) differed by what was bought (coal quality), how it was shipped (transport mode) and how it was bought (contract vs. spot, supplier) across coal deliveries to U.S. regulated utility plants in 2024.
- **Predictive:** at the time a delivery is arranged, estimate its price ($ per MMBtu) and whether it will cost more than that month's median (yes/no).
- **Prescriptive:** how to split next year's coal between contract and spot, and across suppliers, to minimize cost within supply-security and capacity limits.

## Data

Form EIA-923, Schedule 2 (Fuel Receipts and Costs), 2024 final data, published by the U.S. Energy Information Administration: https://www.eia.gov/electricity/data/eia923/ . Full record in [documentation/data_provenance.md](documentation/data_provenance.md).

## Folder map

| Folder | What's in it |
| --- | --- |
| data/raw/ | Files exactly as downloaded; never edited |
| data/processed/ | Analysis-ready files written by the scripts |
| documentation/ | Proposal, provenance, audit, codebook, wrangling log, prompt log, plans, postmortem |
| scripts/ | Numbered R scripts, run in order by `00_run_all.R` |
| output/tables, output/figures | Summary tables and report figures |
| report/static/ | LaTeX source for Overleaf and the compiled PDF |
| presentation/ | Slides (PDF) and the link to the recording |
| docs/ | The interactive report (`index.html`), served by GitHub Pages |
| tracker/ | Working trackers: progress checklist, charts list, findings, decisions, open questions |

## How to run

*Filled in at Part 9.* Open `buan314-370-project-schroeder.Rproj` in RStudio, then run `scripts/00_run_all.R`.

## Scripts

| Order | Script | What it does | Reads | Writes | Packages |
| --- | --- | --- | --- | --- | --- |
| 0 | 00_run_all.R | Runs every numbered script in order | scripts/ | everything | none |
| 1 | 01_get_data.R | Downloads the EIA-923 2024 files only if missing, checks checksums, records rows/columns | data/raw/f923_2024/ (or EIA site) | documentation/data_provenance.md (AUTO block) | readxl |
| 2 | 02_audit_raw.R | Profiles the raw sheet and lists problems (report only) | data/raw/... Page 5 | documentation/data_audit.md | readxl |
| 3 | 03_clean.R | Applies the approved cleaning plan, checks every predicted count, logs each step | data/raw/... Page 5 | data/processed/coal_receipts_2024.csv, documentation/wrangling_log.md | readxl |
| 4 | 04_codebook.R | Writes the codebook for all 33 processed columns | data/processed/coal_receipts_2024.csv | documentation/codebook.md | base R |
| 5 | 05_validate.R | Runs 31 checks on the processed file | data/processed/coal_receipts_2024.csv | documentation/validation.md | base R |
| 6 | 06_explore.R | Summary tables for the 12 sub-questions; correlation matrix, heat map and check against Part 2 | data/processed/..., data/raw/... (check only) | output/tables/q01-q12, output/figures/q12_correlation_heatmap.png | base R, readxl |
| 7 | 07_style.R | Project figure style and fixed colors; sample palette figure | none | output/style/colors.json, output/figures/fig00_palette_check | ggplot2, jsonlite (optional) |
| 8 | 08_figures.R | The six report figures (PNG + PDF, 6.5 in wide) with the summary table behind each | data/processed/coal_receipts_2024.csv | output/figures/fig01, fig02, fig05, fig06, fig09, fig12 | ggplot2 |
| 9 | 09_model_candidates.R | Evidence for candidate predictors (fits nothing) | data/processed/coal_receipts_2024.csv | output/tables/m01_*.csv | base R |
| 10 | 10_models.R | Fits the cost regression and the linear probability model; three scenario predictions | data/processed/coal_receipts_2024.csv | output/tables/m02-m04, output/figures/figm1-figm3, documentation/model_results.md | ggplot2 |

## AI-use statement

*Written at the end of the project.*
