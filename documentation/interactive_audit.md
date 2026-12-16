# Interactive report audit (Prompts 11.3–11.5)

Run by the assistant on 2026-12-16 against `docs/index.html`, built by `scripts/12_page_data.R` from `data/processed/coal_receipts_2024.csv`. Values marked "from the data" were computed in R straight from the processed file, not read from the page.

## 1. Every figure in the static report is in the page, drawn by the page
| PDF figure | Page | Drawn by | Interactive |
| --- | --- | --- | --- |
| 1 Price distribution (fig01) | Figure 1 | page SVG, stacked $0.25 bands | no (plan: static) |
| 2 Cost vs heat content (fig02) | Figure 2 | page SVG, one dot per delivery (5,127) | hover/tap a dot; drag to zoom; double-click or "Reset zoom" |
| 3 Contract vs spot (fig05) | Figure 3 | page SVG box plots | no (plan: trial dropped) |
| 4 Transport mode (fig06) | Figure 4 | page SVG bars | no |
| 5 Monthly medians (fig09) | Figure 5 | page SVG lines | hover/tap a month |
| 6 Correlation matrix (fig12) | Figure 6 | page SVG heat map | hover/tap a cell |
| 7–8 Model 1 (figm1, figm2) | Figures 7–8 | page SVG scatter | no |
| 9 Model 2 (figm3) | Figure 9 | page SVG histograms | no |
| Explorer | "Explore the prices yourself" | page SVG + summary table | coal type × purchase type |

No `<img>` tags and no image files: 0 found.

## 2. Values read off the page vs. the processed data
| Where | Page shows | From the data |
| --- | --- | --- |
| fig09 hover, June, bituminous | $3.33 median, 201 deliveries | 3.33, 201 |
| fig12 hover, quantity × cost | −0.17, 5,127 rows | −0.17 |
| fig01 title | $1.84 to $3.33, median $2.35 | Q1 1.84, Q3 3.33, median 2.35 |
| Explorer: All + Both | 5,127; median $2.35; $1.84 to $3.33; mean $2.73 | 5,127; 2.35; 1.84–3.33; 2.73 |
| Explorer: Bituminous + Contract | 2,257; median $3.15; $2.35 to $4.20; mean $3.42 | 2,257; 3.15; 2.35–4.20; 3.42 (= Table 4) |
| Explorer: Subbituminous + Spot | 241; median $1.58; $1.45 to $1.84; mean $1.78 | 241; 1.58; 1.45–1.84; 1.78 (= Table 4) |
| Explorer: Lignite + Spot | "No deliveries match this choice" message | 0 rows |

The text in the page is Trevor's text from the static report, word for word, so its numbers are the report's numbers. Tables 3, 4 and 8–12 and both equations are drawn from `output/tables` inside the page's data block. Mismatched numbers found: **none**.

## 3. One file, nothing loaded from elsewhere
Opened in Chrome with the network switched off: 10 charts drawn, 0 page errors, **0 requests outside the file**. No fonts, libraries, images or stylesheets are linked.

## 4. Works copied alone to an empty folder
Copied `index.html` by itself to an empty folder and opened it offline: every chart and the explorer work.

## 5. Phone width
Checked at 390 px wide: every figure redraws to the screen width, the correlation matrix switches to short labels (full names on tap), tables scroll sideways, and the explorer controls stack. Hover interactions also respond to a tap.

## Still to do (11.6)
Push, turn on GitHub Pages (Settings → Pages → Deploy from a branch → `master`, folder `/docs`), then open https://trevorschroeder3605-max.github.io/buan314-370-project-schroeder/ in a private window and on a phone.
