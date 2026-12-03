# 04_codebook.R
# Part 5 (Prompt 5.4): write the codebook, one row per variable in the processed data.
#
# Labels and units come from EIA's data dictionary (sheet "Page 7 File Layout",
# section "Fuel Receipts and Costs Data") or, for variables this project created,
# from documentation/cleaning_plan.md. Ranges and missing shares are COMPUTED from
# the processed file, not copied from the dictionary.
#
# Reads:  data/processed/coal_receipts_2024.csv
# Writes: documentation/codebook.md
# Packages: base R only

in_path  <- "data/processed/coal_receipts_2024.csv"
out_path <- "documentation/codebook.md"

# ID-like columns must stay text (e.g. county "005" would otherwise become 5)
text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv(in_path, colClasses = setNames(rep("character", length(text_cols)), text_cols),
              na.strings = "", stringsAsFactors = FALSE)

D7 <- "EIA dictionary (Page 7)"
CP <- "Created in this project (cleaning plan"
# name, label, type, units, raw column, transformation, source of definition, allowed values (NULL = numeric range)
meta <- list(
  list("month", "Month the fuel was received", "Whole number", "month (1-12)", "MONTH", "None", paste(D7, "\"Month\""), 1:12),
  list("plant_id", "EIA plant identification number", "Text ID", "none", "Plant Id", "Stored as text (S3)", paste(D7, "\"Plant ID\""), NA),
  list("plant_name", "Plant name", "Text", "none", "Plant Name", "None", paste(D7, "\"Plant Name\""), NA),
  list("plant_state", "State the plant is located in", "Category", "postal code", "Plant State", "None", paste(D7, "\"State\""), NA),
  list("purchase_type", "Purchase type: C = contract, NC = new contract, S = spot purchase", "Category", "none", "Purchase Type", "None", paste(D7, "\"Contract_Type\""), c("C", "NC", "S")),
  list("contract_exp_mmyy", "Date the contract expires, as reported (MMYY; 3 digits where the leading zero was dropped; \".\" = no date)", "Text", "MMYY", "Contract Expiration Date", "None: kept as reported (the cleaned date is contract_expiration)", paste(D7, "\"Contract Exp_Date\""), NA),
  list("energy_source", "Fuel code: BIT bituminous, SUB subbituminous, LIG lignite, RC refined coal, WC waste/other coal", "Category", "none", "ENERGY_SOURCE", "None", paste(D7, "\"Energy Source\""), c("ANT", "BIT", "LIG", "RC", "SC", "SUB", "WC")),
  list("mine_type", "Type of coal mine: P preparation plant, S surface, U underground, U/S or S/U both", "Category", "none", "Coalmine Type", "Missing labeled \"Not reported\" (P10)", paste(D7, "\"CoalMine_Type\""), c("P", "S", "U", "U/S", "S/U", "Not reported")),
  list("mine_state", "State (or country code) where the coal was mined", "Category", "postal or country code", "Coalmine State", "Missing labeled \"Not reported\" (P10)", paste(D7, "\"CoalMine_State\""), NA),
  list("mine_county", "County where the coal was mined (FIPS code)", "Text ID", "FIPS code", "Coalmine County", "Stored as text (S3)", paste(D7, "\"CoalMine_County\""), NA),
  list("mine_msha_id", "Mine Safety and Health Administration mine ID; NA = not available (foreign mines, docks, multiple mines)", "Text ID", "none", "Coalmine Msha Id", "Stored as text (S3)", paste(D7, "\"CoalMine_MSHA ID\""), NA),
  list("mine_name", "Name of the mine", "Text", "none", "Coalmine Name", "None", paste(D7, "\"CoalMine_Name\""), NA),
  list("supplier", "Company that sold the fuel to the plant", "Category", "none", "SUPPLIER", "Spaces trimmed/collapsed, \", \" standardized: 676 values, 125 -> 124 names (P11)", paste(D7, "\"Supplier\""), NA),
  list("quantity_tons", "Quantity of coal received", "Decimal", "tons", "QUANTITY", "None", paste(D7, "\"Quantity\" (tons for coal)"), NULL),
  list("heat_mmbtu_per_ton", "Average heat content of the fuel", "Decimal", "million Btu per ton", "Average Heat Content", "Renamed (S2)", paste(D7, "\"Average_Heat Content\""), NULL),
  list("sulfur_pct", "Average sulfur content by weight", "Decimal", "percent", "Average Sulfur Content", "Renamed (S2)", paste(D7, "\"Average_Sulfur_Content\""), NULL),
  list("ash_pct", "Average ash content by weight", "Decimal", "percent", "Average Ash Content", "Renamed (S2)", paste(D7, "\"Average_Ash_Content\""), NULL),
  list("fuel_cost_cents", "All costs to buy and deliver the fuel to the plant", "Decimal", "cents per million Btu", "FUEL_COST", "Text to number (S3); 1 value of 0 set to missing (P3)", paste(D7, "\"Fuel-Cost\""), NULL),
  list("operator_name", "Utility or company that operates the plant", "Text", "none", "Operator Name", "None", paste(D7, "\"Operator Name\""), NA),
  list("operator_id", "EIA utility identification number", "Text ID", "none", "Operator Id", "Stored as text (S3)", paste(D7, "\"Operattor ID\""), NA),
  list("reporting_frequency", "Plant's reporting frequency: M monthly, A annual", "Category", "none", "Reporting Frequency", "None", paste(D7, "\"Respondent Frequency\""), c("M", "A")),
  list("transport_primary", "Transport mode for the longest distance: RR rail, RV river, GL Great Lakes, TP tidewater piers, WT other water, TR truck, TC tramway/conveyor, SP slurry pipeline, PL pipeline", "Category", "none", "Primary Transportation Mode", "Missing labeled \"Not reported\" (P9)", paste(D7, "\"Primary/Secondary Mode of Transportation\""), c("RR", "RV", "GL", "TP", "WT", "TR", "TC", "SP", "PL", "Not reported")),
  list("transport_secondary", "Transport mode for the second-longest distance (same codes); blank if none", "Category", "none", "Secondary Transportation Mode", "None", paste(D7, "\"Primary/Secondary Mode of Transportation\""), c("RR", "RV", "GL", "TP", "WT", "TR", "TC", "SP", "PL")),
  list("moisture_pct", "Moisture content by weight", "Decimal", "percent", "Moisture Content", "Text to number (S3); 12 values of 0 set to missing (P5)", paste(D7, "\"Moisture Content\""), NULL),
  list("exact_copy", "Row matches another row in all 32 raw columns (1 = yes, 0 = no)", "0/1", "none", "all raw columns", "Created (P1)", paste0(CP, " P1)"), c(0, 1)),
  list("cost_over_10", "Cost above $10 per million Btu (1 = yes, 0 = no)", "0/1", "none", "FUEL_COST", "Created (P4)", paste0(CP, " P4)"), c(0, 1)),
  list("contract_expiration", "Contract expiration as a date (first day of the expiration month)", "Date", "date", "Contract Expiration Date", "3-digit MMYY padded to 4, then MMYY -> date (P7)", paste0(CP, " P7)"), NULL),
  list("months_to_expiration", "Months from the delivery month to the contract's expiration month; negative = contract date before delivery (80 rows, as reported)", "Whole number", "months", "Contract Expiration Date, MONTH", "Created (P7)", paste0(CP, " P7)"), NULL),
  list("purchase_group", "Contract (C + NC) or Spot (S)", "Category", "none", "Purchase Type", "Created (P8)", paste0(CP, " P8)"), c("Contract", "Spot")),
  list("coal_type", "Coal type with small groups combined: Bituminous, Subbituminous, Lignite, Other coal (RC + WC)", "Category", "none", "ENERGY_SOURCE", "Created (P13)", paste0(CP, " P13)"), c("Bituminous", "Subbituminous", "Lignite", "Other coal")),
  list("cost_per_mmbtu", "Delivered cost of the coal. NUMERIC TARGET", "Decimal", "dollars per million Btu", "FUEL_COST", "fuel_cost_cents / 100 (N1)", paste0(CP, " N1)"), NULL),
  list("above_median", "Cost above that month's median cost (1 = yes, 0 = no; equal to median = 0). YES/NO TARGET", "0/1", "none", "FUEL_COST, MONTH", "Created after all row steps (N2)", paste0(CP, " N2)"), c(0, 1)),
  list("spot", "Spot purchase (1 = yes, 0 = contract or new contract)", "0/1", "none", "Purchase Type", "Created (N3)", paste0(CP, " N3)"), c(0, 1))
)

meta_names <- sapply(meta, `[[`, 1)
missing_meta <- setdiff(names(d), meta_names)
extra_meta   <- setdiff(meta_names, names(d))
if (length(missing_meta) > 0) stop("No codebook entry for: ", paste(missing_meta, collapse = ", "))
if (length(extra_meta) > 0)   stop("Codebook entry for a column not in the data: ", paste(extra_meta, collapse = ", "))

esc <- function(x) gsub("\\|", "/", as.character(x))
rows <- character(0); outside <- character(0)
for (m in meta) {
  v <- m[[1]]; x <- d[[v]]
  miss_n <- sum(is.na(x) | x == "" | x == ".")
  miss <- miss_n / length(x)
  allowed <- m[[8]]
  if (is.null(allowed)) {
    xn <- if (v == "contract_expiration") as.Date(x) else as.numeric(x)
    rng <- if (all(is.na(xn))) "all missing" else paste(format(min(xn, na.rm = TRUE)), "to", format(max(xn, na.rm = TRUE)))
    observed <- rng
  } else if (length(allowed) == 1 && is.na(allowed)) {
    observed <- paste(length(unique(x[!is.na(x)])), "distinct values")
  } else {
    vals <- sort(unique(x[!is.na(x) & x != ""]))
    observed <- paste(vals, collapse = ", ")
    bad <- setdiff(as.character(vals), as.character(allowed))
    if (length(bad) > 0) outside <- c(outside, paste0("- ", v, ": ", paste(bad, collapse = ", ")))
  }
  rows <- c(rows, paste0("| ", v, " | ", esc(m[[2]]), " | ", m[[3]], " | ", m[[4]], " | ", esc(observed), " | ",
                         paste0(format(miss_n, big.mark = ","), " (", sprintf("%.1f%%", 100 * miss), ")"), " | ", m[[5]], " | ", esc(m[[6]]), " | ", esc(m[[7]]), " |"))
}

lines <- c("# Codebook (Prompt 5.4)", "",
  "*Written by scripts/04_codebook.R from the processed data. Do not edit by hand.*", "",
  paste0("- Data: ", in_path, ", ", format(nrow(d), big.mark = ","), " rows x ", ncol(d), " columns"),
  paste0("- Codebook rows: ", length(rows), ". Columns in the processed file: ", ncol(d),
         ifelse(length(rows) == ncol(d), " (they match).", " (THEY DO NOT MATCH).")),
  "- \"Missing\" counts blank, NA and \".\" values, shown as count (percent). \"Observed values or range\" and \"Missing\" are computed from the processed file. Definitions come from EIA's data dictionary (workbook sheet \"Page 7 File Layout\") or, for variables this project created, from documentation/cleaning_plan.md.",
  "", "| Name | Label | Type | Units | Observed values or range | Missing | From (raw column) | Transformation | Definition source |",
  "| --- | --- | --- | --- | --- | --- | --- | --- | --- |", rows, "",
  "## Observed values outside the allowed values", "",
  if (length(outside) == 0) "None: every category variable takes only its documented values." else outside)
writeLines(lines, out_path)
message("Codebook written to ", out_path, ": ", length(rows), " rows for ", ncol(d), " columns. Values outside allowed sets: ", length(outside))
