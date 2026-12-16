# Notes and decisions

Decisions are Trevor's. The assistant logs them when they're made; suggestions it made but Trevor didn't adopt are not logged as decisions.

## Decision log

| Date | Decision | Why | Alternatives considered | Decided by |
| --- | --- | --- | --- | --- |
| 2026-11-16 | Topic must relate to procurement | Career goal is procurement | Any topic | Trevor |
| 2026-11-18 | Use EIA-923 fuel receipts (coal, contract vs. spot) | Real buying decision; transaction-level public data | Federal single-bid contracts; Commodity Flow Survey; FDA drug shortages | Trevor |
| 2026-11-23 | One year only: 2024 | Simpler; enough rows; 2024 is EIA's latest final year | Stack 2022–2024; use 2025 | Trevor |
| 2026-12-02 | Cleaning plan (Prompt 5.2) decided by the course instructions: all recommendations except P3, where the row is kept and cost set to missing instead of dropped. Expected 5,128 rows | Each choice cites a course rule (see documentation/cleaning_plan.md) | Assistant's original recommendations (drop the cost-0 row) | Trevor (asked the assistant to decide by the instructions) |
| 2026-12-02 | Lead question: "what drives the price" (coal quality, transport, purchase type); contract vs. spot becomes one tested lever | Purchase type alone correlates −0.02 with price; quality carries the models | Keep contract vs. spot as headline | Trevor (adopted the assistant's recommendation) |
| 2026-12-02 | Rewrite the problem statements in my own words at the end of the project | Trevor's call | Rewrite now (Milestone 1) | Trevor |
| 2026-11-30 | Part 2 viability: GO | All 11 scorecard criteria pass (R screen + EIA public-domain license) | Rescope; no-go | Trevor |
| 2026-11-23 | Language: R | Course choice; pick one and never switch | Python | Trevor |
| 2026-12-07 | Approved installing the plotly package for the Prompt 7.4 trials | Fastest way to try interactions in R | Skip the trials and go straight to the HTML plan | Trevor |
| 2026-12-07 | Chose three interactions to try: fig02 hover + zoom, fig05 groups on/off, fig12 hover | Course needs at least three interactive figures | fig09 step through months / hover | Trevor |
| 2026-12-07 | Kept the three tried interactions (fig02 hover + zoom, fig05 groups on/off, fig12 hover) for the HTML report ("okay thats good") | Tried them in Prompt 7.4 | fig09 hover as the third | Trevor |
| 2026-12-07 | HTML plan: fig09 hover replaces fig05 on/off as the third interactive figure; fig02 keeps all 5,127 dots; explorer controls = coal type + purchase group | fig05's toggle added little; 5,127 is only 2.5% over the guide | Keep fig05; 5,000-dot sample; coal type + transport mode | Trevor |
| 2026-12-16 | Left the six figure titles to the assistant ("you can just make good titles thats fine"); titles are in scripts/08_figures.R | | Write each title himself | Trevor (delegated) |
| 2026-12-07 | Left the choice of model predictors to the assistant ("do number 1 for me"); assistant chose heat content, ash, transport mode, purchase group for both models | Coal type and moisture each correlate above 0.8 with heat | Coal type instead of heat; moisture instead of heat | Trevor (delegated) |
| 2026-12-07 | Expected directions before fitting: heat +, ash -, spot +, truck and river barge above rail, conveyor below rail | Recorded before fitting (course Part 8) | | Trevor |
| 2026-12-07 | Left the choice of figure fixes to the assistant ("whatever you think is best"); the assistant fixed fig01, fig02 and fig06 (see documentation/figure_review.md) | | Leave all figures as they were | Trevor (delegated) |
| 2026-12-16 | No recorded presentation or slides (Part 12) | Trevor: "I don't have to do the presentation part anymore" | Record the 18–22 min presentation | Trevor |

## Working notes

- The project folder name ends in a space ("Descriptive analytics project "). Open the project with the .Rproj file so paths are relative.
- The assistant in claude.ai chat can read and write this folder but can't run R. R scripts run on the Mac (RStudio or Claude Code).
- Project folder renamed to buan314-370-project-schroeder on 2026-12-02 (removed the trailing space). Git set up the same day: public repo https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder, default branch "master". RStudio holds the GitHub token (gitcreds); it is never written in any file.
- The course PDF is in course_materials/ and is kept out of Git.
- Spot purchases are only about 10% of rows (505 of 5,128).
- fuel_cost (and other numeric columns) load as text in R because some rows in the full sheet contain "." instead of a number (withheld costs). Convert with as.numeric() in the cleaning script; log it in Part 5. Confirmed in R on 2026-11-30: coal/regulated = 5,128 rows; C 4,573 · NC 50 · S 505.
