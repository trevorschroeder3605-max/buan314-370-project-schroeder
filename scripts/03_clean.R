# 03_clean.R
# Part 5 (Prompt 5.3): carry out the APPROVED cleaning plan, and nothing else.
#
# Plan and decisions: documentation/cleaning_plan.md (decided 2026-12-02).
# After each step it reports rows before and after, and checks the count the plan predicted.
# If any step affects a different number of rows or values than predicted, it STOPS and says so.
#
# Reads:  data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx (sheet "Page 5 Fuel Receipts and Costs")
# Writes: data/processed/coal_receipts_2024.csv
#         documentation/wrangling_log.md (the AUTO block: one row per step)
# Packages: readxl (plus base R)
# Open buan314-370-project-schroeder.Rproj first so paths are relative to the project folder.

library(readxl)

raw_path  <- "data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx"
out_path  <- "data/processed/coal_receipts_2024.csv"
log_path  <- "documentation/wrangling_log.md"
script    <- "scripts/03_clean.R"
today     <- format(Sys.Date(), "%Y-%m-%d")

# trim_ws = FALSE: read text exactly as stored. By default readxl silently trims leading/trailing spaces,
# which would be an unlogged change (it trimmed 1 supplier name, " RAP CONSULTING LLC.", before step P11).
d <- read_excel(raw_path, sheet = "Page 5 Fuel Receipts and Costs", skip = 4, guess_max = 40000, trim_ws = FALSE)
names(d) <- gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", tolower(names(d))))
to_num <- function(x) suppressWarnings(as.numeric(as.character(x)))

log_rows <- character(0)
step_no  <- 0
log_step <- function(plan_id, what, why, before, after) {
  step_no <<- step_no + 1
  log_rows <<- c(log_rows, paste0("| ", step_no, " | ", today, " | ", plan_id, ": ", what, " | ", why, " | ",
                                  format(before, big.mark = ","), " | ", format(after, big.mark = ","), " | ",
                                  script, " | Yes (", plan_id, ") |"))
  message(sprintf("Step %d (%s): rows %s -> %s. %s", step_no, plan_id, before, after, what))
}
expect <- function(plan_id, label, got, want) {
  if (!identical(as.numeric(got), as.numeric(want))) {
    stop(sprintf("%s: %s is %s but the plan predicted %s. Stopping so Trevor can decide.", plan_id, label, got, want))
  }
}

n0 <- nrow(d)
expect("Raw", "rows in the raw sheet", n0, 36356)

# ---- S1: keep coal rows at regulated plants ----
d <- d[d$fuel_group == "Coal" & d$regulated == "REG", ]
expect("S1", "rows kept", nrow(d), 5128)
log_step("S1", "Kept coal rows at regulated utility plants (fuel_group = Coal, regulated = REG)",
         "Matches the decision-maker; non-regulated coal rows have no cost", n0, nrow(d))

# ---- P1 (flag, computed now on all 32 original columns, before anything changes) ----
dup <- duplicated(d) | duplicated(d, fromLast = TRUE)
expect("P1", "rows that are exact copies", sum(dup), 84)
d$exact_copy <- as.integer(dup)
log_step("P1", "Added flag exact_copy = 1 for 84 rows that match another row in all 32 columns (no rows removed)",
         "No evidence they are errors; Part 6 checks whether they move results", nrow(d), nrow(d))

# ---- S4 + P6: drop columns ----
drop_cols <- c("year", "fuel_group", "regulated", "natural_gas_supply_contract_type",
               "natural_gas_delivery_contract_type", "balancing_authority_code",
               "average_mercury_content", "chlorine_content")
expect("S4/P6", "columns to drop found", sum(drop_cols %in% names(d)), 8)
d <- d[, setdiff(names(d), drop_cols)]
log_step("S4, P6", paste("Dropped 8 columns:", paste(drop_cols, collapse = ", ")),
         "Constant, empty or undocumented after S1 (S4); mercury and chlorine mostly not measured and not in the question (P6)",
         nrow(d), nrow(d))

# ---- S2: rename ----
new_names <- c(
  contract_expiration_date = "contract_exp_mmyy", coalmine_type = "mine_type", coalmine_state = "mine_state",
  coalmine_county = "mine_county", coalmine_msha_id = "mine_msha_id", coalmine_name = "mine_name",
  quantity = "quantity_tons", average_heat_content = "heat_mmbtu_per_ton", average_sulfur_content = "sulfur_pct",
  average_ash_content = "ash_pct", fuel_cost = "fuel_cost_cents", primary_transportation_mode = "transport_primary",
  secondary_transportation_mode = "transport_secondary", moisture_content = "moisture_pct")
expect("S2", "columns to rename found", sum(names(new_names) %in% names(d)), length(new_names))
names(d)[match(names(new_names), names(d))] <- unname(new_names)
log_step("S2", "Renamed 14 columns to clear names (e.g. average_heat_content -> heat_mmbtu_per_ton, fuel_cost -> fuel_cost_cents)",
         "Readable names; the codebook keeps each raw name", nrow(d), nrow(d))

# ---- S3: set types ----
d$fuel_cost_cents <- to_num(d$fuel_cost_cents)
d$moisture_pct    <- to_num(d$moisture_pct)
expect("S3", "cost values that failed to convert", sum(is.na(d$fuel_cost_cents)), 0)
expect("S3", "moisture values that failed to convert", sum(is.na(d$moisture_pct)), 0)
for (v in c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")) {
  d[[v]] <- ifelse(is.na(d[[v]]), NA, as.character(d[[v]]))
}
log_step("S3", "Converted fuel_cost_cents and moisture_pct from text to numbers; stored plant_id, operator_id, mine_msha_id, mine_county and contract_exp_mmyy as text",
         "Numbers stored as text can't be averaged; IDs are labels, not quantities", nrow(d), nrow(d))

# ---- P3: cost = 0 -> missing (row kept) ----
k <- sum(d$fuel_cost_cents == 0, na.rm = TRUE)
expect("P3", "rows with cost = 0", k, 1)
d$fuel_cost_cents[d$fuel_cost_cents == 0] <- NA
log_step("P3", "Set fuel cost to missing in 1 row where it was 0 (row kept)",
         "A delivered fuel with no cost is implausible; course rule: keep the row, mark the value missing", nrow(d), nrow(d))

# ---- P4: flag cost over $10/MMBtu ----
d$cost_over_10 <- as.integer(!is.na(d$fuel_cost_cents) & d$fuel_cost_cents > 1000)
expect("P4", "rows over 1,000 cents per MMBtu", sum(d$cost_over_10), 3)
log_step("P4", "Added flag cost_over_10 = 1 for 3 rows above $10 per MMBtu (values kept)",
         "May be real; Part 6 checks whether they move results", nrow(d), nrow(d))

# ---- P5: moisture = 0 -> missing ----
k <- sum(d$moisture_pct == 0, na.rm = TRUE)
expect("P5", "rows with moisture = 0", k, 12)
d$moisture_pct[d$moisture_pct == 0] <- NA
log_step("P5", "Set moisture to missing in 12 rows where it was 0 (rows kept)",
         "Coal always holds some moisture; a false 0 would distort the strongest driver", nrow(d), nrow(d))

# ---- P7: contract expiration -> real date and months_to_expiration ----
ce <- trimws(d$contract_exp_mmyy)
ce[ce %in% c(".", "")] <- NA
expect("P7", "3-digit dates to pad", sum(nchar(ce) == 3, na.rm = TRUE), 574)
ce[!is.na(ce) & nchar(ce) == 3] <- paste0("0", ce[!is.na(ce) & nchar(ce) == 3])
mm <- suppressWarnings(as.integer(substr(ce, 1, 2)))
yy <- suppressWarnings(as.integer(substr(ce, 3, 4)))
ok <- !is.na(mm) & !is.na(yy) & mm >= 1 & mm <= 12
expect("P7", "dates that parsed", sum(ok), 4619)
d$contract_expiration  <- as.Date(ifelse(ok, sprintf("20%02d-%02d-01", yy, mm), NA))
d$months_to_expiration <- ifelse(ok, (2000 + yy) * 12 + mm - (2024 * 12 + d$month), NA)
expect("P7", "contract rows with no date", sum(d$purchase_type %in% c("C", "NC") & !ok), 4)
neg <- sum(d$months_to_expiration < 0, na.rm = TRUE)
log_step("P7", sprintf("Padded 574 three-digit MMYY dates, built contract_expiration (date) and months_to_expiration; %d rows have no date (spot purchases and 4 undated contracts) and %d rows show a negative value (contract date before the delivery month), left as reported",
                       sum(!ok), neg),
         "Months left on the contract is known when buying, so it is a fair driver", nrow(d), nrow(d))

# ---- P8: purchase group ----
d$purchase_group <- ifelse(d$purchase_type %in% c("C", "NC"), "Contract", ifelse(d$purchase_type == "S", "Spot", NA))
expect("P8", "rows with no purchase group", sum(is.na(d$purchase_group)), 0)
log_step("P8", "Added purchase_group: Contract (C + NC, 4,623 rows) or Spot (S, 505 rows); purchase_type kept",
         "New contract is a contract; 50 rows is too few for its own group", nrow(d), nrow(d))

# ---- P9 / P10: label missing categories ----
k9 <- sum(is.na(d$transport_primary)); expect("P9", "missing transport mode", k9, 11)
d$transport_primary[is.na(d$transport_primary)] <- "Not reported"
log_step("P9", "Labeled 11 missing primary transport modes \"Not reported\" (rows kept)",
         "Keeps the rows and shows the gap in charts", nrow(d), nrow(d))
k10a <- sum(is.na(d$mine_type));  expect("P10", "missing mine type", k10a, 24)
k10b <- sum(is.na(d$mine_state)); expect("P10", "missing mine state", k10b, 18)
d$mine_type[is.na(d$mine_type)]   <- "Not reported"
d$mine_state[is.na(d$mine_state)] <- "Not reported"
log_step("P10", "Labeled 24 missing mine types and 18 missing mine states \"Not reported\" (rows kept)",
         "Same reason as P9", nrow(d), nrow(d))

# ---- P11: tidy supplier names ----
old <- d$supplier
d$supplier <- gsub("\\s*,\\s*", ", ", gsub("\\s+", " ", trimws(d$supplier)))
expect("P11", "supplier values changed", sum(old != d$supplier), 676)
expect("P11", "distinct suppliers after", length(unique(d$supplier)), 124)
log_step("P11", "Trimmed and collapsed spaces and standardized \", \" in supplier names: 676 values changed, 125 -> 124 names",
         "One supplier spelled two ways would count as two", nrow(d), nrow(d))

# ---- P13: coal type with small groups combined ----
d$coal_type <- ifelse(d$energy_source %in% c("RC", "WC"), "Other coal",
               ifelse(d$energy_source == "BIT", "Bituminous",
               ifelse(d$energy_source == "SUB", "Subbituminous",
               ifelse(d$energy_source == "LIG", "Lignite", NA))))
expect("P13", "rows grouped as Other coal", sum(d$coal_type == "Other coal"), 19)
expect("P13", "rows with no coal type", sum(is.na(d$coal_type)), 0)
log_step("P13", "Added coal_type: Bituminous, Subbituminous, Lignite, Other coal (refined + waste coal, 19 rows); energy_source kept",
         "Groups under 30 rows give unreliable averages", nrow(d), nrow(d))

# ---- N1-N3: targets and 0/1 variables ----
d$cost_per_mmbtu <- d$fuel_cost_cents / 100
month_median <- ave(d$cost_per_mmbtu, d$month, FUN = function(x) median(x, na.rm = TRUE))
d$above_median <- ifelse(is.na(d$cost_per_mmbtu), NA, as.integer(d$cost_per_mmbtu > month_median))
d$spot <- as.integer(d$purchase_type == "S")
expect("N2", "rows above their month's median", sum(d$above_median, na.rm = TRUE), 2558)
log_step("N1-N3", "Added cost_per_mmbtu (dollars), above_median (1 = above that month's median, 2,558 rows; 0 = 2,569; missing = 1) and spot (1 = spot purchase)",
         "Numeric target, yes/no target, and purchase type as 0/1 for the correlation matrix", nrow(d), nrow(d))

# ---- Save ----
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
write.csv(d, out_path, row.names = FALSE, na = "")
message("Saved ", out_path, ": ", nrow(d), " rows x ", ncol(d), " columns")

# ---- Wrangling log (AUTO block) ----
lg <- readLines(log_path, warn = FALSE)
s <- grep("<!-- AUTO:START -->", lg, fixed = TRUE); e <- grep("<!-- AUTO:END -->", lg, fixed = TRUE)
if (length(s) != 1 || length(e) != 1) stop("AUTO markers not found in ", log_path)
block <- c("<!-- AUTO:START -->",
           "*Written by scripts/03_clean.R. Do not edit by hand.*", "",
           "| Step | Date | What changed | Why | Rows before | Rows after | Script | Approved by Trevor |",
           "| --- | --- | --- | --- | --- | --- | --- | --- |",
           log_rows, "",
           paste0("**Row accounting:** raw ", format(n0, big.mark = ","), " rows, minus ",
                  format(n0 - nrow(d), big.mark = ","), " removed at step 1 (S1), equals ",
                  format(nrow(d), big.mark = ","), " processed rows. No other step removed rows."),
           paste0("**Processed file:** ", out_path, ", ", format(nrow(d), big.mark = ","), " rows x ", ncol(d), " columns."),
           "<!-- AUTO:END -->")
after <- if (e < length(lg)) lg[(e + 1):length(lg)] else character(0)
writeLines(c(lg[seq_len(s - 1)], block, after), log_path)
message("Wrangling log updated: ", step_no, " steps. Row accounting: ", n0, " - ", n0 - nrow(d), " = ", nrow(d))
