# Proposal: problem statements and viability scorecard

**Status:** DRAFT. The statements below are starting drafts written with the assistant (Prompts 1.1–1.3), revised 2026-12-02 to the "what drives the price" framing. The course requires that Trevor rewrite all three in his own words, then run Prompt 1.4 (planned for the end of the project).

**Lead question (decided 2026-12-02):** What drives the price a utility pays for coal: what it buys (coal quality), how it ships it (transport mode), or how it buys it (contract vs. spot, supplier)?

Working doc with the plain-language summary and an example row: [Claude Doc: Power Plant Fuel Buying, Contract vs. Spot](https://claude.ai/artifact/BxVq6sTQj12v5Re9J6AYAM)

## Three problem statements (draft)

**Descriptive (what happened):** The fuel procurement manager at a regulated U.S. electric utility needs to see how the delivered price of coal, in dollars per million Btu, differed by what was bought (coal rank, heat content, moisture, ash, sulfur), how it was shipped (primary transport mode) and how it was bought (contract vs. spot purchase, supplier) across all coal deliveries to U.S. regulated utility plants in 2024, to learn which of these go with higher prices.

**Predictive (what could happen):** When a coal delivery is being arranged, and the supplier, purchase type, quantity, coal quality and transport mode are known, the manager wants two estimates:
- **Regression problem:** the delivered price, in dollars per MMBtu.
- **Classification problem:** whether the delivery will cost more than that month's median coal price (yes/no).

**Prescriptive (what should be done):** Given those estimates, what share of next year's coal should a plant buy under contract vs. spot, and from which suppliers, to minimize total fuel cost, while keeping a minimum share under contract for supply security and staying within each supplier's capacity?

## Five parts check

| Part | Descriptive | Predictive | Prescriptive |
| --- | --- | --- | --- |
| Decision-maker | Utility fuel procurement manager | Same | Same |
| Decision or need | Learn which buying choices went with lower prices | Estimate price and overpay risk before buying | Split tons between contract/spot and suppliers |
| Outcome measure (units) | Delivered cost, $ per MMBtu | $ per MMBtu; above monthly median (1/0) | Total fuel cost, $ |
| Scope (one row; population, place, period) | One coal receipt at one regulated U.S. utility plant, one month, one supplier, one purchase type; 2024 | Same | Plant-year purchasing plan |
| Value | Shows where prices run high | Flags likely overpriced deliveries in advance | Lower fuel cost within supply-security limits |

## Viability scorecard

Evidence from the **R screen run on 2026-11-30** (`scratch/part2_viability_screen.R`, read only; full printout in `scratch/part2_screen_output.txt`). Scope used for the screen, in memory only: FUEL_GROUP = Coal and Regulated = REG.

| Criterion | Score | Evidence |
| --- | --- | --- |
| Access | Pass | Trevor downloaded f923_2024.zip from the EIA-923 page himself; files are in data/raw/f923_2024/ and load in R. |
| License | Pass | EIA's Copyrights and Reuse page (https://www.eia.gov/about/copyrights_reuse.php, read 2026-11-30): "U.S. government publications are in the public domain and are not subject to copyright protection." and "You may use and/or distribute any of our data, files, databases, reports, graphs, charts, and other information products". Reposting the raw files in the repository is allowed. |
| Relevance | Pass | Has delivered cost (outcome), purchase type, supplier, transport mode, mine state, coal rank, heat, sulfur, ash, moisture. |
| Granularity | Pass (note) | One row = one fuel receipt record for a plant and month, not a total. Plant + month + supplier + purchase type + fuel is NOT unique: 2,466 combinations repeat (6,924 rows), likely separate mines or contracts. Define the row precisely in Part 5. |
| Size | Pass | Sheet: 36,356 rows × 32 columns. Coal at regulated plants: 5,128 rows, all with a cost; 1 row has cost = 0. |
| Variable mix | Pass | Numeric: cost, quantity, heat, sulfur, ash, mercury, moisture, chlorine. Categorical: purchase type, coal rank, transport mode, mine type, mine state, plant state, supplier. Yes/no target splits 2,558 yes / 2,570 no. |
| Correlation | Pass | n = 5,128 for every pair. With cost ($/MMBtu): moisture −0.56, heat content 0.52, ash 0.41, sulfur 0.22, quantity −0.17. With above-median: moisture −0.53, heat 0.48, ash 0.39, sulfur 0.27, mercury −0.14. Fifths check: average cost falls steadily from $3.68 to $1.90 across moisture fifths (about 1,025 rows each), so the pattern is not a few extreme rows. |
| Documentation | Pass | Data dictionary inside the workbook: sheet "Page 7 File Layout". |
| Provenance | Pass | Published directly by the U.S. Energy Information Administration; workbook title reads "Fuel Receipts and Cost Time Series File, 2024 Final Data". |
| Privacy and ethics | Pass | Rows describe power plants and companies; no people. |
| Room to grow | Pass | Purchase type, supplier and transport mode are levers the buyer controls. |

**Decision (Trevor, 2026-11-30): GO.** No fails and no concerns remain.

**Things the screen surfaced (for Trevor to weigh, not decisions):**
- **Contract vs. spot barely relates to price** (spot −0.02 with cost, −0.05 with above-median). The statements lead with contract vs. spot, so this is worth deciding on before the rewrite: keep it as a question the descriptive part answers (possibly "no difference overall, but maybe within coal rank or region"), or lead with coal quality instead.
- **Heat content and moisture are almost the same measurement** (−0.96). Wet coal carries less energy per ton. Part 8 flags pairs above 0.8, so a model should use one of them, not both.
- Moisture and chlorine load as text in R because other fuel rows hold "."; cost does too. Convert in the cleaning script.
- 11 coal rows have no transport mode; 1 has cost = 0. For the Part 5 audit.
- Purchase types in scope: C 4,573 · S 505 · NC 50.
