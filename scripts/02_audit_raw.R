# 02_audit_raw.R
# Part 5 (Prompt 5.1): audit the raw data BEFORE touching anything.
#
# REPORT ONLY. This script fixes nothing, drops nothing and saves no data file.
# It reads the raw sheet, profiles every column, lists problems with counts and
# three example rows each, and writes the result to documentation/data_audit.md.
#
# Reads:  data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx
#         (sheet "Page 5 Fuel Receipts and Costs"; dictionary in sheet "Page 7 File Layout")
# Writes: documentation/data_audit.md
# Packages: readxl (plus base R)
# Open buan314-370-project-schroeder.Rproj first so paths are relative to the project folder.

library(readxl)

path  <- "data/raw/f923_2024/EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx"
sheet <- "Page 5 Fuel Receipts and Costs"
out   <- "documentation/data_audit.md"

raw <- read_excel(path, sheet = sheet, skip = 4, guess_max = 40000)
raw_names <- gsub("[\r\n]+", " ", names(raw))
names(raw) <- gsub("^_|_$", "", gsub("[^a-z0-9]+", "_", tolower(names(raw))))
n <- nrow(raw)

# ---------- helpers (read only) ----------
is_blank <- function(x) is.na(x) | trimws(as.character(x)) %in% c("", ".")
to_num   <- function(x) suppressWarnings(as.numeric(as.character(x)))
fmt      <- function(x, d = 2) ifelse(is.na(x), "", format(round(x, d), big.mark = ",", trim = TRUE, scientific = FALSE))
esc      <- function(x) gsub("\\|", "/", as.character(x))
pct      <- function(k, total) paste0(format(k, big.mark = ","), " (", sprintf("%.1f", 100 * k / total), "%)")

# Planned scope, used ONLY to count problems that matter to the project (not a cleaning step):
in_scope <- raw$fuel_group == "Coal" & raw$regulated == "REG"
n_scope  <- sum(in_scope)

# ---------- 1. Column profile ----------
profile_rows <- character(0)
for (j in seq_along(raw)) {
  x   <- raw[[j]]
  typ <- class(x)[1]
  miss <- sum(is_blank(x))
  dist <- length(unique(x))
  xn  <- to_num(x)
  looks_numeric <- typ == "numeric" || (sum(!is.na(xn)) > 0.5 * sum(!is_blank(x)) && !names(raw)[j] %in%
                    c("plant_id", "operator_id", "coalmine_msha_id", "coalmine_county", "contract_expiration_date"))
  if (looks_numeric) {
    stats <- paste0(fmt(min(xn, na.rm = TRUE)), " | ", fmt(median(xn, na.rm = TRUE)), " | ",
                    fmt(mean(xn, na.rm = TRUE)), " | ", fmt(max(xn, na.rm = TRUE)), " | ")
  } else {
    stats <- " |  |  |  | "
  }
  tab <- sort(table(as.character(x), useNA = "ifany"), decreasing = TRUE)
  top <- paste0(esc(names(tab)[seq_len(min(3, length(tab)))]), " (", format(as.integer(tab[seq_len(min(3, length(tab)))]), big.mark = ","), ")", collapse = "; ")
  if (looks_numeric) top <- ""
  profile_rows <- c(profile_rows, paste0("| ", esc(raw_names[j]), " | ", names(raw)[j], " | ", typ, " | ",
                                         sprintf("%.1f%%", 100 * miss / n), " | ", format(dist, big.mark = ","), " | ",
                                         stats, top, " |"))
}

# ---------- 2. Problems ----------
num_cols <- c("quantity", "average_heat_content", "average_sulfur_content", "average_ash_content",
               "average_mercury_content", "fuel_cost", "moisture_content", "chlorine_content")
show_cols <- c("plant_id", "plant_name", "month", "supplier", "purchase_type", "energy_source", "regulated")

problems <- list()
add <- function(title, flag, cols, note) {
  flag[is.na(flag)] <- FALSE
  problems[[length(problems) + 1]] <<- list(title = title, flag = flag, cols = unique(c(show_cols, cols)), note = note)
}

key <- c("plant_id", "month", "supplier", "purchase_type", "energy_source", "coalmine_msha_id",
         "contract_expiration_date", "coalmine_name")
dup_all <- duplicated(raw) | duplicated(raw, fromLast = TRUE)
dup_key <- duplicated(raw[key]) | duplicated(raw[key], fromLast = TRUE)

add("Rows that are exact copies of another row (all 32 columns identical)", dup_all, character(0),
    "Could be true repeat deliveries reported on separate lines, or double-entered rows. The file has no receipt ID to tell them apart.")
add("Rows not unique on plant + month + supplier + purchase type + fuel + mine ID + contract expiration + mine name", dup_key & !dup_all,
    c("coalmine_name", "quantity", "fuel_cost"),
    "The file has no single identifier for a row. Excludes the exact copies above.")
add("Year not 2024 or month outside 1-12 (dates outside the stated period)", !(raw$year == 2024 & raw$month %in% 1:12),
    c("year"), "Checks the period the record says the file covers.")
add("Fuel cost withheld (\".\" instead of a number)", trimws(as.character(raw$fuel_cost)) == ".", c("fuel_cost"),
    "EIA protects some cost data. Also why fuel_cost is stored as text.")
add("Fuel cost = 0", to_num(raw$fuel_cost) == 0, c("fuel_cost", "quantity"),
    "A delivered fuel with no cost is implausible.")
add("Coal fuel cost above 1,000 cents ($10.00) per MMBtu", raw$fuel_group == "Coal" & to_num(raw$fuel_cost) > 1000,
    c("fuel_cost", "quantity", "average_heat_content"), "Far above the coal median; may be a small or unusual delivery, or an entry error.")
add("Coal moisture content = 0", raw$fuel_group == "Coal" & to_num(raw$moisture_content) == 0,
    c("moisture_content", "average_heat_content"), "Coal always holds some moisture; 0 may mean not measured.")
add("Coal mercury content = 0", raw$fuel_group == "Coal" & to_num(raw$average_mercury_content) == 0,
    c("average_mercury_content"), "So common it may mean not tested rather than none. Dictionary gives no code for missing.")
add("Coal chlorine content = 0", raw$fuel_group == "Coal" & to_num(raw$chlorine_content) == 0,
    c("chlorine_content"), "Same concern as mercury.")
add("Numbers stored as text: \".\" placeholders in moisture or chlorine", trimws(as.character(raw$moisture_content)) == "." |
      trimws(as.character(raw$chlorine_content)) == ".", c("moisture_content", "chlorine_content", "fuel_group"),
    "These columns hold \".\" for non-coal fuels, so R reads the whole column as text.")
ce <- trimws(as.character(raw$contract_expiration_date))
add("Contract expiration not in MMYY form (e.g. 3 digits like \"125\" with the leading zero dropped)",
    !is_blank(ce) & nchar(ce) != 4, c("contract_expiration_date"),
    "Dictionary says format MMYY. \"125\" likely means 01/25, but that is an inference to confirm.")
add("Contract or new-contract purchase with no contract expiration date", raw$purchase_type %in% c("C", "NC") & is_blank(ce),
    c("contract_expiration_date"), "Dictionary gives an expiration date for contracts.")
add("Purchase type not in the dictionary (C, NC, S)", !raw$purchase_type %in% c("C", "NC", "S"),
    c("purchase_type"), "The dictionary lists C, NC and S only.")
add("Missing primary transportation mode", is_blank(raw$primary_transportation_mode),
    c("primary_transportation_mode"), "Transport mode is one of the planned drivers.")
add("Coal row with missing mine type or mine state", raw$fuel_group == "Coal" &
      (is_blank(raw$coalmine_type) | is_blank(raw$coalmine_state)), c("coalmine_type", "coalmine_state"),
    "Mine fields apply to coal only.")
sup_norm <- toupper(gsub("[^A-Za-z0-9]", "", raw$supplier))
variants <- tapply(raw$supplier, sup_norm, function(s) length(unique(s)))
add("Supplier name spelled more than one way (same letters, different spacing/punctuation)",
    sup_norm %in% names(variants)[variants > 1], c("supplier"), "Would split one supplier into two groups.")

heat <- to_num(raw$average_heat_content)
add("Coal heat content outside the usual range for its rank (to verify: bituminous 21-30, subbituminous 17-24, lignite 9-17 MMBtu/ton)",
    (raw$energy_source == "BIT" & (heat < 21 | heat > 30)) |
    (raw$energy_source == "SUB" & (heat < 17 | heat > 24)) |
    (raw$energy_source == "LIG" & (heat < 9 | heat > 17)),
    c("average_heat_content", "moisture_content"),
    "Ranges are general reference values, not from this file's dictionary; check against an EIA source before acting.")

# ---------- 3. Columns the dictionary does not explain ----------
# Mapping done by reading sheet "Page 7 File Layout", section "Fuel Receipts and Costs Data".
undocumented <- c(
  "Balancing Authority Code" = "Not in the Page 7 section for this sheet.",
  "Natural Gas Delivery Contract Type" = "Dictionary has one entry, \"Natural Gas Transportation Service\" (F, I); unclear which of the two natural gas columns it describes.",
  "Natural Gas Supply Contract Type" = "Same as above.",
  "Purchase Type" = "Documented under a different name: \"Contract_Type\" (C, NC, S).")

# ---------- 4. Write the markdown ----------
lines <- c(
  "# Data audit (Prompt 5.1)",
  "",
  "*Written by scripts/02_audit_raw.R. Report only: nothing was fixed, dropped or saved. Do not edit by hand.*",
  "",
  paste0("- Run: ", format(Sys.time(), "%Y-%m-%d %H:%M %Z")),
  paste0("- File: ", path, ", sheet \"", sheet, "\""),
  paste0("- Rows: ", format(n, big.mark = ","), "   Columns: ", ncol(raw)),
  paste0("- Planned scope (coal at regulated plants), used only to count problems below: ", format(n_scope, big.mark = ","), " rows"),
  "- One row should be: one fuel receipt at one plant in one month from one supplier under one purchase type. The file has no single ID column.",
  "",
  "## Column profile (all rows)",
  "",
  "Missing counts blanks and \".\" as missing. Numeric stats include columns stored as text that hold numbers.",
  "",
  "| Column (raw name) | Name in R | Stored as | Missing | Distinct | Min | Median | Mean | Max | Most common values (count) |",
  "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |",
  profile_rows,
  "",
  "## Problems found",
  "",
  "| # | Problem | Rows in whole file | Rows in planned scope | Note |",
  "| --- | --- | --- | --- | --- |"
)
for (i in seq_along(problems)) {
  p <- problems[[i]]
  lines <- c(lines, paste0("| ", i, " | ", esc(p$title), " | ", pct(sum(p$flag), n), " | ",
                           pct(sum(p$flag & in_scope), n_scope), " | ", esc(p$note), " |"))
}
lines <- c(lines, "", "## Columns the data dictionary does not explain", "",
           "| Column | Note |", "| --- | --- |",
           paste0("| ", names(undocumented), " | ", esc(undocumented), " |"),
           "", "## Three example rows per problem", "",
           "Examples come from the planned scope where it has any; otherwise from the whole file.", "")
for (i in seq_along(problems)) {
  p <- problems[[i]]
  rows <- which(p$flag & in_scope)
  if (length(rows) == 0) rows <- which(p$flag)
  lines <- c(lines, paste0("### ", i, ". ", p$title), "")
  if (length(rows) == 0) { lines <- c(lines, "No rows.", ""); next }
  ex <- as.data.frame(raw[head(rows, 3), p$cols, drop = FALSE])
  lines <- c(lines,
             paste0("| sheet row | ", paste(names(ex), collapse = " | "), " |"),
             paste0("| --- | ", paste(rep("---", ncol(ex)), collapse = " | "), " |"),
             apply(cbind(head(rows, 3) + 5, ex), 1, function(r) paste0("| ", paste(esc(trimws(r)), collapse = " | "), " |")),
             "")
}
lines <- c(lines, "\"sheet row\" is the row number in the Excel sheet (data start on row 6), so you can find each example yourself.")

writeLines(lines, out)
message("Audit written to ", out, ": ", length(problems), " problem checks, ", n, " rows profiled. Nothing was changed.")
