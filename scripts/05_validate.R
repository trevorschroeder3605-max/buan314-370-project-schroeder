# 05_validate.R
# Part 5 (Prompt 5.5): tests that guard the processed data.
#
# CHECKS ONLY: changes nothing. Runs every test, prints PASS/FAIL for each,
# writes the list to documentation/validation.md, and then STOPS with a clear
# message if any test failed. If a test fails, report it; never edit the test to make it pass.
#
# Reads:  data/processed/coal_receipts_2024.csv, documentation/codebook.md,
#         documentation/wrangling_log.md, data/raw/f923_2024/ (checksum only)
# Writes: documentation/validation.md
# Packages: base R only

in_path <- "data/processed/coal_receipts_2024.csv"
text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv(in_path, colClasses = setNames(rep("character", length(text_cols)), text_cols),
              na.strings = "", stringsAsFactors = FALSE)

results <- data.frame(test = character(0), result = character(0), detail = character(0))
check <- function(test, ok, detail) {
  results[nrow(results) + 1, ] <<- list(test, ifelse(isTRUE(ok), "PASS", "FAIL"), detail)
}
in_range <- function(x, lo, hi) all(is.na(x) | (x >= lo & x <= hi))
in_set   <- function(x, allowed) all(is.na(x) | x %in% allowed)

# 1. Row count equals the cleaning plan's expected count
check("Row count is 5,128", nrow(d) == 5128, paste("rows:", nrow(d)))

# 2. Identifier: the file has no single ID (cleaning plan P2, decision A), so the test is
#    that no row repeats except the 84 rows flagged as exact copies (P1).
core <- d[, setdiff(names(d), "exact_copy")]
dup  <- duplicated(core) | duplicated(core, fromLast = TRUE)
check("No repeated rows other than the 84 flagged exact copies",
      sum(dup) == 84 && all(dup == (d$exact_copy == 1)),
      paste("repeated rows:", sum(dup), "| flagged:", sum(d$exact_copy == 1)))

# 3. Numeric variables lie inside their allowed ranges (documented in documentation/codebook.md)
ranges <- list(month = c(1, 12), quantity_tons = c(1, 1e7), heat_mmbtu_per_ton = c(5, 35),
               sulfur_pct = c(0, 10), ash_pct = c(0, 60), moisture_pct = c(0.01, 70),
               fuel_cost_cents = c(0.01, 10000), cost_per_mmbtu = c(0.0001, 100),
               months_to_expiration = c(-240, 600))
for (v in names(ranges)) {
  r <- ranges[[v]]
  check(paste0(v, " within ", r[1], " to ", r[2]), in_range(d[[v]], r[1], r[2]),
        paste0("observed ", min(d[[v]], na.rm = TRUE), " to ", max(d[[v]], na.rm = TRUE)))
}

# 4. Categorical variables take only their documented values
sets <- list(
  purchase_type = c("C", "NC", "S"), purchase_group = c("Contract", "Spot"),
  energy_source = c("ANT", "BIT", "LIG", "RC", "SC", "SUB", "WC"),
  coal_type = c("Bituminous", "Subbituminous", "Lignite", "Other coal"),
  mine_type = c("P", "S", "U", "U/S", "S/U", "Not reported"),
  reporting_frequency = c("M", "A"),
  transport_primary = c("RR", "RV", "GL", "TP", "WT", "TR", "TC", "SP", "PL", "Not reported"),
  transport_secondary = c("RR", "RV", "GL", "TP", "WT", "TR", "TC", "SP", "PL"),
  above_median = c(0, 1), spot = c(0, 1), exact_copy = c(0, 1), cost_over_10 = c(0, 1))
for (v in names(sets)) {
  bad <- setdiff(unique(d[[v]][!is.na(d[[v]])]), sets[[v]])
  check(paste0(v, " takes only its documented values"), length(bad) == 0,
        if (length(bad) == 0) "ok" else paste("unexpected:", paste(bad, collapse = ", ")))
}

# 5. Targets are built as the plan says
check("cost_per_mmbtu equals fuel_cost_cents / 100",
      isTRUE(all.equal(d$cost_per_mmbtu, d$fuel_cost_cents / 100)), "N1")
check("above_median is missing only where cost is missing",
      all(is.na(d$above_median) == is.na(d$cost_per_mmbtu)),
      paste("missing above_median:", sum(is.na(d$above_median)), "| missing cost:", sum(is.na(d$cost_per_mmbtu))))
mm <- ave(d$cost_per_mmbtu, d$month, FUN = function(x) median(x, na.rm = TRUE))
check("above_median = 1 exactly when cost is above its month's median",
      all(is.na(d$cost_per_mmbtu) | d$above_median == as.integer(d$cost_per_mmbtu > mm)), "N2")
check("spot = 1 exactly for purchase type S", all(d$spot == as.integer(d$purchase_type == "S")), "N3")
check("No missing values in either target except the 1 row whose cost was 0 (P3)",
      sum(is.na(d$cost_per_mmbtu)) == 1, paste("missing:", sum(is.na(d$cost_per_mmbtu))))

# 6. Codebook has one row per column
cb <- readLines("documentation/codebook.md", warn = FALSE)
cb_names <- sub("^\\| ([a-z0-9_]+) \\|.*$", "\\1", grep("^\\| [a-z0-9_]+ \\| ", cb, value = TRUE))
check("Codebook has exactly one row per processed column",
      setequal(cb_names, names(d)) && length(cb_names) == ncol(d),
      paste("codebook rows:", length(cb_names), "| columns:", ncol(d)))

# 7. Row accounting in the wrangling log adds up
wl <- readLines("documentation/wrangling_log.md", warn = FALSE)
steps <- grep("^\\| [0-9]+ \\| ", wl, value = TRUE)
num <- function(s) as.numeric(gsub(",", "", trimws(s)))
before <- sapply(strsplit(steps, "\\|"), function(p) num(p[6]))
after  <- sapply(strsplit(steps, "\\|"), function(p) num(p[7]))
chain_ok <- length(steps) > 0 && all(before[-1] == after[-length(after)])
check("Wrangling log: each step starts where the last ended, and ends at the processed row count",
      chain_ok && after[length(after)] == nrow(d) && before[1] == 36356,
      paste0(length(steps), " steps, ", before[1], " -> ", after[length(after)]))

# 8. Raw file untouched
md5 <- unname(tools::md5sum("data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx"))
check("Raw workbook unchanged (checksum matches the provenance record)",
      md5 == "6ea34338512d56e09a30345101d27d6a", md5)

# ---- Report ----
print(results, row.names = FALSE, right = FALSE)
n_fail <- sum(results$result == "FAIL")
lines <- c("# Validation (Prompt 5.5)", "",
           "*Written by scripts/05_validate.R. Checks only; nothing was changed. Do not edit by hand.*", "",
           paste0("- Run: ", format(Sys.time(), "%Y-%m-%d %H:%M %Z")),
           paste0("- Result: ", sum(results$result == "PASS"), " passed, ", n_fail, " failed"), "",
           "| # | Test | Result | Detail |", "| --- | --- | --- | --- |",
           paste0("| ", seq_len(nrow(results)), " | ", results$test, " | ", results$result, " | ", gsub("\\|", "/", results$detail), " |"))
writeLines(lines, "documentation/validation.md")
if (n_fail > 0) stop(n_fail, " validation test(s) failed. See documentation/validation.md. Do not change a test to make it pass.")
message("All ", nrow(results), " validation tests passed. Report: documentation/validation.md")
