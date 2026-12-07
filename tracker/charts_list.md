# Running charts list

Every figure in the project, from idea to report, slides and HTML. Updated by the assistant whenever a figure changes (see CLAUDE.md).

## Requirement counter (Part 7)

| Requirement | Needed | Have |
| --- | --- | --- |
| Report-quality figures made by scripts | 6 | 6 (prototypes, 2026-12-02; titles are placeholders) |
| Different chart forms | 4 | 6 (histogram, scatter, box plot, bar, line, heat map) |
| Figures showing 3+ variables (color, shape, size or panels) | 2 | 3 (fig02, fig05, fig09) |
| Correlation heat map (counts as one of the six) | 1 | 1 (fig12; Prompt 6.4 version q12_correlation_heatmap.png) |
| Figures rebuilt in the HTML page | all report figures | 0 |
| Interactive HTML figures (each with a reason) | 3 | 0 |
| Explorer (2 controls → chart + summary) | 1 | 0 |
| Model figures (Part 8): predicted vs. actual; errors vs. predicted; predicted probability by actual yes/no | 3 | 0 |

## Figures

Status: idea → planned → prototyped → reviewed → final. The "idea" rows are assistant suggestions, not decisions; keep, change or delete them.

| # | Sub-question | Title (states the finding) | Chart form | x / y / color / size / panel | 3+ vars? | Script | File | Report? | Slides? | HTML (static/interactive + reason) | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | Q12 Correlation | PLACEHOLDER: "Moisture (-0.56) and heat content (0.52) have the strongest correlations with delivered cost" | Heat map | 12 × 12 numeric vars, lower triangle, value in cell, diverging scale at 0 | n/a | scripts/08_figures.R | output/figures/fig12_correlation_heatmap.png/.pdf | | | | prototyped 2026-12-02; reviewed (documentation/figure_review.md) |
| B | Q1 Price distribution | PLACEHOLDER: "Half of 2024 coal deliveries cost between $1.84 and $3.33 per MMBtu" | Histogram | cost $/MMBtu ($0.25 bins) / count | no | scripts/08_figures.R | output/figures/fig01_cost_distribution.png/.pdf | | | | prototyped 2026-12-02; reviewed |
| C | Q5 Contract vs. spot within coal type | PLACEHOLDER: "Spot coal cost more than contract coal for bituminous, less for subbituminous" | Box plot | coal type / cost / color = purchase group | yes | scripts/08_figures.R | output/figures/fig05_contract_vs_spot_by_coal_type.png/.pdf | | | | prototyped 2026-12-02; reviewed |
| D | Q2 Coal quality vs. price | PLACEHOLDER: "Across all deliveries, more heat per ton goes with a higher cost per MMBtu (correlation 0.52)" | Scatter | heat content / cost / color = coal type | yes | scripts/08_figures.R | output/figures/fig02_cost_vs_heat_by_coal_type.png/.pdf | | | | prototyped 2026-12-02; reviewed |
| E | Q6 Transport mode | PLACEHOLDER: "Median cost: conveyor $1.67, rail $2.27, river $2.54, truck $3.52 per MMBtu" | Bar (median + count) | transport mode (ordered by median) / median cost | no | scripts/08_figures.R | output/figures/fig06_median_cost_by_transport_mode.png/.pdf | | | | prototyped 2026-12-02; reviewed |
| F | Q9 Price over the year | PLACEHOLDER: "Monthly median cost moved between $3.03 and $3.44 (bituminous) and $1.88 and $2.06 (subbituminous)" | Line | month / median cost / color = coal type | yes | scripts/08_figures.R | output/figures/fig09_monthly_median_cost_by_coal_type.png/.pdf | | | | prototyped 2026-12-02; reviewed |
| G | Where coal comes from | (finding TBD) | Dot plot | mine state / median cost | no | | | | | | idea |
