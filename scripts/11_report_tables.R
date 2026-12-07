# 11_report_tables.R
# Part 10 (Prompt 10.1): build everything the LaTeX report takes from the project's output files,
# so that no number in the report is typed by hand.
#   - report/static/generated/numbers.tex : one LaTeX command per number the text may cite
#   - report/static/generated/tab_*.tex   : tables built from output/tables and the documentation
#   - report/static/generated/eq_*.tex    : the two fitted equations
#   - report/static/generated/app_*.tex   : appendix A (codebook) and B (wrangling log)
#   - report/static/figures/*.pdf         : copies of the report figures
#   - report/overleaf_upload.zip          : Prompt 10.3, only what Overleaf needs (main file at the top level)
#
# Reads:  output/tables/*.csv, output/figures/*.pdf, documentation/codebook.md, documentation/wrangling_log.md
# Writes: report/static/generated/*.tex, report/static/figures/*.pdf, report/overleaf_upload.zip
# Packages: base R

gen <- "report/static/generated"; figdir <- "report/static/figures"
dir.create(gen, recursive = TRUE, showWarnings = FALSE); dir.create(figdir, recursive = TRUE, showWarnings = FALSE)
tb <- function(f) read.csv(file.path("output/tables", f), check.names = FALSE, stringsAsFactors = FALSE)

# ---- helpers ----
esc <- function(x) {                                   # make text safe for LaTeX
  x <- as.character(x); x[is.na(x)] <- ""
  x <- gsub("\\\\", "\\\\textbackslash{}", x)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("~", "\\\\textasciitilde{}", x); x <- gsub("\\^", "\\\\textasciicircum{}", x)
  x <- gsub("<=", "$\\le$", x, fixed = TRUE); x <- gsub(">=", "$\\ge$", x, fixed = TRUE)
  x
}
num <- function(x, d = 2) { x <- as.numeric(x); formatC(round(x + sign(x) * 1e-9, d), format = "f", digits = d, big.mark = ",") }  # round half away from zero
int <- function(x) formatC(as.numeric(x), format = "d", big.mark = ",")
md_table <- function(file, after = NULL) {             # read the first markdown table in a file (after a marker)
  x <- readLines(file, warn = FALSE)
  if (!is.null(after)) x <- x[grep(after, x, fixed = TRUE)[1]:length(x)]
  i <- which(grepl("^\\|", x)); i <- i[i >= i[1] & cumsum(c(1, diff(i) != 1)) == 1]
  rows <- lapply(strsplit(sub("^\\|\\s*", "", sub("\\s*\\|\\s*$", "", x[i])), "\\s*\\|\\s*"), trimws)
  hdr <- rows[[1]]; body <- rows[-(1:2)]
  out <- as.data.frame(do.call(rbind, lapply(body, function(r) r[seq_along(hdr)])), stringsAsFactors = FALSE)
  names(out) <- hdr; out
}
write_table <- function(df, file, caption, label, align, note = NULL, size = "\\small", long = FALSE) {
  head <- paste(esc(names(df)), collapse = " & ")
  body <- apply(df, 1, function(r) paste(r, collapse = " & "))
  if (!long) {
    out <- c("\\begin{table}[htbp]", "\\centering", size, paste0("\\caption{", caption, "}"), paste0("\\label{", label, "}"),
             paste0("\\begin{tabular}{", align, "}"), "\\toprule", paste0(head, " \\\\"), "\\midrule", paste0(body, " \\\\"),
             "\\bottomrule", "\\end{tabular}",
             if (!is.null(note)) paste0("\\par\\smallskip\\parbox{0.95\\linewidth}{\\footnotesize ", note, "}"), "\\end{table}")
  } else {
    out <- c("\\begingroup", size, "\\setlength{\\tabcolsep}{3pt}", paste0("\\begin{longtable}{", align, "}"), paste0("\\caption{", caption, "}\\label{", label, "}\\\\"),
             "\\toprule", paste0(head, " \\\\"), "\\midrule", "\\endfirsthead", "\\toprule", paste0(head, " \\\\"), "\\midrule", "\\endhead",
             paste0(body, " \\\\"), "\\bottomrule",
             if (!is.null(note)) paste0("\\multicolumn{", nchar(gsub("[^lcrpX]", "", gsub("\\{[^}]*\\}", "", align))), "}{p{0.95\\linewidth}}{\\footnotesize ", note, "}\\\\"),
             "\\end{longtable}", "\\endgroup")
  }
  writeLines(out, file.path(gen, file)); cat("Wrote", file.path(gen, file), "\n")
}
src <- "Source: U.S. EIA Form EIA-923, Schedule 2, 2024 final data."

# ---- numbers the text may cite (one command each) ----
q1 <- tb("q01_distributions.csv"); cost <- q1[q1$Variable == "Delivered cost ($/MMBtu)", ]
q3 <- tb("q03_price_by_coal_type.csv"); q4 <- tb("q04_price_by_purchase_group.csv")
q5 <- tb("q05_price_by_coal_type_and_purchase_group.csv"); q6 <- tb("q06_price_by_transport_mode.csv")
q12 <- tb("q12_correlation_matrix.csv"); q12n <- tb("q12_correlation_n.csv")
f1 <- tb("m02_cost_model_fit.csv"); f2 <- tb("m03_lpm_fit.csv"); sc <- tb("m04_scenarios.csv")
fv <- function(t, m) t$Value[t$Measure == m]
wl <- md_table("documentation/wrangling_log.md")
acct <- grep("Row accounting", readLines("documentation/wrangling_log.md"), value = TRUE)
raw_rows <- as.numeric(gsub(",", "", sub(".*raw ([0-9,]+) rows.*", "\\1", acct)))
proc_rows <- as.numeric(gsub(",", "", sub(".*equals ([0-9,]+) processed.*", "\\1", acct)))
med5 <- function(ct, pg) q5$`Median cost ($/MMBtu)`[q5$`Coal type` == ct & q5$`Purchase group` == pg]
r_cost <- function(v) q12[q12$Variable == v, "Delivered cost ($/MMBtu)"]
mode_med <- function(code) q6$`Median cost ($/MMBtu)`[q6$`Primary transport mode` == code]
nums <- c(
  RowsRaw = int(raw_rows), RowsProcessed = int(proc_rows), RowsWithCost = int(cost$Count), RowsRemoved = int(raw_rows - proc_rows),
  CostMedian = num(cost$Median), CostMean = num(cost$Mean), CostQOne = num(cost$Q1), CostQThree = num(cost$Q3),
  CostMax = num(cost$Max), CostOverFive = int(cost$`Count above $5/MMBtu`), CostOverTen = int(cost$`Count above $10/MMBtu`),
  MedianBit = num(q3$`Median cost ($/MMBtu)`[q3$`Coal type` == "Bituminous"]), RowsBit = int(q3$Deliveries[q3$`Coal type` == "Bituminous"]),
  MedianSub = num(q3$`Median cost ($/MMBtu)`[q3$`Coal type` == "Subbituminous"]), RowsSub = int(q3$Deliveries[q3$`Coal type` == "Subbituminous"]),
  MedianContract = num(q4$`Median cost ($/MMBtu)`[q4$`Purchase group` == "Contract"]), RowsContract = int(q4$Deliveries[q4$`Purchase group` == "Contract"]),
  MedianSpot = num(q4$`Median cost ($/MMBtu)`[q4$`Purchase group` == "Spot"]), RowsSpot = int(q4$Deliveries[q4$`Purchase group` == "Spot"]),
  MedianBitContract = num(med5("Bituminous", "Contract")), MedianBitSpot = num(med5("Bituminous", "Spot")),
  MedianSubContract = num(med5("Subbituminous", "Contract")), MedianSubSpot = num(med5("Subbituminous", "Spot")),
  MedianRail = num(mode_med("RR")), MedianRiver = num(mode_med("RV")), MedianTruck = num(mode_med("TR")), MedianConveyor = num(mode_med("TC")),
  CorCostMoisture = num(r_cost("Moisture (%)")), CorCostHeat = num(r_cost("Heat content (MMBtu/ton)")), CorCostAsh = num(r_cost("Ash (%)")),
  CorCostSulfur = num(r_cost("Sulfur (%)")), CorCostSpot = num(r_cost("Spot purchase (1/0)")),
  CorHeatMoisture = num(q12[q12$Variable == "Heat content (MMBtu/ton)", "Moisture (%)"]),
  CostModelRows = int(fv(f1, "Rows used")), CostModelRsq = num(fv(f1, "R-squared"), 3), CostModelRMSE = num(fv(f1, "RMSE ($ per MMBtu)")),
  LpmRows = int(fv(f2, "Rows used")), LpmRsq = num(fv(f2, "R-squared"), 3),
  LpmAccuracy = num(100 * fv(f2, "Share classified correctly (cutoff 0.5)"), 1),
  LpmMajority = num(100 * fv(f2, "Share correct by always guessing the more common category"), 1),
  LpmBelowZero = int(fv(f2, "Predictions below 0 (count)")), LpmAboveOne = int(fv(f2, "Predictions above 1 (count)")),
  LpmOutsideShare = num(100 * (fv(f2, "Predictions below 0 (share)") + fv(f2, "Predictions above 1 (share)")), 1),
  LpmMin = num(fv(f2, "Smallest predicted probability"), 3), LpmMax = num(fv(f2, "Largest predicted probability"), 3),
  ScenarioACost = num(sc$`Predicted cost ($/MMBtu)`[1]), ScenarioBCost = num(sc$`Predicted cost ($/MMBtu)`[2]), ScenarioCCost = num(sc$`Predicted cost ($/MMBtu)`[3]),
  ScenarioAProb = num(sc$`Predicted probability above median`[1], 3), ScenarioBProb = num(sc$`Predicted probability above median`[2], 3),
  ScenarioCProb = num(sc$`Predicted probability above median`[3], 3))
writeLines(c("% Written by scripts/11_report_tables.R from output/tables and the wrangling log. Do not edit by hand.",
             "% Use these commands in the text instead of typing numbers, e.g. \\CostMedian.",
             paste0("\\newcommand{\\", names(nums), "}{", nums, "}")), file.path(gen, "numbers.tex"))
cat("Wrote", file.path(gen, "numbers.tex"), "with", length(nums), "numbers\n")

# ---- Table: key variables (from the codebook) ----
cb <- md_table("documentation/codebook.md")
keyv <- c("cost_per_mmbtu", "above_median", "coal_type", "heat_mmbtu_per_ton", "moisture_pct", "ash_pct", "sulfur_pct",
          "transport_primary", "purchase_group", "quantity_tons", "months_to_expiration", "month", "plant_state", "supplier")
k <- cb[match(keyv, cb$Name), ]
write_table(data.frame(Variable = paste0("\\texttt{", esc(k$Name), "}"), Meaning = esc(k$Label), Units = esc(k$Units),
                       `Values or range` = esc(k$`Observed values or range`), Missing = esc(k$Missing), check.names = FALSE),
            "tab_variables.tex", "Key variables in the processed data", "tab:variables",
            "p{0.2\\linewidth}p{0.33\\linewidth}p{0.13\\linewidth}p{0.16\\linewidth}p{0.08\\linewidth}",
            note = paste("All variables are in Appendix~\\ref{app:codebook}.", src), size = "\\footnotesize")

# ---- Table: cleaning steps (from the wrangling log) ----
write_table(data.frame(Step = wl$Step, `What changed` = esc(wl$`What changed`), `Rows before` = esc(wl$`Rows before`),
                       `Rows after` = esc(wl$`Rows after`), check.names = FALSE),
            "tab_cleaning.tex", "Cleaning steps and their effect on the row count", "tab:cleaning",
            "rp{0.62\\linewidth}rr", note = paste("Full log, with the reason for each step, in Appendix~\\ref{app:wrangling}."),
            size = "\\footnotesize")

# ---- Exploration tables ----
q3o <- q3[order(-q3$Deliveries), ]
write_table(data.frame(`Coal type` = esc(q3o$`Coal type`), Deliveries = int(q3o$Deliveries), Median = num(q3o$`Median cost ($/MMBtu)`),
                       Q1 = num(q3o$`Q1 ($/MMBtu)`), Q3 = num(q3o$`Q3 ($/MMBtu)`), Mean = num(q3o$`Mean cost ($/MMBtu)`),
                       Note = ifelse(q3o$`Small group` != "", "under 30 rows", ""), check.names = FALSE),
            "tab_coal_type.tex", "Delivered cost by coal type (\\$ per MMBtu)", "tab:coaltype", "lrrrrrl", note = src)
write_table(data.frame(`Coal type` = esc(q5$`Coal type`), `Purchase group` = esc(q5$`Purchase group`), Deliveries = int(q5$Deliveries),
                       Median = num(q5$`Median cost ($/MMBtu)`), Q1 = num(q5$`Q1 ($/MMBtu)`), Q3 = num(q5$`Q3 ($/MMBtu)`),
                       Note = ifelse(q5$`Small group` != "", "under 30 rows", ""), check.names = FALSE),
            "tab_contract_spot.tex", "Delivered cost by coal type and purchase group (\\$ per MMBtu)", "tab:contractspot", "llrrrrl",
            note = paste("Lignite and other coal had no spot deliveries.", src))
cv <- q12$Variable[-(1:2)]
write_table(data.frame(Variable = esc(cv), `With cost` = num(q12[match(cv, q12$Variable), "Delivered cost ($/MMBtu)"]),
                       `With above-median` = num(q12[match(cv, q12$Variable), "Above monthly median (1/0)"]),
                       `Rows (with cost)` = int(q12n[match(cv, q12n$Variable), "Delivered cost ($/MMBtu)"]), check.names = FALSE),
            "tab_correlations.tex", "Correlation of each numeric variable with the two targets", "tab:correlations", "lrrr",
            note = paste("Pearson correlations; each uses the rows where both variables are present. Full matrix in Figure~\\ref{fig:heatmap}.", src))

lab_mode <- c(RR = "Rail", RV = "River barge", TR = "Truck", TC = "Conveyor", TP = "Tidewater pier", WT = "Other water", `Not reported` = "Not reported")
q7 <- tb("q07_coal_type_by_transport_mode.csv")
q7 <- q7[order(match(q7$`Coal type`, c("Bituminous", "Subbituminous", "Lignite", "Other coal")), -q7$Deliveries), ]
write_table(data.frame(`Coal type` = esc(q7$`Coal type`), `Transport mode` = esc(lab_mode[q7$`Primary transport mode`]),
                       Deliveries = int(q7$Deliveries), `Share of this coal type` = paste0(num(q7$`Percent of this coal type`, 1), "\\%"),
                       Note = ifelse(q7$`Small group` != "", "under 30 rows", ""), check.names = FALSE),
            "tab_coal_by_mode.tex", "How each coal type was shipped", "tab:coalbymode", "llrrl", note = src, size = "\\footnotesize")
q11 <- tb("q11_sensitivity.csv")
d11 <- q11; d11[-1] <- lapply(q11[-1], function(v) ifelse(q11$Measure == "Rows", int(v), num(v, 3)))
names(d11) <- c("Measure", "All rows", "One copy of each exact-copy pair", "Without the 3 prices over $10", "Both removed")
d11$Measure <- esc(d11$Measure)
write_table(d11, "tab_sensitivity.tex", "Key numbers with and without the unusual rows", "tab:sensitivity",
            "p{0.3\\linewidth}rp{0.15\\linewidth}p{0.15\\linewidth}r", note = paste("Costs in \\$ per MMBtu.", src), size = "\\footnotesize")

# ---- Model tables ----
est_tab <- function(f, file, caption, label, unit) {
  e <- tb(f)
  write_table(data.frame(Term = esc(e$Term), Estimate = num(e$Estimate, 4), `Std. error` = num(e$`Std. error`, 4),
                         `Rows in category` = ifelse(is.na(e$`Rows in this category`), "", int(e$`Rows in this category`)),
                         Note = ifelse(e$`Small group` != "", "under 30 rows", ""), check.names = FALSE),
              file, caption, label, "lrrrl",
              note = paste0("Ordinary least squares on all rows with values (", int(fv(if (grepl("lpm", f)) f2 else f1, "Rows used")),
                            "). ", unit, " Reference categories: transport mode = Rail; purchase group = Contract."))
}
est_tab("m02_cost_model_estimates.csv", "tab_cost_model.tex", "Model 1: regression of delivered cost (\\$ per MMBtu)", "tab:costmodel",
        "Each estimate is in dollars per MMBtu.")
est_tab("m03_lpm_estimates.csv", "tab_lpm.tex", "Model 2: linear probability model of cost above the monthly median", "tab:lpm",
        "Each estimate is in probability units (0.03 = 3 percentage points).")
fit <- data.frame(Measure = c("Rows used", "R-squared", "Root mean squared error (\\$ per MMBtu)", "Share classified correctly (cutoff 0.5)",
                              "Share correct by always guessing the more common category", "Predicted probabilities below 0",
                              "Predicted probabilities above 1"),
                  `Model 1 (cost)` = c(int(fv(f1, "Rows used")), num(fv(f1, "R-squared"), 3), num(fv(f1, "RMSE ($ per MMBtu)")), "", "", "", ""),
                  `Model 2 (above median)` = c(int(fv(f2, "Rows used")), num(fv(f2, "R-squared"), 3), "",
                                               paste0(num(100 * fv(f2, "Share classified correctly (cutoff 0.5)"), 1), "\\%"),
                                               paste0(num(100 * fv(f2, "Share correct by always guessing the more common category"), 1), "\\%"),
                                               paste0(int(fv(f2, "Predictions below 0 (count)")), " (", num(100 * fv(f2, "Predictions below 0 (share)"), 1), "\\%)"),
                                               paste0(int(fv(f2, "Predictions above 1 (count)")), " (", num(100 * fv(f2, "Predictions above 1 (share)"), 1), "\\%)")),
                  check.names = FALSE)
write_table(fit, "tab_model_fit.tex", "How well the two models fit", "tab:fit", "lrr",
            note = "Both models are judged on the same rows they were fitted to.")
cm <- tb("m03_lpm_confusion.csv")
write_table(data.frame(Predicted = esc(cm$Predicted), `Actual: no` = int(cm$No), `Actual: yes` = int(cm$`Yes (above median)`), check.names = FALSE),
            "tab_confusion.tex", "Model 2: predicted against actual (a prediction of 0.5 or more counts as yes)", "tab:confusion", "lrr")
write_table(data.frame(Case = esc(sc$Case), Heat = num(sc$`Heat content (MMBtu/ton)`), Ash = num(sc$`Ash (%)`, 1),
                       Transport = esc(sc$`Transport mode`), Purchase = esc(sc$`Purchase group`),
                       Cost = num(sc$`Predicted cost ($/MMBtu)`),
                       `P(above)` = num(sc$`Predicted probability above median`, 3), check.names = FALSE),
            "tab_scenarios.tex", "Predictions from both models for three cases", "tab:scenarios",
            "p{0.34\\linewidth}rrllrr", note = "Heat in MMBtu per ton; ash in percent. Cost: Model 1's predicted delivered cost (\\$ per MMBtu). P(above): Model 2's predicted probability of costing more than the monthly median. Heat and ash for each case are the median of real 2024 deliveries of that kind. No case lies outside the range of the data.",
            size = "\\footnotesize")

# ---- Fitted equations ----
eq <- function(f, file, lhs) {
  e <- tb(f); b <- e$Estimate; terms <- e$Term
  nm <- sub("^Transport: ", "", sub(" \\(vs .*\\)$", "", terms)); nm <- sub("^Purchase group: ", "", nm)
  parts <- paste0(ifelse(b[-1] < 0, "-", "+"), " ", num(abs(b[-1]), 4), "\\,\\text{", esc(nm[-1]), "}")
  lines <- c(paste0("\\widehat{\\text{", lhs, "}} = ", num(b[1], 4)), parts)
  out <- c("% Written by scripts/11_report_tables.R from output/tables. Do not edit by hand.", "\\begin{align*}",
           paste0("&", lines[1], "\\\\"), paste0("&\\quad ", paste(lines[2:4], collapse = " "), "\\\\"),
           paste0("&\\quad ", paste(lines[5:7], collapse = " "), "\\\\"), paste0("&\\quad ", paste(lines[8:length(lines)], collapse = " ")),
           "\\end{align*}")
  writeLines(out, file.path(gen, file)); cat("Wrote", file.path(gen, file), "\n")
}
eq("m02_cost_model_estimates.csv", "eq_cost.tex", "Cost")
eq("m03_lpm_estimates.csv", "eq_lpm.tex", "P(above median)")

# ---- Appendices ----
write_table(data.frame(Name = paste0("\\texttt{", esc(cb$Name), "}"), Label = esc(cb$Label), Type = esc(cb$Type), Units = esc(cb$Units),
                       `Values or range` = esc(cb$`Observed values or range`), Missing = esc(cb$Missing),
                       `From (raw)` = esc(cb$`From (raw column)`), Change = esc(cb$Transformation), check.names = FALSE),
            "app_codebook.tex", "Codebook: every variable in the processed data", "tab:codebook",
            "p{0.15\\linewidth}p{0.22\\linewidth}p{0.07\\linewidth}p{0.08\\linewidth}p{0.12\\linewidth}p{0.06\\linewidth}p{0.09\\linewidth}p{0.11\\linewidth}",
            note = "Written by the project's codebook script; definitions from the EIA data dictionary (Page 7 File Layout).", size = "\\scriptsize", long = TRUE)
write_table(data.frame(Step = wl$Step, `What changed` = esc(wl$`What changed`), Why = esc(wl$Why), `Rows before` = esc(wl$`Rows before`),
                       `Rows after` = esc(wl$`Rows after`), check.names = FALSE),
            "app_wrangling.tex", "Wrangling log: every step that changed rows or columns", "tab:wrangling",
            "rp{0.42\\linewidth}p{0.3\\linewidth}rr", note = esc(sub("^\\*\\*Row accounting:\\*\\*\\s*", "Row accounting: ", acct)),
            size = "\\scriptsize", long = TRUE)

# ---- Figures: copy the PDFs the report uses ----
figs <- c("fig01_cost_distribution", "fig02_cost_vs_heat_by_coal_type", "fig05_contract_vs_spot_by_coal_type",
          "fig06_median_cost_by_transport_mode", "fig09_monthly_median_cost_by_coal_type", "fig12_correlation_heatmap",
          "figm1_cost_predicted_vs_actual", "figm2_cost_errors_vs_predicted", "figm3_lpm_probability_by_actual")
ok <- file.copy(file.path("output/figures", paste0(figs, ".pdf")), figdir, overwrite = TRUE)
cat("Copied", sum(ok), "of", length(figs), "figures into", figdir, "\n")
if (!all(ok)) stop("Missing figure PDFs: ", paste(figs[!ok], collapse = ", "))
# ---- Prompt 10.3: zip for Overleaf (LaTeX files, bibliography, figures; no data, scripts, PDF or build leftovers) ----
zip_path <- normalizePath("report", mustWork = TRUE)
zip_file <- file.path(zip_path, "overleaf_upload.zip")
if (file.exists(zip_file)) file.remove(zip_file)
old_wd <- setwd("report/static")
keep <- c("main.tex", "references.bib", list.files("sections", full.names = TRUE), list.files("generated", full.names = TRUE),
          file.path("figures", paste0(figs, ".pdf")))
utils::zip(zip_file, keep, flags = "-q")
setwd(old_wd)
cat("Wrote report/overleaf_upload.zip:", length(keep), "files,", round(file.info(zip_file)$size / 1024), "KB\n")
message("\nDone: report inputs written. Every number and table in the report comes from these files.")
