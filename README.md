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

## AI-use statement

*Written at the end of the project.*
