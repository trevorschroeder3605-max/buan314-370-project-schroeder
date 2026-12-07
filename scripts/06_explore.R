# 06_explore.R
# Part 6 (Prompt 6.2): compute the summary table that answers each sub-question
# in documentation/eda_plan.md, and save it in output/tables under a name that
# starts with the sub-question number (q01_..., q02_..., ...).
#
# NUMBERS ONLY: no interpretation. The one chart is the Prompt 6.4 correlation heat map. Every mean, median and percent
# comes with the count behind it; any group with fewer than 30 rows is flagged.
# Column headings use the codebook labels.
#
# Reads:  data/processed/coal_receipts_2024.csv; data/raw/f923_2024/ (Prompt 6.4 check only)
# Writes: output/tables/q01_... to q12_... (.csv); output/figures/q12_correlation_heatmap.png (Prompt 6.4)
# Packages: base R; readxl for the Prompt 6.4 check against the raw file

in_path <- "data/processed/coal_receipts_2024.csv"
out_dir <- "output/tables"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv(in_path, colClasses = setNames(rep("character", length(text_cols)), text_cols),
              na.strings = "", stringsAsFactors = FALSE)

# Codebook labels used as headings
lab <- c(cost_per_mmbtu = "Delivered cost ($/MMBtu)", heat_mmbtu_per_ton = "Heat content (MMBtu/ton)",
         moisture_pct = "Moisture (%)", ash_pct = "Ash (%)", sulfur_pct = "Sulfur (%)",
         quantity_tons = "Quantity (tons)", months_to_expiration = "Months to contract expiration",
         above_median = "Above monthly median (1/0)", spot = "Spot purchase (1/0)",
         coal_type = "Coal type", purchase_group = "Purchase group", transport_primary = "Primary transport mode",
         supplier = "Supplier", month = "Month", plant_state = "Plant state")

r3 <- function(x) round(x, 3)
flag <- function(n) ifelse(n < 30, "FLAG: under 30 rows", "")
save_table <- function(tab, name, title) {
  write.csv(tab, file.path(out_dir, paste0(name, ".csv")), row.names = FALSE)
  cat("\n==========", title, "==========\n")
  cat("Saved:", file.path(out_dir, paste0(name, ".csv")), "\n")
  print(tab, row.names = FALSE, right = FALSE)
}
num_summary <- function(x) {
  y <- x[!is.na(x)]
  c(Count = length(y), Missing = sum(is.na(x)), Min = r3(min(y)), Q1 = r3(quantile(y, .25, names = FALSE)),
    Median = r3(median(y)), Mean = r3(mean(y)), Q3 = r3(quantile(y, .75, names = FALSE)),
    Max = r3(max(y)), SD = r3(sd(y)))
}
# Cost summary for every combination of the grouping variables
group_cost <- function(dat, by_vars, min_rows = 0) {
  key <- do.call(paste, c(lapply(dat[by_vars], as.character), sep = "\r"))
  idx <- split(seq_len(nrow(dat)), key)
  rows <- lapply(names(idx), function(k) {
    x <- dat$cost_per_mmbtu[idx[[k]]]; x <- x[!is.na(x)]
    g <- as.data.frame(as.list(setNames(strsplit(k, "\r", fixed = TRUE)[[1]], unname(lab[by_vars]))),
                       stringsAsFactors = FALSE, check.names = FALSE)
    cbind(g, data.frame(Deliveries = length(x),
                        `Median cost ($/MMBtu)` = r3(median(x)), `Mean cost ($/MMBtu)` = r3(mean(x)),
                        `Q1 ($/MMBtu)` = r3(quantile(x, .25, names = FALSE)), `Q3 ($/MMBtu)` = r3(quantile(x, .75, names = FALSE)),
                        `IQR ($/MMBtu)` = r3(IQR(x)), `SD ($/MMBtu)` = r3(sd(x)),
                        `Small group` = flag(length(x)), check.names = FALSE))
  })
  out <- do.call(rbind, rows)
  out[out$Deliveries >= min_rows, ]
}

# ---- Q1: distributions ----
q1 <- do.call(rbind, lapply(c("cost_per_mmbtu", "heat_mmbtu_per_ton", "moisture_pct", "ash_pct", "sulfur_pct"),
                            function(v) data.frame(Variable = lab[[v]], t(num_summary(d[[v]])), check.names = FALSE)))
q1$`Count above $5/MMBtu` <- c(sum(d$cost_per_mmbtu > 5, na.rm = TRUE), rep(NA, 4))
q1$`Count above $10/MMBtu` <- c(sum(d$cost_per_mmbtu > 10, na.rm = TRUE), rep(NA, 4))
save_table(q1, "q01_distributions", "Q1. Price and the four quality measures: distributions")

# ---- Q2: price by fifths of each quality measure, and correlations ----
fifths <- function(x) { r <- rank(x, ties.method = "first", na.last = "keep"); ceiling(5 * r / sum(!is.na(x))) }
q2 <- do.call(rbind, lapply(c("heat_mmbtu_per_ton", "moisture_pct", "ash_pct", "sulfur_pct"), function(v) {
  f <- fifths(d[[v]]); ok <- !is.na(f) & !is.na(d$cost_per_mmbtu)
  do.call(rbind, lapply(1:5, function(k) {
    s <- ok & f == k
    data.frame(`Quality measure` = lab[[v]], Fifth = k, `Lowest value` = r3(min(d[[v]][s])), `Highest value` = r3(max(d[[v]][s])),
               Deliveries = sum(s), `Median cost ($/MMBtu)` = r3(median(d$cost_per_mmbtu[s])),
               `Mean cost ($/MMBtu)` = r3(mean(d$cost_per_mmbtu[s])), check.names = FALSE)
  }))
}))
save_table(q2, "q02_price_by_quality_fifths", "Q2. Price within each fifth of each quality measure")
q2c <- do.call(rbind, lapply(c("heat_mmbtu_per_ton", "moisture_pct", "ash_pct", "sulfur_pct"), function(v) {
  ok <- !is.na(d[[v]]) & !is.na(d$cost_per_mmbtu)
  data.frame(`Quality measure` = lab[[v]], `Correlation with delivered cost` = r3(cor(d[[v]][ok], d$cost_per_mmbtu[ok])),
             `Rows used` = sum(ok), check.names = FALSE)
}))
save_table(q2c, "q02_correlations", "Q2. Correlation of each quality measure with delivered cost")

# ---- Q3: by coal type ----
q3 <- group_cost(d, "coal_type"); q3 <- q3[order(-q3$`Median cost ($/MMBtu)`), ]
save_table(q3, "q03_price_by_coal_type", "Q3. Price by coal type")

# ---- Q4: contract vs spot ----
q4 <- group_cost(d, "purchase_group")
sp <- q4[q4$`Purchase group` == "Spot", ]; ct <- q4[q4$`Purchase group` == "Contract", ]
gap <- q4[1, ]
gap[1, ] <- NA
gap$`Purchase group` <- "Spot minus Contract (difference)"
for (col in c("Median cost ($/MMBtu)", "Mean cost ($/MMBtu)", "IQR ($/MMBtu)", "SD ($/MMBtu)")) gap[[col]] <- r3(sp[[col]] - ct[[col]])
gap$`Small group` <- ""
q4 <- rbind(q4, gap)
save_table(q4, "q04_price_by_purchase_group", "Q4. Contract vs. spot")

# ---- Q5: coal type x purchase group ----
q5 <- group_cost(d, c("coal_type", "purchase_group"))
q5 <- q5[order(q5$`Coal type`, q5$`Purchase group`), ]
save_table(q5, "q05_price_by_coal_type_and_purchase_group", "Q5. Contract vs. spot within each coal type")

# ---- Q6: transport mode ----
q6 <- group_cost(d, "transport_primary"); q6 <- q6[order(q6$`Median cost ($/MMBtu)`), ]
save_table(q6, "q06_price_by_transport_mode", "Q6. Price by primary transport mode")

# ---- Q7: coal type x transport mode (counts and row percents) ----
tab <- table(d$coal_type, d$transport_primary)
q7 <- data.frame(`Coal type` = rep(rownames(tab), ncol(tab)), `Primary transport mode` = rep(colnames(tab), each = nrow(tab)),
                 Deliveries = as.vector(tab), `Percent of this coal type` = round(100 * as.vector(prop.table(tab, 1)), 1),
                 `Coal type total` = rep(as.vector(rowSums(tab)), ncol(tab)), check.names = FALSE)
q7 <- q7[q7$Deliveries > 0, ]; q7 <- q7[order(q7$`Coal type`, -q7$Deliveries), ]
q7$`Small group` <- flag(q7$Deliveries)
save_table(q7, "q07_coal_type_by_transport_mode", "Q7. Which coal types travel by which mode")

# ---- Q8: suppliers with at least 30 deliveries ----
q8 <- group_cost(d, "supplier", min_rows = 30)
main <- tapply(d$coal_type, d$supplier, function(x) names(sort(table(x), decreasing = TRUE))[1])
share <- tapply(d$coal_type, d$supplier, function(x) round(100 * max(table(x)) / length(x), 1))
q8$`Main coal type` <- main[q8$Supplier]; q8$`Percent of deliveries in main coal type` <- share[q8$Supplier]
q8 <- q8[order(-q8$`Median cost ($/MMBtu)`), ]
save_table(q8, "q08_price_by_supplier", paste0("Q8. Suppliers with 30+ deliveries (", nrow(q8), " of ",
                                                length(unique(d$supplier)), " suppliers; ", sum(q8$Deliveries), " deliveries)"))

# ---- Q9: by month, overall and by coal type ----
q9a <- group_cost(d, "month"); q9a <- cbind(`Coal type` = "All coal", q9a)
q9b <- group_cost(d, c("coal_type", "month"))
q9 <- rbind(q9a[, names(q9b)], q9b); q9$Month <- as.integer(q9$Month)
q9 <- q9[order(q9$`Coal type`, q9$Month), ]
save_table(q9, "q09_price_by_month", "Q9. Price by month, overall and by coal type")

# ---- Q10: by plant state ----
q10 <- group_cost(d, "plant_state"); q10 <- q10[order(-q10$`Median cost ($/MMBtu)`), ]
save_table(q10, "q10_price_by_state", "Q10. Price by plant state")

# ---- Q11: do unusual values change the answers? ----
extra_copy <- duplicated(d[, setdiff(names(d), "exact_copy")])   # second copy of each identical pair
scen <- list(`All rows` = rep(TRUE, nrow(d)),
             `One copy of each exact-copy pair` = !extra_copy,
             `Without the 3 prices over $10` = d$cost_over_10 == 0,
             `Both removed` = !extra_copy & d$cost_over_10 == 0)
metric <- function(s) {
  x <- d[s, ]; c0 <- x$cost_per_mmbtu
  c(`Rows` = nrow(x), `Median cost` = r3(median(c0, na.rm = TRUE)), `Mean cost` = r3(mean(c0, na.rm = TRUE)),
    `Median, Bituminous` = r3(median(c0[x$coal_type == "Bituminous"], na.rm = TRUE)),
    `Median, Subbituminous` = r3(median(c0[x$coal_type == "Subbituminous"], na.rm = TRUE)),
    `Median, Contract` = r3(median(c0[x$purchase_group == "Contract"], na.rm = TRUE)),
    `Median, Spot` = r3(median(c0[x$purchase_group == "Spot"], na.rm = TRUE)),
    `Mean, Contract` = r3(mean(c0[x$purchase_group == "Contract"], na.rm = TRUE)),
    `Mean, Spot` = r3(mean(c0[x$purchase_group == "Spot"], na.rm = TRUE)),
    `Correlation: cost vs heat` = r3(cor(c0, x$heat_mmbtu_per_ton, use = "complete.obs")),
    `Correlation: cost vs moisture` = r3(cor(c0, x$moisture_pct, use = "complete.obs")))
}
q11 <- data.frame(Measure = names(metric(scen[[1]])), sapply(scen, metric), check.names = FALSE, row.names = NULL)
save_table(q11, "q11_sensitivity", "Q11. Key numbers with and without unusual rows (costs in $/MMBtu)")

# ---- Q12 / Prompt 6.4: correlation matrix of every numeric variable ----
# Every numeric column in the processed file, including both 0/1 variables used as
# targets or levers (above_median, spot) and the two 0/1 flags (exact_copy, cost_over_10).
# Left out: fuel_cost_cents (it is cost_per_mmbtu x 100, so its correlation with cost is
# exactly 1 and every other value would repeat the cost row). ID columns are stored as text.
lab12 <- c(lab, month = "Month (1-12)", exact_copy = "Exact copy of another row (1/0)",
           cost_over_10 = "Cost over $10/MMBtu (1/0)")
vars <- c("cost_per_mmbtu", "above_median", "heat_mmbtu_per_ton", "moisture_pct", "ash_pct", "sulfur_pct",
          "quantity_tons", "months_to_expiration", "month", "spot", "exact_copy", "cost_over_10")
m <- suppressWarnings(cor(d[vars], use = "pairwise.complete.obs"))  # one pair has no variation: see note
nmat <- crossprod(!is.na(as.matrix(d[vars])))
dimnames(m) <- dimnames(nmat) <- list(unname(lab12[vars]), unname(lab12[vars]))
q12 <- data.frame(Variable = rownames(m), round(m, 2), check.names = FALSE, row.names = NULL)
save_table(q12, "q12_correlation_matrix", "Q12. Correlation matrix (pairwise rows; see q12_correlation_n.csv)")
write.csv(data.frame(Variable = rownames(nmat), nmat, check.names = FALSE), file.path(out_dir, "q12_correlation_n.csv"), row.names = FALSE)
n_all  <- sum(complete.cases(d[vars]))
n_pair <- range(nmat[upper.tri(nmat)])
cat("\nRows used: each cell uses the rows where both variables are present (",
    format(n_pair[1], big.mark = ","), " to ", format(n_pair[2], big.mark = ","), " rows; ",
    format(n_all, big.mark = ","), " rows have all ", length(vars), " variables).\n", sep = "")
na_pairs <- which(upper.tri(m) & is.na(m), arr.ind = TRUE)
if (nrow(na_pairs) > 0) cat("Not computable (one variable has a single value in the shared rows):",
                            paste(rownames(m)[na_pairs[, 1]], "x", colnames(m)[na_pairs[, 2]], collapse = "; "), "\n")

pairs <- which(upper.tri(m) & !is.na(m) & abs(m) >= 0.2, arr.ind = TRUE)
q12p <- data.frame(`Variable 1` = rownames(m)[pairs[, 1]], `Variable 2` = colnames(m)[pairs[, 2]],
                   Correlation = round(m[pairs], 2), `Rows used` = nmat[pairs], check.names = FALSE)
q12p <- q12p[order(-abs(q12p$Correlation)), ]
save_table(q12p, "q12_pairs_at_least_0.2", "Q12. Pairs with |correlation| >= 0.2, strongest first")

# Heat map (base R). Color scale centered on zero: blue = negative, gray = 0, red = positive.
fig_dir <- "output/figures"
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
fig_path <- file.path(fig_dir, "q12_correlation_heatmap.png")
k <- length(vars)
pal <- colorRampPalette(c("#257de0", "#efefef", "#ec4647"))(201)          # -1 ... 0 ... +1
png(fig_path, width = 2400, height = 2100, res = 220)
par(mar = c(14, 14, 5, 2))
img <- t(m[k:1, ])                                                        # first variable on top row
image(1:k, 1:k, img, col = pal, zlim = c(-1, 1), axes = FALSE, xlab = "", ylab = "")
na_cell <- which(is.na(img), arr.ind = TRUE)
if (nrow(na_cell) > 0) rect(na_cell[, 1] - .5, na_cell[, 2] - .5, na_cell[, 1] + .5, na_cell[, 2] + .5,
                            col = "#d9d9d9", border = NA)
abline(h = 0:k + .5, v = 0:k + .5, col = "white", lwd = 2)
txt <- ifelse(is.na(img), "n/a", formatC(round(img, 2) + 0, format = "f", digits = 2))
txt <- sub("^-0\\.00$", "0.00", txt)                                   # no "-0.00"
text(rep(1:k, k), rep(1:k, each = k), txt, cex = 0.75, col = "#1a1a1a")
axis(1, at = 1:k, labels = colnames(m), las = 2, tick = FALSE, cex.axis = 0.8)
axis(2, at = 1:k, labels = rev(rownames(m)), las = 1, tick = FALSE, cex.axis = 0.8)
title(main = "Correlation matrix of every numeric variable, coal deliveries 2024", cex.main = 1.05, line = 2.6)
mtext(paste0("Pearson correlation. Each cell uses rows where both variables are present (",
             format(n_pair[1], big.mark = ","), "-", format(n_pair[2], big.mark = ","),
             " of 5,128). Blue = negative, gray = 0, red = positive. n/a = not computable."),
      side = 3, line = 0.8, cex = 0.7)
dev.off()
cat("Saved:", fig_path, "\n")

# ---- Prompt 6.4 verify: compare with the Prompt 2.3 screen (raw file, before cleaning) ----
# Rebuilds the Part 2 screen numbers in memory, exactly as scratch/part2_viability_screen.R did:
# coal rows at regulated plants, cost = FUEL_COST / 100 (a cost of 0 kept), moisture 0 kept,
# above_median from those costs. Nothing is saved except the comparison table.
library(readxl)
raw <- read_excel("data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx",
                  sheet = "Page 5 Fuel Receipts and Costs", skip = 4, guess_max = 40000)
names(raw) <- gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", tolower(names(raw))))
raw <- raw[raw$fuel_group == "Coal" & raw$regulated == "REG", ]
num <- function(x) suppressWarnings(as.numeric(x))
s23 <- data.frame(cost_per_mmbtu = num(raw$fuel_cost) / 100, quantity_tons = num(raw$quantity),
                  heat_mmbtu_per_ton = num(raw$average_heat_content), sulfur_pct = num(raw$average_sulfur_content),
                  ash_pct = num(raw$average_ash_content), moisture_pct = num(raw$moisture_content),
                  spot = as.integer(raw$purchase_type == "S"), month = raw$month)
med <- ave(s23$cost_per_mmbtu, s23$month, FUN = function(x) median(x, na.rm = TRUE))
s23$above_median <- as.integer(s23$cost_per_mmbtu > med)
common <- c("cost_per_mmbtu", "above_median", "heat_mmbtu_per_ton", "moisture_pct", "ash_pct", "sulfur_pct",
            "quantity_tons", "spot")
m_before <- cor(s23[common], use = "pairwise.complete.obs")
m_after  <- suppressWarnings(cor(d[common], use = "pairwise.complete.obs"))
up <- which(upper.tri(m_after), arr.ind = TRUE)
cmp <- data.frame(`Variable 1` = unname(lab12[common])[up[, 1]], `Variable 2` = unname(lab12[common])[up[, 2]],
                  `Prompt 2.3 (raw)` = round(m_before[up], 3), `Prompt 6.4 (cleaned)` = round(m_after[up], 3),
                  Change = round(m_after[up] - m_before[up], 3), check.names = FALSE)
cmp <- cmp[order(-abs(cmp$Change)), ]
cmp$`Changed by more than 0.05` <- ifelse(abs(cmp$Change) > 0.05, "YES", "no")
save_table(cmp, "q12_change_since_prompt_2.3",
           "Prompt 6.4 verify: correlations before cleaning (Prompt 2.3) vs after, largest change first")
cat("Pairs that changed by more than 0.05:", sum(abs(cmp$Change) > 0.05), "of", nrow(cmp), "\n")

message("\nDone: tables for all 12 sub-questions saved in ", out_dir, ". One chart (Q12 heat map) in output/figures. No interpretation.")
