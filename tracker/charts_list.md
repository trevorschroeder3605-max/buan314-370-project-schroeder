# Running charts list

Every figure in the project, from idea to report, slides and HTML. Updated by the assistant whenever a figure changes (see CLAUDE.md).

## Requirement counter (Part 7)

| Requirement | Needed | Have |
| --- | --- | --- |
| Report-quality figures made by scripts | 6 | 0 |
| Different chart forms | 4 | 0 |
| Figures showing 3+ variables (color, shape, size or panels) | 2 | 0 |
| Correlation heat map (counts as one of the six) | 1 | 0 |
| Figures rebuilt in the HTML page | all report figures | 0 |
| Interactive HTML figures (each with a reason) | 3 | 0 |
| Explorer (2 controls → chart + summary) | 1 | 0 |
| Model figures (Part 8): predicted vs. actual; errors vs. predicted; predicted probability by actual yes/no | 3 | 0 |

## Figures

Status: idea → planned → prototyped → reviewed → final. The "idea" rows are assistant suggestions, not decisions; keep, change or delete them.

| # | Sub-question | Title (states the finding) | Chart form | x / y / color / size / panel | 3+ vars? | Script | File | Report? | Slides? | HTML (static/interactive + reason) | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | Correlation | (finding TBD) | Heat map | numeric vars × numeric vars, value in cell | n/a | | | | | | idea (required) |
| B | Price distribution | (finding TBD) | Histogram | cost $/MMBtu | no | | | | | | idea |
| C | Contract vs. spot | (finding TBD) | Box plot | purchase type / cost, panel by coal rank | yes | | | | | | idea |
| D | Coal quality vs. price | (finding TBD) | Scatter | heat content / cost / color = coal rank | yes | | | | | | idea |
| E | Transport mode | (finding TBD) | Bar (median + count) | transport mode / median cost | no | | | | | | idea |
| F | Price over the year | (finding TBD) | Line | month / median cost / color = coal rank | yes | | | | | | idea |
| G | Where coal comes from | (finding TBD) | Dot plot | mine state / median cost | no | | | | | | idea |
