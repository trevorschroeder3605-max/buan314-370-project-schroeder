# 10_models.R
# Part 8 (Prompts 8.2, 8.3, 8.4): the two linear models, fitted on all rows of the processed data.
#   Model 1 (regression):        cost_per_mmbtu ~ heat content + ash + transport mode + purchase group
#   Model 2 (linear probability): above_median   ~ the same four predictors
# Predictors chosen by the assistant at Trevor's request (2026-12-07); Trevor recorded his expected
# direction for each before fitting (documentation/model_plan.md).
# Ordinary linear regression only (lm). No split, no added or dropped predictors, no transformations.
# NUMBERS ONLY: no interpretation.
#
# Reads:  data/processed/coal_receipts_2024.csv
# Writes: output/tables/m02_* (model 1), m03_* (model 2), m04_scenarios.csv
#         output/figures/figm1_*, figm2_*, figm3_* (PNG + PDF)
#         documentation/model_results.md (AUTO block: equations and fit, numbers only)
# Packages: ggplot2 (figures, through scripts/07_style.R)

loading_style_only <- TRUE
source("scripts/07_style.R", local = TRUE)
rm(loading_style_only)
out_dir <- "output/tables"

text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv("data/processed/coal_receipts_2024.csv",
              colClasses = setNames(rep("character", length(text_cols)), text_cols), na.strings = "")
# Categorical predictors: readable labels, reference category first
d$transport <- factor(unname(lab_transport[d$transport_primary]),
                      levels = c("Rail", "River barge", "Truck", "Conveyor", "Tidewater pier", "Other water", "Not reported"))
d$purchase_group <- factor(d$purchase_group, levels = c("Contract", "Spot"))
ref_note <- "Reference categories: transport mode = Rail; purchase group = Contract."

preds  <- c("heat_mmbtu_per_ton", "ash_pct", "transport", "purchase_group")
labels <- c(`(Intercept)` = "Intercept", heat_mmbtu_per_ton = "Heat content (MMBtu/ton)", ash_pct = "Ash (%)",
            `transportRiver barge` = "Transport: River barge (vs Rail)", transportTruck = "Transport: Truck (vs Rail)",
            transportConveyor = "Transport: Conveyor (vs Rail)", `transportTidewater pier` = "Transport: Tidewater pier (vs Rail)",
            `transportOther water` = "Transport: Other water (vs Rail)", `transportNot reported` = "Transport: Not reported (vs Rail)",
            purchase_groupSpot = "Purchase group: Spot (vs Contract)")
rows_in_cat <- c(`transportRiver barge` = "River barge", transportTruck = "Truck", transportConveyor = "Conveyor",
                 `transportTidewater pier` = "Tidewater pier", `transportOther water` = "Other water",
                 `transportNot reported` = "Not reported")

show <- function(tab, title, file) {
  write.csv(tab, file.path(out_dir, file), row.names = FALSE)
  cat("\n==========", title, "==========\nSaved:", file.path(out_dir, file), "\n")
  print(tab, row.names = FALSE, right = FALSE)
}
est_table <- function(fit, dat) {
  s <- summary(fit)$coefficients
  n_cat <- sapply(rownames(s), function(term) if (term %in% names(rows_in_cat)) sum(dat$transport == rows_in_cat[[term]])
                                    else if (term == "purchase_groupSpot") sum(dat$purchase_group == "Spot") else NA)
  data.frame(Term = unname(labels[rownames(s)]), Estimate = round(s[, 1], 4), `Std. error` = round(s[, 2], 4),
             `t value` = round(s[, 3], 2), `p value` = signif(s[, 4], 3), `Rows in this category` = n_cat,
             `Small group` = ifelse(!is.na(n_cat) & n_cat < 30, "FLAG: under 30 rows", ""),
             check.names = FALSE, row.names = NULL)
}
equation <- function(fit, target_label, digits = 4) {
  b <- coef(fit)
  terms <- paste0(ifelse(b[-1] < 0, " - ", " + "), formatC(abs(b[-1]), format = "f", digits = digits), " x [", labels[names(b)[-1]], "]")
  paste0(target_label, " = ", formatC(b[1], format = "f", digits = digits), paste(terms, collapse = ""))
}
step_by_step <- function(fit, row, target) {
  mm <- model.matrix(delete.response(terms(fit)), row, xlev = fit$xlevels)
  b <- coef(fit); parts <- b * mm[1, names(b)]; parts[parts == 0] <- 0
  lines <- paste0("   ", formatC(b, format = "f", digits = 4), " x ", formatC(mm[1, names(b)], format = "f", digits = 2),
                  "  = ", formatC(parts, format = "f", digits = 4), "   [", labels[names(b)], "]")
  c(lines, paste0("   Sum (prediction) = ", formatC(sum(parts), format = "f", digits = 4),
                  "   |   script's predict() = ", formatC(predict(fit, row), format = "f", digits = 4),
                  if (is.null(target)) "   |   (a scenario: no actual value)" else paste0("   |   actual = ", row[[target]])))
}

# =====================================================================
# Model 1 (Prompt 8.2): regression of delivered cost
# =====================================================================
f1 <- reformulate(preds, "cost_per_mmbtu")
d1 <- d[complete.cases(d[c("cost_per_mmbtu", preds)]), ]
m1 <- lm(f1, data = d1)
left1 <- nrow(d) - nrow(d1)
cat("\nModel 1 rows used:", nrow(d1), "of", nrow(d), "| left out:", left1,
    "(missing cost_per_mmbtu: ", sum(is.na(d$cost_per_mmbtu)), "; no predictor is missing)\n", ref_note, "\n")
t1 <- est_table(m1, d1)
show(t1, "Model 1 estimates (target: delivered cost, $ per MMBtu)", "m02_cost_model_estimates.csv")
d1$pred <- fitted(m1); d1$resid <- resid(m1)
fit1 <- data.frame(Measure = c("Rows used", "Rows left out (missing cost)", "R-squared", "RMSE ($ per MMBtu)", "Mean of target ($ per MMBtu)"),
                   Value = c(nrow(d1), left1, round(summary(m1)$r.squared, 4), round(sqrt(mean(d1$resid^2)), 4),
                             round(mean(d1$cost_per_mmbtu), 4)))
show(fit1, "Model 1 fit", "m02_cost_model_fit.csv")
eq1 <- equation(m1, "Predicted delivered cost ($/MMBtu)")
cat("\nFitted equation:\n", eq1, "\n")

# Figures for model 1
r_lim <- c(0, 10)
p_m1 <- ggplot(d1, aes(x = pred, y = cost_per_mmbtu)) +
  geom_point(size = 0.9, alpha = 0.35, colour = col_single, stroke = 0) +
  geom_abline(slope = 1, intercept = 0, colour = "#1a1a1a", linetype = "dashed", linewidth = 0.6) +
  coord_cartesian(xlim = r_lim, ylim = r_lim) +
  scale_x_continuous(labels = function(x) paste0("$", x)) + scale_y_continuous(labels = function(x) paste0("$", x)) +
  labs(title = wrap_title("Model 1: predicted against actual delivered cost"),
       subtitle = wrap_subtitle(paste0("Dashed line: prediction equals actual. R-squared ", sprintf("%.3f", summary(m1)$r.squared),
                                       "; typical error (RMSE) $", sprintf("%.2f", sqrt(mean(d1$resid^2))), " per MMBtu")),
       x = "Predicted delivered cost ($ per million Btu)", y = "Actual delivered cost ($ per million Btu)",
       caption = fig_caption(nrow(d1), paste0(sum(d1$cost_per_mmbtu > 10 | d1$pred > 10), " deliveries beyond $10 are off the chart. Fit measured on the same rows used to fit."))) +
  theme_project()
save_fig(p_m1, "figm1_cost_predicted_vs_actual", height = 5.2)
p_m2 <- ggplot(d1, aes(x = pred, y = resid)) +
  geom_hline(yintercept = 0, colour = "#1a1a1a", linetype = "dashed", linewidth = 0.6) +
  geom_point(size = 0.9, alpha = 0.35, colour = col_single, stroke = 0) +
  coord_cartesian(ylim = c(-4, 8)) +
  scale_x_continuous(labels = function(x) paste0("$", x)) + scale_y_continuous(labels = function(x) paste0("$", x)) +
  labs(title = wrap_title("Model 1: prediction errors against predicted cost"),
       subtitle = wrap_subtitle("Error = actual minus predicted. Dashed line: no error."),
       x = "Predicted delivered cost ($ per million Btu)", y = "Prediction error ($ per million Btu)",
       caption = fig_caption(nrow(d1), paste0(sum(d1$resid > 8 | d1$resid < -4), " delivery or deliveries with errors beyond -$4 or +$8 are off the chart."))) +
  theme_project()
save_fig(p_m2, "figm2_cost_errors_vs_predicted", height = 4.8)

# Verify (8.2): three rows worked out step by step
set.seed(314)
check_rows <- d1[sample(nrow(d1), 3), ]
cat("\n========== Model 1 verify: three rows worked out by hand ==========\n")
for (i in seq_len(nrow(check_rows))) {
  r <- check_rows[i, ]
  cat("\nRow: plant", r$plant_name, "| month", r$month, "| heat", r$heat_mmbtu_per_ton, "| ash", r$ash_pct,
      "| transport", as.character(r$transport), "| purchase", as.character(r$purchase_group), "\n")
  cat(step_by_step(m1, r, "cost_per_mmbtu"), sep = "\n")
}

# =====================================================================
# Model 2 (Prompt 8.3): linear probability model of above_median
# above_median: 1 = cost above that month's median, 0 = otherwise (codebook, cleaning step N2)
# =====================================================================
f2 <- reformulate(preds, "above_median")
d2 <- d[complete.cases(d[c("above_median", preds)]), ]
m2 <- lm(f2, data = d2)
left2 <- nrow(d) - nrow(d2)
t2 <- est_table(m2, d2)
show(t2, "Model 2 estimates (target: above monthly median, 1/0; slopes are in probability units)", "m03_lpm_estimates.csv")
d2$prob <- fitted(m2)
d2$pred_yes <- as.integer(d2$prob >= 0.5)
tab2x2 <- table(Predicted = ifelse(d2$pred_yes == 1, "Yes (>= 0.5)", "No (< 0.5)"),
                Actual = ifelse(d2$above_median == 1, "Yes (above median)", "No"))
cm <- as.data.frame.matrix(tab2x2); cm <- cbind(Predicted = rownames(cm), cm)
show(cm, "Model 2: predicted against actual (cutoff 0.5)", "m03_lpm_confusion.csv")
acc <- mean(d2$pred_yes == d2$above_median)
majority <- max(mean(d2$above_median), 1 - mean(d2$above_median))
fit2 <- data.frame(Measure = c("Rows used", "Rows left out (missing above_median)", "R-squared",
                               "Smallest predicted probability", "Largest predicted probability",
                               "Predictions below 0 (count)", "Predictions below 0 (share)",
                               "Predictions above 1 (count)", "Predictions above 1 (share)",
                               "Share classified correctly (cutoff 0.5)", "Share correct by always guessing the more common category",
                               "Share of yes rows in the data", "Average predicted probability"),
                   Value = c(nrow(d2), left2, round(summary(m2)$r.squared, 4), round(min(d2$prob), 4), round(max(d2$prob), 4),
                             sum(d2$prob < 0), round(mean(d2$prob < 0), 4), sum(d2$prob > 1), round(mean(d2$prob > 1), 4),
                             round(acc, 4), round(majority, 4), round(mean(d2$above_median), 4), round(mean(d2$prob), 4)))
show(fit2, "Model 2 fit", "m03_lpm_fit.csv")
eq2 <- equation(m2, "Predicted probability of cost above the monthly median")
cat("\nFitted equation:\n", eq2, "\n")
cat("\nVerify (8.3): share of yes rows", round(mean(d2$above_median), 6), "vs average predicted probability", round(mean(d2$prob), 6), "\n")

d2$actual_lab <- factor(ifelse(d2$above_median == 1, "Actual: above the monthly median (yes)", "Actual: at or below the median (no)"),
                        levels = c("Actual: at or below the median (no)", "Actual: above the monthly median (yes)"))
p_m3 <- ggplot(d2, aes(x = prob)) +
  geom_histogram(binwidth = 0.05, boundary = 0, fill = col_single, colour = "white", linewidth = 0.25) +
  geom_vline(xintercept = c(0, 1), colour = "#999999", linewidth = 0.4) +
  geom_vline(xintercept = 0.5, colour = "#1a1a1a", linetype = "dashed", linewidth = 0.5) +
  facet_wrap(~ actual_lab, ncol = 1) +
  scale_x_continuous(breaks = seq(-0.4, 1.6, 0.2)) +
  labs(title = wrap_title("Model 2: predicted probability for the actual yes rows and the actual no rows"),
       subtitle = wrap_subtitle(paste0("Dashed line: cutoff 0.5. Gray lines: 0 and 1. ", sum(d2$prob < 0), " predictions are below 0 and ",
                                       sum(d2$prob > 1), " above 1.")),
       x = "Predicted probability of cost above the monthly median", y = "Deliveries",
       caption = fig_caption(nrow(d2), "Fit measured on the same rows used to fit.")) +
  theme_project()
save_fig(p_m3, "figm3_lpm_probability_by_actual", height = 5.4)

# =====================================================================
# Prompt 8.4: three cases (proposed by the assistant; Trevor may change them)
# Heat and ash for each case are the median of real deliveries of that kind in 2024.
# =====================================================================
med_of <- function(sel, v) round(median(d1[[v]][sel]), 2)
sel_a <- d1$coal_type == "Subbituminous" & d1$transport == "Rail"
sel_b <- d1$coal_type == "Bituminous" & d1$transport == "River barge"
sel_c <- d1$coal_type == "Bituminous" & d1$transport == "Truck"
cases <- data.frame(
  Case = c("A: Western subbituminous by rail, contract", "B: Eastern bituminous by river barge, spot", "C: Bituminous by truck, contract"),
  heat_mmbtu_per_ton = c(med_of(sel_a, "heat_mmbtu_per_ton"), med_of(sel_b, "heat_mmbtu_per_ton"), med_of(sel_c, "heat_mmbtu_per_ton")),
  ash_pct = c(med_of(sel_a, "ash_pct"), med_of(sel_b, "ash_pct"), med_of(sel_c, "ash_pct")),
  transport = factor(c("Rail", "River barge", "Truck"), levels = levels(d$transport)),
  purchase_group = factor(c("Contract", "Spot", "Contract"), levels = levels(d$purchase_group)))
rng <- function(v, x) x < min(d1[[v]]) | x > max(d1[[v]])
cases$`Outside the data?` <- ifelse(rng("heat_mmbtu_per_ton", cases$heat_mmbtu_per_ton) | rng("ash_pct", cases$ash_pct),
                                    "FLAG: a predictor is outside the range in the data", "no")
cases$`Predicted cost ($/MMBtu)` <- round(predict(m1, cases), 3)
cases$`Predicted probability above median` <- round(predict(m2, cases), 3)
sc <- cases; names(sc)[2:5] <- c("Heat content (MMBtu/ton)", "Ash (%)", "Transport mode", "Purchase group")
show(sc, "Prompt 8.4: predictions for three cases", "m04_scenarios.csv")
cat("\nVerify (8.4): case A worked out from model 1\n"); cat(step_by_step(m1, cases[1, ], NULL), sep = "\n")
cat("\nCase A from model 2\n"); cat(step_by_step(m2, cases[1, ], NULL), sep = "\n")

# ---- Numbers-only record for the documentation ----
res_file <- "documentation/model_results.md"
auto <- c("<!-- AUTO:START -->", "*Written by scripts/10_models.R. Numbers only; no interpretation.*", "",
          "## Model 1: delivered cost ($ per MMBtu), ordinary linear regression", "",
          paste0("- Rows used: ", format(nrow(d1), big.mark = ","), " (left out: ", left1, ", missing cost)"),
          paste0("- ", ref_note),
          paste0("- R-squared: ", sprintf("%.4f", summary(m1)$r.squared), "; RMSE: $", sprintf("%.4f", sqrt(mean(d1$resid^2))), " per MMBtu"),
          paste0("- Equation: ", eq1), "- Estimates: output/tables/m02_cost_model_estimates.csv",
          "- Figures: output/figures/figm1_cost_predicted_vs_actual, figm2_cost_errors_vs_predicted", "",
          "## Model 2: above the monthly median (1 = yes, 0 = no), linear probability model", "",
          paste0("- Rows used: ", format(nrow(d2), big.mark = ","), " (left out: ", left2, ", missing above_median because cost is missing)"),
          paste0("- R-squared: ", sprintf("%.4f", summary(m2)$r.squared)),
          paste0("- Predicted probabilities: smallest ", sprintf("%.4f", min(d2$prob)), ", largest ", sprintf("%.4f", max(d2$prob)),
                 "; below 0: ", sum(d2$prob < 0), " (", sprintf("%.1f", 100 * mean(d2$prob < 0)), "%); above 1: ", sum(d2$prob > 1),
                 " (", sprintf("%.1f", 100 * mean(d2$prob > 1)), "%)"),
          paste0("- Classified correctly at cutoff 0.5: ", sprintf("%.1f", 100 * acc), "%; always guessing the more common category: ",
                 sprintf("%.1f", 100 * majority), "%"),
          paste0("- Share of yes rows ", sprintf("%.4f", mean(d2$above_median)), " = average predicted probability ", sprintf("%.4f", mean(d2$prob))),
          paste0("- Equation: ", eq2), "- Estimates: output/tables/m03_lpm_estimates.csv; 2x2 table: m03_lpm_confusion.csv",
          "- Figure: output/figures/figm3_lpm_probability_by_actual", "",
          "## Three cases (Prompt 8.4)", "", "| Case | Heat | Ash | Transport | Purchase | Outside the data? | Predicted cost | Predicted probability |",
          "| --- | --- | --- | --- | --- | --- | --- | --- |",
          paste0("| ", cases$Case, " | ", cases$heat_mmbtu_per_ton, " | ", cases$ash_pct, " | ", cases$transport, " | ", cases$purchase_group,
                 " | ", cases$`Outside the data?`, " | $", sprintf("%.2f", cases$`Predicted cost ($/MMBtu)`), " | ",
                 sprintf("%.3f", cases$`Predicted probability above median`), " |"),
          "<!-- AUTO:END -->")
if (file.exists(res_file)) {
  old <- readLines(res_file); s <- grep("<!-- AUTO:START -->", old, fixed = TRUE); e <- grep("<!-- AUTO:END -->", old, fixed = TRUE)
  new <- if (length(s) == 1 && length(e) == 1) c(old[seq_len(s - 1)], auto, if (e < length(old)) old[(e + 1):length(old)]) else c(old, "", auto)
} else new <- c("# Model results (Part 8)", "", auto)
writeLines(new, res_file)
message("\nDone: both models fitted; tables in output/tables (m02-m04), figures figm1-figm3, numbers in ", res_file, ". No interpretation.")
