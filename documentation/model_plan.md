# Model plan (Prompt 8.1)

Drafted by the assistant on 2026-12-07 from `scripts/09_model_candidates.R`. **Nothing has been fitted.** The choice of predictors is Trevor's.

- **Predictive problem statement (draft, README):** at the time a delivery is arranged, estimate its price ($ per MMBtu) and whether it will cost more than that month's median (yes/no).
- **Moment of prediction:** when the purchase is being arranged, before the invoice.
- **Numeric target:** `cost_per_mmbtu`, delivered cost in dollars per million Btu (5,127 rows with a value).
- **Yes/no target:** `above_median`, 1 = cost above that month's median, 0 = otherwise (2,558 yes, 2,569 no, 1 missing). The coding is already in the codebook.
- Evidence tables: `output/tables/m01_candidates_numeric.csv`, `m01_candidates_categorical.csv`, `m01_candidate_pairs.csv`, `m01_not_allowed.csv`.

## Proposed candidates (the same six for both targets)

| # | Candidate | Type | Evidence for cost (rows) | Evidence for above-median (rows) | Flags |
| --- | --- | --- | --- | --- | --- |
| 1 | Coal type (reference: Subbituminous) | categorical | Mean cost: Bituminous +$1.39 (2,520 vs 2,495); Lignite +$0.55 (93); Other coal +$0.80 (19, under 30) | Share above median: Bituminous 0.75 vs 0.25 (+0.50); Lignite +0.08; Other coal +0.75 (19, under 30) | The Bituminous indicator correlates 0.90 with heat content and −0.94 with moisture (**above 0.8**) |
| 2 | Heat content (MMBtu/ton) | numeric | r = 0.52 (5,127) | r = 0.48 (5,127) | **Above 0.8** with moisture (−0.96) and with Bituminous (0.90). **Known only approximately when arranging**: it is measured at delivery; the buyer knows the contract spec or the mine's typical coal |
| 3 | Moisture (%) | numeric | r = −0.56 (5,115) | r = −0.53 (5,115) | **Above 0.8** with heat (−0.96) and Bituminous (−0.94). Known only approximately (as heat). 12 rows missing, which would be left out of the model |
| 4 | Ash (%) | numeric | r = 0.41 (5,127) | r = 0.39 (5,127) | Known only approximately (as heat). 0.65 with Bituminous, −0.62 with moisture (under 0.8) |
| 5 | Primary transport mode (reference: Rail) | categorical | Mean cost vs rail: River barge +$0.41 (1,070); Truck +$0.92 (350); Conveyor −$0.74 (118); three modes under 30 rows (22 rows in all) | Share above median vs rail (0.44): River +0.16; Truck +0.35; Conveyor −0.18 | Three small categories (not reported 11, tidewater 9, other water 2) |
| 6 | Purchase group (reference: Contract) | categorical | Mean cost: Spot −$0.08 (504 vs 4,623) | Share above median: Spot 0.42 vs 0.51 (−0.085) | None. Weak overall, but it is the buying choice in the problem statement |

**Considered, not proposed:**
- **Sulfur:** r = 0.22 with cost, 0.27 with above-median; 0.80 with Bituminous.
- **Quantity:** r = −0.17 / −0.13.
- **Months to contract expiration:** r = −0.07; missing for all 509 spot or undated rows, so using it would drop every spot purchase.
- **Month:** r = −0.05.
- **Plant state:** 33 categories.
- **Supplier:** 124 categories.

**Not allowed** (other versions of the target, or a data flag):
- `fuel_cost_cents`
- `cost_over_10`
- `above_median` in the cost model
- `cost_per_mmbtu` in the yes/no model
- `exact_copy`

**The course rule is met:** across the two models there is at least one categorical and one numeric predictor.

## Choices (2026-12-07, before fitting)

Trevor asked the assistant to choose the predictors. The assistant chose the same four for both models: heat content, ash, transport mode and purchase group.

- **Coal type and moisture were left out** because each correlates above 0.8 with heat content.
- **Heat content was kept over moisture** because it has no missing rows.

Trevor then picked the direction he expects for each predictor, before anything was fitted:

| Predictor | Trevor's expected direction (cost, and the chance of being above the monthly median) |
| --- | --- |
| Heat content (MMBtu/ton) | Higher heat goes with higher cost |
| Ash (%) | Higher ash goes with lower cost |
| Transport mode (vs Rail) | Truck costs more than rail; river barge costs more than rail; conveyor costs less than rail |
| Purchase group: Spot (vs Contract) | Spot goes with higher cost |

Fitted models and their numbers: `documentation/model_results.md` (written by `scripts/10_models.R`).
