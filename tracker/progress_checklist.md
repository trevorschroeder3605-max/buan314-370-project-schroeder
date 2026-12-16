# Progress checklist

Ticked only when the checkpoint has actually passed.

## Where to pick up next
1. Part 11: HTML report.
2. Trevor: write "What I found" for Q1-Q12 (gist for Q1 already given); then replace the placeholder figure titles with his sentences; then 6.3.
3. At the end of the project: rewrite the three problem statements in my own words and run Prompt 1.4.

## Milestones

| Milestone | Parts | Due | Status |
| --- | --- | --- | --- |
| 1. Proposal | 1, 2 | | In progress |
| 2. Data confirmed | 2, 3, 4 | | Done 2026-12-02 (once pushed) |
| 3. Data ready | 5 | | Done 2026-12-02 |
| 4. Draft findings | 6, 7, 8 | | Not started |
| 5. Final submission | 9–13 | | Not started |

## By part

**Part 0. Tools and accounts**
- [ ] R, RStudio, Git installed; packages checked (Prompt 0.1)
- [ ] GitHub and Overleaf accounts made, emails confirmed

**Part 1. Frame the problem**
- [x] Brainstorm and candidate questions (Prompts 1.1–1.2)
- [x] Draft three statements (Prompt 1.3)
- [ ] Rewrite all three in my own words (planned for the end of the project)
- [ ] Critique with Prompt 1.4 and fix

**Part 2. Find data**
- [x] Data downloaded myself (EIA-923 2024)
- [x] Preliminary screen: size, variable mix, correlation (Python quick check)
- [x] Inspect the file in R (Prompt 2.2), 2026-11-30
- [x] Correlation screen rerun in R (Prompt 2.3), 2026-11-30: passes for both targets
- [x] Scorecard final with no fails (Prompt 2.4): all 11 pass; Trevor decided GO on 2026-11-30

**Part 3. Workspace and GitHub**
- [x] Folder layout, CLAUDE.md, .gitignore, documentation files
- [x] Git repository + public GitHub repo, first push (Prompt 3.2), 2026-12-02: https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder
- [ ] Prompt log gains an entry without being asked

**Part 4. Collect data and provenance**
- [x] Provenance record complete, nothing UNVERIFIED (2026-12-02)
- [x] Row and column counts recorded; EIA publishes none, record explains (2026-12-02)
- [x] Download script with checksums: scripts/01_get_data.R passes

**Part 5. Clean + codebook**
- [x] Audit (5.1), 2026-12-02: documentation/data_audit.md (17 checks)
- [x] Cleaning plan with my decisions (5.2), 2026-12-02
- [x] Cleaning script (5.3), 2026-12-02: 5,128 rows x 33 columns; 15 logged steps; accounting closes
- [x] Codebook (5.4), 2026-12-02: 33 rows = 33 columns; nothing UNDOCUMENTED; read row by row
- [x] Validation script passes (5.5), 2026-12-02: 31 of 31 tests

**Part 6. Explore**
- [x] Exploration plan drafted (6.1), 2026-12-02; Trevor's "What I expect" written for all 12
- [x] Tables for all 12 sub-questions (6.2), 2026-12-02
- [ ] Challenge my interpretations (6.3): waits on Trevor's "What I found" sentences
- [x] Correlation matrix of every numeric variable + heat map (6.4), 2026-12-02; Trevor ran it himself; 0 of 28 correlations changed by more than 0.05 since Prompt 2.3
- [ ] Trevor writes "What I found" for Q1–Q12 in his own words (deferred 2026-12-02; Q1 gist given, start there)

**Part 7. Visualize**
- [x] One style and palette (7.1), 2026-12-02: scripts/07_style.R, output/style/colors.json, fig00 palette check
- [x] Six figures prototyped (7.2), 2026-12-02: scripts/08_figures.R (titles are placeholders until Trevor writes his findings)
- [x] Figure review written (7.3), 2026-12-02: documentation/figure_review.md; Trevor picks which problems to fix
- [x] Fixes from the review made (7.3), 2026-12-07: fig01, fig02, fig06; before/after in scratch/before_after/
- [x] Interaction trials (7.4), 2026-12-07: Trevor ran them and kept fig02 hover + zoom, fig05 groups on/off, fig12 hover
- [x] HTML plan drafted (7.5), 2026-12-07: documentation/interactive_plan.md; 3 open choices for Trevor at the bottom

**Part 8. Predict**
- [x] Plan predictors (8.1), 2026-12-07: predictors chosen (delegated), Trevor's expected directions recorded before fitting
- [x] Regression (8.2), 2026-12-07: R-squared 0.372, RMSE $1.02, 5,127 rows; three rows checked by hand
- [x] Linear probability model (8.3), 2026-12-07: R-squared 0.320; 75.1% correct vs 50.1% majority; 14 below 0, 92 above 1
- [x] Three scenarios (8.4), 2026-12-07: output/tables/m04_scenarios.csv (cases proposed by the assistant; none outside the data)
- [ ] Check my reading (8.5): waits on Trevor's interpretation sentences

**Part 9. Replication package**
- [x] Master script + README (9.1), 2026-12-07: run on the Mac
- [x] Package versions (9.2), 2026-12-07: R 4.6.1, readxl 1.6.0, ggplot2 4.0.3, jsonlite 2.0.0 (documentation/software_versions.txt); restore with scripts/install_packages.R
- [x] Fresh-copy test (9.3), 2026-12-07 on the Mac: 49 outputs removed and rebuilt, 55 of 55 files match (documentation/fresh_copy_test.md). Still to do: have a classmate follow the README

**Part 10. Static report (Overleaf)**
- [x] LaTeX skeleton (10.1), 2026-12-07: report/static (main.tex, sections with boxes for Trevor's text; all 9 figures and 14 tables numbered, captioned and referred to); scripts/11_report_tables.R builds every table, equation and number command from output files; compiles with no errors (21 pages incl. appendices)
- [x] Overleaf zip (10.3), 2026-12-07: report/overleaf_upload.zip (38 files, about 880 KB; not in Git; rebuilt by script 11)
- [x] Trevor's text in the boxes (2026-12-16); compiled in Overleaf by Trevor (24 pages), PDF saved as report/static_report.pdf
- [ ] Number audit (10.2)

**Part 11. Interactive HTML report**
- [x] Data export (11.1) · Page (11.2) · Figures rebuilt (11.3) · Explorer (11.4) · Audit (11.5), 2026-12-16: docs/index.html (one file, about 330 KB), data written by scripts/12_page_data.R; audit in documentation/interactive_audit.md
- [ ] Live on GitHub Pages (11.6): Trevor pushes, then Settings → Pages → Deploy from a branch → master, /docs

**Part 12. Presentation**
- Not required: Trevor reports the presentation part has been dropped for him (2026-12-16)

**Part 13. Postmortem**
- [ ] Evidence tally (13.1) · Task table + six answers in my words · Tested against the record (13.2)

## Final submission checklist (22 items)

**Framing and data**
- [x] Three statements in my own words, in the README and both reports
- [ ] Scorecard with no fails in documentation/proposal.md
- [ ] ~500+ rows, 3+ numeric and 2+ categorical variables
- [ ] Provenance complete, nothing UNVERIFIED
- [ ] Raw data untouched in data/raw
- [ ] Codebook complete, nothing UNDOCUMENTED
- [ ] Wrangling log adds up; validation passes

**Analysis, figures and models**
- [ ] Exploration plan: expect + found filled for every row
- [ ] Correlation matrix as table + heat map
- [ ] 6+ figures, 4+ chart forms, by scripts, in both reports (slides not required)
- [x] HTML shows the same figures, 3+ interactive
- [x] One explorer (2+ controls → chart + summary)
- [ ] Both models with equation, interpretation, fit, figures, scenarios

**Reproducibility**
- [ ] Public GitHub repo, commits spread over time
- [ ] README: links, run steps, script table, AI-use statement
- [x] Fresh-copy test passed (2026-12-07, 55/55; rerun after scripts 11-12 were added)
- [ ] Prompt log covers every part, including loops
- [ ] Postmortem done and linked from README

**The three deliverables**
- [x] Static report PDF from Overleaf in report/
- [ ] Interactive report live on GitHub Pages, works offline
- ~~Presentation 18–22 min, ends with postmortem, link works signed out~~ (not required, 2026-12-16)
- ~~Slides PDF in presentation/ with the prototyped figures~~ (not required, 2026-12-16)
