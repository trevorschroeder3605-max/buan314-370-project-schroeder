# Project rules

This is a course project in exploratory data analysis (BUAN 314-370, University of San Diego). I am the analyst and decision-maker. You write and run the code. I am not a programmer, so explain what you did in plain English.

## This project at a glance
- **Analyst:** Trevor Schroeder
- **Decision-maker:** the fuel procurement manager at a regulated U.S. electric utility.
- **Question:** what drives the price a utility pays for coal: what it buys (coal quality), how it ships it (transport mode), or how it buys it (contract vs. spot, supplier)? Contract vs. spot is one tested lever, not the headline (it correlates −0.02 with price overall).
- **GitHub:** user trevorschroeder3605-max; repository buan314-370-project-schroeder (public).
- **Data:** EIA Form EIA-923, Schedule 2 (Fuel Receipts and Costs), 2024 final data.
  - File: `data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx`
  - Sheet: `Page 5 Fuel Receipts and Costs` (column headers are on row 5; rows 1-4 are titles).
  - Data dictionary: sheet `Page 7 File Layout` in the same workbook.
  - `FUEL_COST` is in **cents per MMBtu** (548 = $5.48 per MMBtu).
- **One row (raw):** one fuel receipt at one plant in one month from one supplier under one purchase type.
- **Planned scope (NOT yet approved as a cleaning step):** FUEL_GROUP = Coal, Regulated = REG.
- **Numeric target:** delivered fuel cost per MMBtu.
- **Yes/no target:** delivery cost above that month's median coal price (1 = yes, 0 = no).
- **Moment of prediction:** when the purchase is being arranged, before the invoice. Cost never goes in as a predictor.
- The project folder name ends in a space ("Descriptive analytics project "). Always use paths relative to the project folder (the `.Rproj` file sets this). Never hard-code the full path.

## Tools
- Language: **R** for all data work, analysis, models and figures. Do not switch languages.
- Visualizations are prototyped with any plotting library in R. The finished versions are saved by the numbered scripts, and those files are the ones used in the LaTeX report and in the slides. Quick trials go in the scratch folder.
- The HTML report shows the same visualizations, rebuilt in its own CSS and JavaScript. Do not paste image files into it.
- The static report is LaTeX, compiled in Overleaf.
- The interactive report is one hand-written HTML file with its CSS and JavaScript inside it. No page generators, no notebooks exported to HTML, no libraries loaded from the web.
- Use paths relative to the project folder. Set a seed wherever anything is random.

## Data
- Never change, rename or delete anything in data/raw.
- Every change to the data happens in a numbered script in scripts/, never by hand and never in a one-off command.
- Never drop rows, drop columns, fill in missing values or recode categories unless I have approved that specific step.

## Documentation (do this without being asked)
- After any step that changes rows or columns, add a row to documentation/wrangling_log.md: step number, what changed, why, rows before, rows after, script name.
- Whenever a variable is created, renamed or recoded, update documentation/codebook.md.
- After each prompt, add an entry to documentation/prompt_log.md: date, my prompt as I wrote it, a one-line summary of what you did, the files you changed.
- Take variable definitions from the source's data dictionary (sheet `Page 7 File Layout`). If something is undocumented, write UNDOCUMENTED. Do not guess.

## Trackers (also do this without being asked)
- **tracker/charts_list.md:** whenever a figure is planned, created, changed, put in the report, put in the slides or rebuilt in HTML, update its row. Keep the requirement counter at the top current.
- **tracker/findings.md:** whenever a summary table answers a sub-question, add the result as a number with its count and source file. Leave the "in my words" column for me.
- **tracker/notes_and_decisions.md:** whenever I make a decision (approve a cleaning step, choose predictors, pick a chart), log the date, the decision, why, and the alternatives. Record only decisions I made; never log a suggestion of yours as my decision.
- **tracker/progress_checklist.md:** tick an item only when its checkpoint has actually passed. Update "Where to pick up next" at the end of every session.
- **tracker/open_questions.md:** add any question that needs me or the instructor; mark it answered when it is.

## Models
- Models are ordinary linear regressions only, fitted on all rows of the processed data. That includes the classification problem, which uses a linear probability model. Do not use any other kind of model. Do not split the data or choose variables automatically.

## Results
- Report numbers and where you saved them. Give the count behind every average and percentage.
- Do not interpret findings or write conclusions for me unless I ask.

## Git and safety
- Ask before installing software, deleting any file, or creating anything on GitHub.
- No passwords, keys or personal information in any file.
- When a step is finished and checked, commit with a message that says what changed and why, then push. Never rewrite history.
- Never commit anything in course_materials/ or scratch/ (both are in .gitignore). List any file over 50 MB before committing and leave it out.
