# Figure review (Prompt 7.3)

Review of the six prototype figures saved by `scripts/08_figures.R` on 2026-12-02, read as a critical reader against the course's figure standards and its four questions. **Nothing has been changed because of this review.** Trevor picks which problems to fix; the old and new versions are then shown side by side.

All titles are still number-only placeholders. The course asks for Trevor's own finding sentence as each title (Prompt 7.2).

Standards check, all six figures: white background, light gridlines, no 3-D, one style (`scripts/07_style.R`); axes labeled in words with units; caption with source and rows shown; PNG + PDF at 6.5 in wide; the same color for the same category everywhere (`output/style/colors.json`). Text was checked at report size; on a slide the figures are shown larger.

---

## fig01 (Q1) Delivered cost: histogram

**Four questions**
1. Axes: cost (the outcome) on x, count on y. That is the normal setup for a one-variable distribution.
2. Color, size, shape: none. It's one series in the neutral single color, so no coal type is implied.
3. Panels or overlay: one panel.
4. Types: cost is continuous, shown with $0.25 bins, which is a fixed and stated width. Count is computed.

**Problems, most serious first**
1. Trevor's expectation for Q1 was a split into two groups (eastern and western coal). This figure can't show that, because coal type isn't on it. A reader may see the two tallest bars ($1.50–$1.75 and $2.00–$2.25, with a lower bar between them) and not know what they are.
2. Three deliveries above $10 are counted but sit off the right edge. The caption says so, but a reader who skips captions would not know.
3. The $0.25 bin width shapes the peaks. A different width could merge or split them.

**Different form?** Yes, if the question is "two groups?": the same histogram with one panel per coal type (Bituminous, Subbituminous), or overlaid outlines, would make that comparison directly. That turns it into a two-variable figure.

## fig02 (Q2) Cost vs. heat content, colored by coal type: scatter

**Four questions**
1. Axes: cost (outcome) on y, heat content on x. Two numeric variables, so a scatter plot.
2. Color = coal type, a category with 4 groups. Size and shape are unused. That's correct: adding either would crowd 5,127 dots.
3. Overlay in one panel, so the reader sees where each coal type sits on the same scales.
4. Types: both axes are continuous numbers and coal type is categorical, so the mapping fits.

**Problems, most serious first**
1. The title reports the overall correlation (0.52), but inside each coal type the correlation is much weaker: Bituminous 0.14 (2,520 rows), Subbituminous 0.36 (2,495 rows), Lignite 0.13 (93 rows). A reader may take the title as "within any coal, more heat goes with a higher price," which this table does not show. (Numbers printed by the script under "fig02".)
2. Overplotting: about 5,000 dots in two dense clouds hide how many deliveries sit in each area.
3. "Other coal" (19 rows, gray) is nearly invisible.
4. Three deliveries above $10 are off the top edge (stated in the caption).

**Different form?** One panel per coal type, each with its own trend line, would show the within-type relationship that problem 1 is about. That is three or more variables through panels.

## fig05 (Q5) Contract vs. spot inside each coal type: box plot

**Four questions**
1. Axes: cost (outcome) on y, coal type (category) on x. A category on an axis, so boxes are a good fit.
2. Color = purchase group (2 categories). No size or shape.
3. Contract and spot are overlaid side by side within each coal type, so the reader compares the pair directly. Coal types sit next to each other on one scale.
4. Types: cost is continuous, and both categories are unordered. The mapping fits.

**Problems, most serious first**
1. The two spot boxes rest on 263 and 241 deliveries, against about 2,250 for each contract box. The n labels show this, but box widths are equal, so the boxes look equally certain.
2. 17 deliveries above $8 are cut off by the y-axis limit (stated in the caption).
3. Lignite and other coal are left out because they had no spot deliveries. A reader of the figure alone would not know they exist (stated in the caption).
4. The subtitle carries the four medians in text. It is long, and the reader has to match text to boxes.

**Different form?** A dot plot of the four medians with their counts would make the "gap reverses" comparison faster, but it would hide the spread. Trevor's Q5 expectation was about spread ("smoother" contract prices), so the box plot keeps what his question needs.

## fig06 (Q6) Median cost by transport mode: bar chart

**Four questions**
1. Axes: median cost (outcome) on y, transport mode (category) on x, ordered by median from low to high.
2. No color, size or shape. One series in the neutral color.
3. One panel.
4. Types: mode is an unordered category, given an order by value. The median is computed.

**Problems, most serious first**
1. The modes carry very different coal types. River barge is 100% bituminous (1,070 of 1,070). Truck is 80% bituminous (281 of 350). Rail is 68% subbituminous (2,409 of 3,568). Conveyor is 60% subbituminous (71 of 118). Bituminous costs more overall (Q3), so a reader may credit the gap to the shipping mode when coal type differs across the bars. (Counts from `output/tables/q07_coal_type_by_transport_mode.csv`.)
2. Bars show only the median, with no spread. Q6 tables show the middle half of deliveries spans about $1.40 for rail.
3. Three small modes (22 deliveries) are left out. This is stated in the caption.

**Different form?** Bars split or panelled by coal type would show the mode gap inside each coal type. That gives 3 variables and addresses problem 1.

## fig09 (Q9) Monthly median cost by coal type: line chart

**Four questions**
1. Axes: time runs left to right (month) and median cost is on y. This is correct.
2. Color = coal type, with direct labels at the line ends, so identity isn't carried by color alone.
3. Overlay, because the two lines don't cross and share one scale.
4. Types: month is ordered time with 12 values, shown as separate months. Coal type is a category.

**Problems, most serious first**
1. The y-axis starts at $0, which keeps the yearly range of the monthly medians ($0.41 for bituminous, $0.18 for subbituminous) visually small. This is honest, but Trevor's Q9 expectation was about a winter rise, and that is hard to judge at this scale.
2. Lignite and other coal are left out (under 30 deliveries a month).
3. Each point is a median of 182–236 deliveries, and the mix of plants can change month to month. The line does not show that.

**Different form?** No. A line is the right form for change over time. One option is a second version with a zoomed y-axis, labeled as zoomed.

## fig12 (Q12) Correlation matrix: heat map

**Four questions**
1. Axes: the same variable list on both axes, in codebook order. Lower triangle only, so no repeated cells.
2. Color = correlation on a diverging scale centered on 0, with the value printed in every cell.
3. One panel.
4. Types: correlation is continuous from −1 to 1 with a diverging scale. Four of the 12 variables are 0/1. Their correlations are point-biserial correlations, which are smaller by nature, and the figure does not say so.

**Problems, most serious first**
1. Two of the 12 variables are data-quality flags (exact copy, cost over $10), not price drivers. They take space from the variables the decision-maker asks about.
2. "Above monthly median" is built from cost, so their 0.70 is expected, not a finding. A reader may count it as one.
3. Cells use different row counts: 4,607 to 5,128 rows, because of missing moisture and contract dates. This is stated in the caption only.

**Different form?** For the decision-maker's question ("what goes with price?"), a sorted bar or dot chart of each variable's correlation with cost would be faster to read. The course requires the heat map itself (Part 6), so the heat map stays and that chart could be an extra.

---

## Fixes made (2026-12-07)

Trevor left the choice to the assistant ("whatever you think is best"). The assistant fixed the three problems most likely to make a reader take away something the table does not show. Old and new versions side by side: `scratch/before_after/` (not in Git).

| Figure | Problem fixed | Change |
| --- | --- | --- |
| fig01 | Couldn't show whether the two peaks are two coal types (Trevor's Q1 expectation) | Bars stacked by coal type; outline is still all 5,127 deliveries |
| fig02 | Title gave the overall correlation (0.52) while within-type correlations are 0.13–0.36 | One panel per coal type, each heading shows its own correlation and count; placeholder title gives both numbers |
| fig06 | Each mode carried different coal types | Bars by transport mode inside each coal type (groups under 30 left out and listed in the caption) |

Not changed: fig05, fig09, fig12 (their problems are stated in their captions or are a choice for Trevor, such as the zoomed y-axis on fig09).
