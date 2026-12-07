# Interactive report plan (Prompt 7.5)

Plan only; nothing is built yet. Drafted by the assistant on 2026-12-07 for Trevor to edit.

- **Decision-maker:** the fuel procurement manager at a regulated U.S. electric utility.
- **Interactions Trevor tried and kept (Prompt 7.4, 2026-12-07):** fig02 hover + zoom, fig05 groups on/off, fig12 hover. Trial notes: `documentation/interaction_trials.md`.
- **Page rules (CLAUDE.md, course Part 11):** one hand-written HTML file; every figure redrawn in the page's own CSS and JavaScript, never pasted in as an image; no libraries loaded from the web. Colors and category order come from `output/style/colors.json`, so every figure matches the static report.
- **Data size:** each view uses at most about 5,000 data points. Where a view would use more, it uses a summary, and the table says what is lost.

## Report figures

| Figure # | Sub-question | Static or interactive | What the reader can do | What changes on screen | Data it needs | Reason for the interaction |
| --- | --- | --- | --- | --- | --- | --- |
| fig01 | Q1 price distribution | Static | Read the histogram | Nothing | Summary table: count of deliveries per $0.25 band × coal type (about 41 bands × 4 coal types, under 170 rows), plus the overall median ($2.35) | None needed |
| fig02 | Q2 cost vs. heat content, one panel per coal type | **Interactive** | Hover a dot; drag to zoom into a region; double-click to reset | Tooltip with plant, state, supplier, coal type, purchase group, month, tons, heat and cost; axes rescale to the dragged box | Rows: all 5,127 deliveries with a cost, 9 fields each (plant name, state, supplier, coal type, purchase group, month, tons, heat, cost). This is just over the ~5,000 guide. Alternative: a fixed random sample of 5,000 (seed 314), which loses 127 dots, possibly including some outliers. | The four clouds are dense and every dot is unnamed. Hover names the plant and supplier behind any dot, and zoom separates dots stacked on each other. |
| fig05 | Q5 contract vs. spot inside each coal type | **Interactive** | Click Contract or Spot in the legend to hide or show that group | That group's boxes disappear or reappear; the axis stays fixed | Summary table: for 4 groups (2 coal types × 2 purchase groups), count, min, Q1, median, Q3, max and whisker ends, plus the outlying values (a few hundred points at most). Lost: nothing a box plot normally shows. | Lets the reader see one group's spread alone. **Flag: the static box plot shows this about as well. Consider swapping in fig09 (below) as the third interactive figure.** |
| fig06 | Q6 median cost by transport mode inside each coal type | Static | Read the bars and their counts | Nothing | Summary table: 5 rows (coal type, mode, deliveries, median) plus the left-out groups for the caption | None needed |
| fig09 | Q9 monthly median by coal type | Static (could be interactive) | Read the two lines | Nothing | Summary table: 24 rows (coal type × month: deliveries, median) | If made interactive: hover a month to see each line's median and the count behind it. The static figure shows only medians, with the counts in the caption. |
| fig12 | Q12 correlation matrix | **Interactive** | Hover a cell | Tooltip with both variable names, the correlation and the rows it used | Summary table: 66 cells (lower triangle of 12 variables): variable 1, variable 2, correlation, rows used | The static map prints the correlation but not the rows behind each cell (4,607 to 5,128). Hover also saves tracing two rotated axis labels by eye. |

**Count:** 6 report figures, all in the plan, none missing. 3 are interactive (fig02, fig05, fig12). Flagged: fig05's interaction adds little; fig09 is the suggested swap if Trevor wants a stronger third.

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

## Still to decide (Trevor)
1. Keep fig05 as the third interactive figure, or swap in fig09 (hover a month)?
2. Keep all 5,127 dots in fig02, or use the 5,000-dot sample?
3. Are the explorer's two controls the right ones, or should one be transport mode instead of purchase group?
