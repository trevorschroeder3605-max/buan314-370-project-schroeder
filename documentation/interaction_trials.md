# Interaction trials (Prompt 7.4)

Quick trial versions made with plotly in R on 2026-12-07, by `scratch/part7_interaction_trials.R`. They are saved in `scratch/trials/` (ignored by Git) and are not deliverables. Trevor chose which three to try. He decides which are worth building in the HTML report (Prompt 7.5) after looking at them.

| Trial | Figure | Interaction | What it lets a reader learn that the static figure does not (two sentences) | Question from the exploration plan it answers faster |
| --- | --- | --- | --- | --- |
| 1 | fig02 scatter | Hover a dot for plant, state, supplier, coal type, purchase group, month, tons, heat and cost; drag a box to zoom | The static scatter shows about 5,000 unnamed dots. Hover names the plant and supplier behind any unusual dot, and zoom separates the dense clouds where dots sit on top of each other. | Q8 (which suppliers deliver at the highest and lowest prices): a reader can point at the highest-priced dots and see the supplier at once, instead of reading the 26-row supplier table. |
| 2 | fig05 box plot | Click Contract or Spot in the legend to switch that group off and on | With one group switched off, the reader sees the other group's spread alone on the same scale. Beyond that it shows nothing the static box plot does not already show. | Q5. Flagged: the static figure answers it about as well. |
| 3 | fig12 heat map | Hover a cell for both variable names, the correlation and the rows used | The static heat map prints the correlation but not how many rows each cell rests on (4,607 to 5,128), and the reader has to trace two axis labels by eye. Hover gives both names and the row count in one place. | Q12 (which variables move together with each target), mostly for the row counts. |

To open them, run the trial script (it opens all three in your web browser).
