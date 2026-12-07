# Model results (Part 8)

<!-- AUTO:START -->
*Written by scripts/10_models.R. Numbers only; no interpretation.*

## Model 1: delivered cost ($ per MMBtu), ordinary linear regression

- Rows used: 5,127 (left out: 1, missing cost)
- Reference categories: transport mode = Rail; purchase group = Contract.
- R-squared: 0.3715; RMSE: $1.0233 per MMBtu
- Equation: Predicted delivered cost ($/MMBtu) = -1.7238 + 0.1943 x [Heat content (MMBtu/ton)] + 0.0803 x [Ash (%)] - 0.6441 x [Transport: River barge (vs Rail)] + 0.3076 x [Transport: Truck (vs Rail)] - 0.5944 x [Transport: Conveyor (vs Rail)] + 0.9976 x [Transport: Tidewater pier (vs Rail)] + 6.9378 x [Transport: Other water (vs Rail)] + 1.2819 x [Transport: Not reported (vs Rail)] - 0.2184 x [Purchase group: Spot (vs Contract)]
- Estimates: output/tables/m02_cost_model_estimates.csv
- Figures: output/figures/figm1_cost_predicted_vs_actual, figm2_cost_errors_vs_predicted

## Model 2: above the monthly median (1 = yes, 0 = no), linear probability model

- Rows used: 5,127 (left out: 1, missing above_median because cost is missing)
- R-squared: 0.3203
- Predicted probabilities: smallest -0.0365, largest 1.3291; below 0: 14 (0.3%); above 1: 92 (1.8%)
- Classified correctly at cutoff 0.5: 75.1%; always guessing the more common category: 50.1%
- Share of yes rows 0.4989 = average predicted probability 0.4989
- Equation: Predicted probability of cost above the monthly median = -1.1030 + 0.0690 x [Heat content (MMBtu/ton)] + 0.0314 x [Ash (%)] - 0.2238 x [Transport: River barge (vs Rail)] + 0.1225 x [Transport: Truck (vs Rail)] - 0.1391 x [Transport: Conveyor (vs Rail)] + 0.4564 x [Transport: Tidewater pier (vs Rail)] + 0.1580 x [Transport: Other water (vs Rail)] + 0.8277 x [Transport: Not reported (vs Rail)] - 0.1378 x [Purchase group: Spot (vs Contract)]
- Estimates: output/tables/m03_lpm_estimates.csv; 2x2 table: m03_lpm_confusion.csv
- Figure: output/figures/figm3_lpm_probability_by_actual

## Three cases (Prompt 8.4)

| Case | Heat | Ash | Transport | Purchase | Outside the data? | Predicted cost | Predicted probability |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A: Western subbituminous by rail, contract | 17.7 | 4.8 | Rail | Contract | no | $2.10 | 0.269 |
| B: Eastern bituminous by river barge, spot | 23.18 | 9.1 | River barge | Spot | no | $2.65 | 0.421 |
| C: Bituminous by truck, contract | 22.61 | 11 | Truck | Contract | no | $3.86 | 0.925 |
<!-- AUTO:END -->
