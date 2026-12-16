# Interactive report plan (Prompt 7.5)

Drafted by the assistant on 2026-12-07 for Trevor to edit. **Built 2026-12-16** as docs/index.html, following this plan (all 9 report figures redrawn, fig02/fig09/fig12 interactive, explorer with coal type + purchase group). Audit: documentation/interactive_audit.md.

- **Decision-maker:** the fuel procurement manager at a regulated U.S. electric utility.
- **Interactive figures (Trevor, 2026-12-07):** fig02 hover + zoom, fig09 hover, fig12 hover. fig05 was tried (groups on/off) and dropped as adding little. Trial notes: `documentation/interaction_trials.md`.
- **Page rules (CLAUDE.md, course Part 11):** one hand-written HTML file; every figure redrawn in the page's own CSS and JavaScript, never pasted in as an image; no libraries loaded from the web. Colors and category order come from `output/style/colors.json`, so every figure matches the static report.
- **Data size:** each view uses at most about 5,000 data points. Where a view would use more, it uses a summary, and the table says what is lost.

## Report figures

| Figure # | Sub-question | Static or interactive | What the reader can do | What changes on screen | Data it needs | Reason for the interaction |
| --- | --- | --- | --- | --- | --- | --- |
| fig01 | Q1 price distribution | Static | Read the histogram | Nothing | Summary table: count of deliveries per $0.25 band × coal type (about 41 bands × 4 coal types, under 170 rows), plus the overall median ($2.35) | None needed |
| fig02 | Q2 cost vs. heat content, one panel per coal type | **Interactive** (all 5,127 dots, Trevor 2026-12-07) | Hover a dot; drag to zoom into a region; double-click to reset | Tooltip with plant, state, supplier, coal type, purchase group, month, tons, heat and cost; axes rescale to the dragged box | Rows: all 5,127 deliveries with a cost, 9 fields each (plant name, state, supplier, coal type, purchase group, month, tons, heat, cost). This is just over the ~5,000 guide; Trevor chose to keep all of them (a 5,000 sample would lose 127 dots). | The four clouds are dense and every dot is unnamed. Hover names the plant and supplier behind any dot, and zoom separates dots stacked on each other. |
| fig05 | Q5 contract vs. spot inside each coal type | Static (trial dropped) | Read the boxes and counts | Nothing | Summary table: for 4 groups (2 coal types × 2 purchase groups), count, min, Q1, median, Q3, max and whisker ends, plus the outlying values (a few hundred points at most). Lost: nothing a box plot normally shows. | None: the static box plot shows the comparison about as well (Prompt 7.4 trial) |
| fig06 | Q6 median cost by transport mode inside each coal type | Static | Read the bars and their counts | Nothing | Summary table: 5 rows (coal type, mode, deliveries, median) plus the left-out groups for the caption | None needed |
| fig09 | Q9 monthly median by coal type | **Interactive** | Hover a month | Tooltip with each line's median and the number of deliveries behind it | Summary table: 24 rows (coal type × month: deliveries, median) | The static figure shows only medians; hover adds the count behind each point, which the static version gives only as a range in the caption. |
| fig12 | Q12 correlation matrix | **Interactive** | Hover a cell | Tooltip with both variable names, the correlation and the rows it used | Summary table: 66 cells (lower triangle of 12 variables): variable 1, variable 2, correlation, rows used | The static map prints the correlation but not the rows behind each cell (4,607 to 5,128). Hover also saves tracing two rotated axis labels by eye. |

**Count:** 6 report figures, all in the plan, none missing. 3 are interactive (fig02, fig09, fig12). Flagged and dropped: fig05's on/off interaction (adds little over the static figure).

## Explorer

| Control 1 (starting value) | Control 2 (starting value) | Chart that responds | Summary that updates |
| --- | --- | --- | --- |
| Coal type: All, Bituminous, Subbituminous, Lignite, Other coal (starts at **All**) | Purchase group: All, Contract, Spot (starts at **All**) | Histogram of delivered cost ($/MMBtu, $0.25 bands) for the chosen deliveries, in the same colors as fig01 | A small table: deliveries (count), median, middle half (Q1 to Q3) and mean cost for the chosen deliveries; below it, median and count by transport mode. Any group under 30 deliveries is flagged. |

**Data the explorer needs** (all pre-computed in R, so no row-level data goes into the page):
- Band counts: 5 coal-type choices × 3 purchase choices × about 41 bands, under 700 numbers.
- Summary numbers for each of the 15 combinations: count, median, Q1, Q3, mean.
- Median and count by transport mode for each of the 15 combinations: about 100 rows.
- Lost compared with row-level data: the reader cannot choose a combination that wasn't pre-computed, such as a single supplier.
- Combinations with no deliveries, such as Lignite + Spot, show "no deliveries" instead of a chart.

**Reason for the explorer:** the procurement manager's question is "what does coal like mine, bought my way, usually cost?" The two controls answer that for any coal type and purchase type without a separate static figure for each of the 15 combinations.

## Decided (Trevor, 2026-12-07)
1. Third interactive figure: fig09 hover (fig05 stays static).
2. fig02 keeps all 5,127 dots.
3. Explorer controls: coal type + purchase group.
