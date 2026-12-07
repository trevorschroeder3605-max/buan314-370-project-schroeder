# 09_model_candidates.R
# Part 8 (Prompt 8.1): candidate predictors for the two models, with the evidence behind each.
# FITS NOTHING. The choice of predictors is Trevor's.
#
# Numeric target:  cost_per_mmbtu (delivered cost, $ per million Btu)
# Yes/no target:   above_median (1 = cost above that month's median, 0 = otherwise)
# Moment of prediction: when the purchase is being arranged, before the invoice.
#
# Evidence: a numeric candidate gets its correlation with the target; a categorical candidate gets
# the average of the target in each category (mean cost, or share above the median) and the
# difference from the reference category. Every number comes with the rows behind it.
# Flags: (a) not known (or only approximately known) when the purchase is arranged,
#        (b) another version of the target, (c) correlated above 0.8 with another candidate.
#
# Reads:  data/processed/coal_receipts_2024.csv
# Writes: output/tables/m01_candidates_numeric.csv, m01_candidates_categorical.csv,
#         m01_candidate_pairs.csv, m01_not_allowed.csv
# Packages: base R

text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv("data/processed/coal_receipts_2024.csv",
              colClasses = setNames(rep("character", length(text_cols)), text_cols), na.strings = "")
out_dir <- "output/tables"
r2 <- function(x) round(x, 2); r3 <- function(x) round(x, 3)
show <- function(tab, title, file) {
  write.csv(tab, file.path(out_dir, file), row.names = FALSE)
  cat("\n==========", title, "==========\nSaved:", file.path(out_dir, file), "\n")
  print(tab, row.names = FALSE, right = FALSE)
}

# ---- Numeric candidates: correlation with each target ----
num <- c(heat_mmbtu_per_ton = "Heat content (MMBtu/ton)", moisture_pct = "Moisture (%)", ash_pct = "Ash (%)",
         sulfur_pct = "Sulfur (%)", quantity_tons = "Quantity (tons)", months_to_expiration = "Months to contract expiration")
known <- c(heat_mmbtu_per_ton = "Approximately: set by the contract spec or the mine's typical coal; the reported value is measured at delivery",
           moisture_pct = "Approximately: same as heat content",
           ash_pct = "Approximately: same as heat content",
           sulfur_pct = "Approximately: same as heat content",
           quantity_tons = "Yes: the planned shipment size",
           months_to_expiration = "Yes, for contracts; missing for every spot purchase")
numtab <- do.call(rbind, lapply(names(num), function(v) {
  ok1 <- !is.na(d[[v]]) & !is.na(d$cost_per_mmbtu); ok2 <- !is.na(d[[v]]) & !is.na(d$above_median)
  data.frame(Candidate = num[[v]], Variable = v, Type = "numeric",
             `Correlation with cost` = r2(cor(d[[v]][ok1], d$cost_per_mmbtu[ok1])), `Rows (cost)` = sum(ok1),
             `Correlation with above-median` = r2(cor(d[[v]][ok2], d$above_median[ok2])), `Rows (above-median)` = sum(ok2),
             `Missing rows` = sum(is.na(d[[v]])), `Known when arranging the purchase?` = known[[v]], check.names = FALSE)
}))
show(numtab, "Numeric candidates", "m01_candidates_numeric.csv")

# ---- Categorical candidates: average target by category ----
d$transport_label <- c(RR = "Rail", RV = "River barge", TR = "Truck", TC = "Conveyor", TP = "Tidewater pier",
                       WT = "Other water", `Not reported` = "Not reported")[d$transport_primary]
cats <- list(coal_type = c("Coal type", "Subbituminous", "Yes: the coal being bought"),
             transport_label = c("Primary transport mode", "Rail", "Yes: how the coal will be shipped"),
             purchase_group = c("Purchase group", "Contract", "Yes: contract or spot is the buying choice itself"))
cattab <- do.call(rbind, lapply(names(cats), function(v) {
  info <- cats[[v]]; ref <- info[2]
  g <- split(d, d[[v]])
  ref_mean <- mean(g[[ref]]$cost_per_mmbtu, na.rm = TRUE); ref_share <- mean(g[[ref]]$above_median, na.rm = TRUE)
  rows <- lapply(names(g), function(k) {
    x <- g[[k]]
    data.frame(Candidate = info[1], Variable = v, Category = k, Deliveries = sum(!is.na(x$cost_per_mmbtu)),
               `Mean cost ($/MMBtu)` = r3(mean(x$cost_per_mmbtu, na.rm = TRUE)),
               `Difference from reference ($)` = r3(mean(x$cost_per_mmbtu, na.rm = TRUE) - ref_mean),
               `Share above median` = r3(mean(x$above_median, na.rm = TRUE)),
               `Difference from reference (share)` = r3(mean(x$above_median, na.rm = TRUE) - ref_share),
               Reference = ifelse(k == ref, "reference", ""),
               `Small group` = ifelse(sum(!is.na(x$cost_per_mmbtu)) < 30, "FLAG: under 30 rows", ""),
               `Known when arranging the purchase?` = info[3], check.names = FALSE)
  })
  out <- do.call(rbind, rows); out[order(-out$Deliveries), ]
}))
show(cattab, "Categorical candidates (reference category marked in each block)", "m01_candidates_categorical.csv")

# ---- Pairs of candidates correlated above 0.8 (categories as 0/1 columns, groups of 30+ rows) ----
X <- d[names(num)]
for (v in names(cats)) for (k in setdiff(names(which(table(d[[v]]) >= 30)), cats[[v]][2]))
  X[[paste0(v, " = ", k)]] <- as.integer(d[[v]] == k)
cm <- suppressWarnings(cor(X, use = "pairwise.complete.obs"))
nm <- crossprod(!is.na(as.matrix(X)))
idx <- which(upper.tri(cm) & !is.na(cm) & abs(cm) >= 0.5, arr.ind = TRUE)
pairs <- data.frame(`Candidate 1` = rownames(cm)[idx[, 1]], `Candidate 2` = colnames(cm)[idx[, 2]],
                    Correlation = r2(cm[idx]), Rows = nm[idx], check.names = FALSE)
pairs <- pairs[order(-abs(pairs$Correlation)), ]
pairs$`Above 0.8?` <- ifelse(abs(pairs$Correlation) > 0.8, "FLAG: above 0.8", "")
show(pairs, "Candidate pairs correlated 0.5 or more (flag above 0.8)", "m01_candidate_pairs.csv")

# ---- Not allowed as predictors ----
notok <- data.frame(Variable = c("fuel_cost_cents", "above_median (in the cost model)", "cost_per_mmbtu (in the yes/no model)",
                                 "cost_over_10", "exact_copy"),
                    Reason = c("Another version of the target: cost in cents (cost x 100)",
                               "Another version of the target: built from cost",
                               "Another version of the target: above_median is built from it",
                               "Built from cost (cost above $10): another version of the target",
                               "A data-quality flag, not something a buyer knows or chooses"))
show(notok, "Not allowed as predictors", "m01_not_allowed.csv")
message("\nDone: candidate evidence saved in ", out_dir, ". Nothing was fitted.")
