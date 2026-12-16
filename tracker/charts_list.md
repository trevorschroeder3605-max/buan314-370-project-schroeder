# Running charts list

Every figure in the project, from idea to report, slides and HTML. Updated by the assistant whenever a figure changes (see CLAUDE.md).

## Requirement counter (Part 7)

| Requirement | Needed | Have |
| --- | --- | --- |
| Report-quality figures made by scripts | 6 | 6 (prototypes, 2026-12-02; titles are placeholders) |
| Different chart forms | 4 | 6 (histogram, scatter, box plot, bar, line, heat map) |
| Figures showing 3+ variables (color, shape, size or panels) | 2 | 4 (fig02, fig05, fig06, fig09) |
| Correlation heat map (counts as one of the six) | 1 | 1 (fig12; Prompt 6.4 version q12_correlation_heatmap.png) |
| Figures rebuilt in the HTML page | all report figures | 0 |
| Interactive HTML figures (each with a reason) | 3 | 3 planned (fig02, fig09, fig12; documentation/interactive_plan.md) |
| Explorer (2 controls → chart + summary) | 1 | 1 planned (coal type + purchase group) |
| Model figures (Part 8): predicted vs. actual; errors vs. predicted; predicted probability by actual yes/no | 3 | 0 |

## Figures

Status: idea → planned → prototyped → reviewed → final. The "idea" rows are assistant suggestions, not decisions; keep, change or delete them.

| # | Sub-question | Title (states the finding) | Chart form | x / y / color / size / panel | 3+ vars? | Script | File | Report? | Slides? | HTML (static/interactive + reason) | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | Q12 Correlation | "Moisture and heat content track delivered cost most closely" (assistant, at Trevor's request 2026-12-16) | Heat map | 12 × 12 numeric vars, lower triangle, value in cell, diverging scale at 0 | n/a | scripts/08_figures.R | output/figures/fig12_correlation_heatmap.png/.pdf | | | interactive trial: hover (scratch) | prototyped 2026-12-02; reviewed (documentation/figure_review.md) |
| B | Q1 Price distribution | "Half of 2024 coal deliveries cost between $1.84 and $3.33 per MMBtu" (assistant, at Trevor's request 2026-12-16) | Histogram, stacked by coal type | cost $/MMBtu ($0.25 bins) / count / fill = coal type | no (2 vars) | scripts/08_figures.R | output/figures/fig01_cost_distribution.png/.pdf | | | | revised 2026-12-07 (stacked by coal type) |
| C | Q5 Contract vs. spot within coal type | "Spot cost more than contract for bituminous coal but less for subbituminous" (assistant, at Trevor's request 2026-12-16) | Box plot | coal type / cost / color = purchase group | yes | scripts/08_figures.R | output/figures/fig05_contract_vs_spot_by_coal_type.png/.pdf | | | static in HTML (on/off trial dropped) | prototyped 2026-12-02; reviewed |
| D | Q2 Coal quality vs. price | "More heat goes with higher cost overall (0.52), but only weakly inside each coal type" (assistant, at Trevor's request 2026-12-16) | Scatter, one panel per coal type | heat content / cost / color + panel = coal type | yes | scripts/08_figures.R | output/figures/fig02_cost_vs_heat_by_coal_type.png/.pdf | | | interactive trial: hover + zoom (scratch) | revised 2026-12-07 (panels) |
| E | Q6 Transport mode | "Within bituminous coal, river barge deliveries cost the least" (assistant, at Trevor's request 2026-12-16) | Bar (median + count), panel by coal type | transport mode / median cost / panel + fill = coal type | yes | scripts/08_figures.R | output/figures/fig06_median_cost_by_transport_mode.png/.pdf | | | | revised 2026-12-07 (within coal type) |
| F | Q9 Price over the year | "Coal prices barely moved month to month in 2024" (assistant, at Trevor's request 2026-12-16) | Line | month / median cost / color = coal type | yes | scripts/08_figures.R | output/figures/fig09_monthly_median_cost_by_coal_type.png/.pdf | | | interactive: hover a month (median + count) | prototyped 2026-12-02; reviewed |
| G | Where coal comes from | (finding TBD) | Dot plot | mine state / median cost | no | | | | | | idea |
