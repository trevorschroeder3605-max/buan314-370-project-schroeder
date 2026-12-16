# 12_page_data.R
# Part 11 (Prompt 11.1): builds, from the processed data, exactly the data each view of the
# interactive report needs, and writes them into the marked data block inside docs/index.html,
# so the page is rebuilt whenever the data change. Nothing in the page's data is typed by hand.
#
# Views (documentation/interactive_plan.md):
#   fig01 histogram bands x coal type      fig02 one dot per delivery (interactive)
#   fig05 box-plot numbers                  fig06 median by transport mode
#   fig09 monthly medians (interactive)     fig12 correlation cells with rows used (interactive)
#   figm1/figm2 model 1 predictions         figm3 model 2 probability bands
#   explorer: bands and summaries for every coal type x purchase group choice
#   tables: coal type, contract/spot, model estimates, fit, confusion, cases (from output/tables)
#
# Reads:  data/processed/coal_receipts_2024.csv; output/tables/q03_..., q05_..., m02_..., m03_..., m04_...;
#         output/style/colors.json; docs/index.html (the page itself)
# Writes: docs/index.html (the PAGE-DATA block only); documentation/wrangling_log.md (the PAGEDATA block only)
# Packages: jsonlite

library(jsonlite)

text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv("data/processed/coal_receipts_2024.csv",
              colClasses = setNames(rep("character", length(text_cols)), text_cols),
              na.strings = "", stringsAsFactors = FALSE)
colors <- fromJSON("output/style/colors.json")
order_coal <- colors$order$coal_type
order_pg   <- colors$order$purchase_group
lab_transport <- unlist(colors$transport_labels)
d$transport <- unname(lab_transport[d$transport_primary])
dc <- d[!is.na(d$cost_per_mmbtu), ]
r3 <- function(x) round(x, 3)
q  <- function(x, p) unname(quantile(x, p, names = FALSE))
pd <- list()

# ---- meta -------------------------------------------------------------------------------
pd$meta <- list(rows = nrow(d), rows_cost = nrow(dc), built = format(Sys.Date()),
                source = "U.S. EIA Form EIA-923, Schedule 2, 2024 final data; coal deliveries to regulated utility plants.",
                colors = colors)

# ---- fig01: $0.25 bands from $0 to $10, deliveries per coal type ---------------------------
breaks <- seq(0, 10, 0.25)
band_counts <- function(x) as.integer(table(cut(x[x <= 10], breaks, right = FALSE, include.lowest = TRUE)))
pd$fig01 <- list(breaks = breaks,
                 counts = setNames(lapply(order_coal, function(ct) band_counts(dc$cost_per_mmbtu[dc$coal_type == ct])), order_coal),
                 over10 = sum(dc$cost_per_mmbtu > 10),
                 q1 = r3(q(dc$cost_per_mmbtu, .25)), median = r3(median(dc$cost_per_mmbtu)), q3 = r3(q(dc$cost_per_mmbtu, .75)),
                 n = nrow(dc))

# ---- fig02: one dot per delivery (codebook labels only; plants and suppliers are businesses) ------
plants <- sort(unique(dc$plant_name)); sups <- sort(unique(dc$supplier))
pd$fig02 <- list(
  plants = plants, suppliers = sups,
  heat = r3(dc$heat_mmbtu_per_ton), cost = r3(dc$cost_per_mmbtu),
  coal = match(dc$coal_type, order_coal) - 1L, pg = match(dc$purchase_group, order_pg) - 1L,
  plant = match(dc$plant_name, plants) - 1L, state = dc$plant_state, supplier = match(dc$supplier, sups) - 1L,
  month = dc$month, tons = dc$quantity_tons,
  r_all = round(cor(dc$heat_mmbtu_per_ton, dc$cost_per_mmbtu), 2),
  r_in = setNames(lapply(order_coal, function(ct) { x <- dc[dc$coal_type == ct, ]; round(cor(x$heat_mmbtu_per_ton, x$cost_per_mmbtu), 2) }), order_coal),
  n_in = setNames(lapply(order_coal, function(ct) sum(dc$coal_type == ct)), order_coal))

# ---- fig05: box-plot numbers (same rule as ggplot: whiskers reach the last value within 1.5 x IQR) ----
box <- function(x) {
  q1 <- q(x, .25); q3 <- q(x, .75); iqr <- q3 - q1
  inside <- x[x >= q1 - 1.5 * iqr & x <= q3 + 1.5 * iqr]
  out <- x[x < q1 - 1.5 * iqr | x > q3 + 1.5 * iqr]
  list(n = length(x), q1 = r3(q1), median = r3(median(x)), q3 = r3(q3), lo = r3(min(inside)), hi = r3(max(inside)),
       out = r3(sort(out[out <= 8])), out_off = sum(out > 8))
}
pd$fig05 <- lapply(setNames(order_coal[1:2], order_coal[1:2]), function(ct)
  lapply(setNames(order_pg, order_pg), function(pg) box(dc$cost_per_mmbtu[dc$coal_type == ct & dc$purchase_group == pg])))

# ---- fig06: median by transport mode within coal type --------------------------------------
t6 <- aggregate(cost_per_mmbtu ~ coal_type + transport, dc, function(x) c(n = length(x), median = median(x)))
t6 <- do.call(data.frame, t6); names(t6) <- c("coal_type", "mode", "n", "median")
t6$median <- r3(t6$median)
t6$shown <- t6$n >= 30 & t6$coal_type %in% order_coal[1:2]
pd$fig06 <- t6[order(match(t6$coal_type, order_coal), t6$median), ]

# ---- fig09: monthly median by coal type ------------------------------------------------------
t9 <- aggregate(cost_per_mmbtu ~ coal_type + month, dc[dc$coal_type %in% order_coal[1:2], ],
                function(x) c(n = length(x), median = median(x)))
t9 <- do.call(data.frame, t9); names(t9) <- c("coal_type", "month", "n", "median")
t9$median <- r3(t9$median)
pd$fig09 <- t9[order(match(t9$coal_type, order_coal), t9$month), ]

# ---- fig12: correlation matrix, lower triangle, with the rows behind each cell ----------------
lab12 <- c(cost_per_mmbtu = "Delivered cost ($/MMBtu)", above_median = "Above monthly median (1/0)",
           heat_mmbtu_per_ton = "Heat content (MMBtu/ton)", moisture_pct = "Moisture (%)", ash_pct = "Ash (%)",
           sulfur_pct = "Sulfur (%)", quantity_tons = "Quantity (tons)", months_to_expiration = "Months to contract expiration",
           month = "Month (1-12)", spot = "Spot purchase (1/0)", exact_copy = "Exact copy of another row (1/0)",
           cost_over_10 = "Cost over $10/MMBtu (1/0)")
v12 <- names(lab12)
m12 <- suppressWarnings(cor(d[v12], use = "pairwise.complete.obs"))
n12 <- crossprod(!is.na(as.matrix(d[v12])))
cells <- expand.grid(row = seq_along(v12), col = seq_along(v12)); cells <- cells[cells$row > cells$col, ]
pd$fig12 <- list(labels = unname(lab12),
                 cells = data.frame(row = cells$row - 1L, col = cells$col - 1L,
                                    r = round(m12[cbind(cells$row, cells$col)], 3), n = n12[cbind(cells$row, cells$col)]))

# ---- models (same formulas as scripts/10_models.R) ---------------------------------------------
dm <- d
dm$transport <- factor(dm$transport, levels = c("Rail", "River barge", "Truck", "Conveyor", "Tidewater pier", "Other water", "Not reported"))
dm$purchase_group <- factor(dm$purchase_group, levels = order_pg)
preds <- c("heat_mmbtu_per_ton", "ash_pct", "transport", "purchase_group")
d1 <- dm[complete.cases(dm[c("cost_per_mmbtu", preds)]), ]
m1 <- lm(reformulate(preds, "cost_per_mmbtu"), data = d1)
d2 <- dm[complete.cases(dm[c("above_median", preds)]), ]
m2 <- lm(reformulate(preds, "above_median"), data = d2)
prob <- fitted(m2)
pb <- seq(-0.4, 1.6, 0.05)
pband <- function(p) as.integer(table(cut(p, pb, right = FALSE)))
pd$models <- list(
  m1 = list(pred = r3(fitted(m1)), actual = r3(d1$cost_per_mmbtu), r2 = round(summary(m1)$r.squared, 4),
            rmse = round(sqrt(mean(resid(m1)^2)), 4), n = nrow(d1)),
  m2 = list(breaks = pb, yes = pband(prob[d2$above_median == 1]), no = pband(prob[d2$above_median == 0]),
            below0 = sum(prob < 0), above1 = sum(prob > 1), n = nrow(d2)))

# ---- explorer: every coal type x purchase group choice -----------------------------------------
summ <- function(x) if (nrow(x) == 0) list(n = 0) else list(
  n = nrow(x), median = r3(median(x$cost_per_mmbtu)), q1 = r3(q(x$cost_per_mmbtu, .25)), q3 = r3(q(x$cost_per_mmbtu, .75)),
  mean = r3(mean(x$cost_per_mmbtu)), over10 = sum(x$cost_per_mmbtu > 10),
  counts = setNames(lapply(order_coal, function(ct) band_counts(x$cost_per_mmbtu[x$coal_type == ct])), order_coal),
  modes = { m <- aggregate(cost_per_mmbtu ~ transport, x, function(v) c(n = length(v), median = median(v)))
            m <- do.call(data.frame, m); names(m) <- c("mode", "n", "median"); m$median <- r3(m$median); m[order(-m$n), ] })
ex <- list()
for (ct in c("All", order_coal)) for (pg in c("All", order_pg)) {
  x <- dc
  if (ct != "All") x <- x[x$coal_type == ct, ]
  if (pg != "All") x <- x[x$purchase_group == pg, ]
  ex[[paste(ct, pg, sep = "|")]] <- summ(x)
}
pd$explorer <- ex

# ---- tables already written by scripts 06 and 10 --------------------------------------------
rd <- function(f) read.csv(file.path("output/tables", f), check.names = FALSE, stringsAsFactors = FALSE)
pd$tables <- list(coal_type = rd("q03_price_by_coal_type.csv"), contract_spot = rd("q05_price_by_coal_type_and_purchase_group.csv"),
                  m1 = rd("m02_cost_model_estimates.csv"), m1_fit = rd("m02_cost_model_fit.csv"),
                  m2 = rd("m03_lpm_estimates.csv"), m2_fit = rd("m03_lpm_fit.csv"),
                  confusion = rd("m03_lpm_confusion.csv"), scenarios = rd("m04_scenarios.csv"))

# ---- write into the page --------------------------------------------------------------------
json <- as.character(toJSON(pd, dataframe = "columns", auto_unbox = TRUE, digits = NA, na = "null"))
json <- gsub("</", "<\\/", json, fixed = TRUE)
page <- readLines("docs/index.html", warn = FALSE, encoding = "UTF-8")
a <- grep("PAGE-DATA:START", page, fixed = TRUE); b <- grep("PAGE-DATA:END", page, fixed = TRUE)
stopifnot(length(a) == 1, length(b) == 1, b > a)
page <- c(page[1:a], paste0('<script id="page-data" type="application/json">', json, "</script>"), page[b:length(page)])
writeLines(page, "docs/index.html", useBytes = TRUE)

# ---- report (Verify 11.1) -------------------------------------------------------------------
recs <- c(fig01 = length(breaks) - 1, fig02 = nrow(dc), fig05 = 4, fig06 = nrow(pd$fig06), fig09 = nrow(pd$fig09),
          fig12 = nrow(pd$fig12$cells), figm1_m2 = nrow(d1), figm3 = length(pb) - 1, explorer = length(ex))
cat("docs/index.html:", round(file.size("docs/index.html") / 1024), "KB; page data", round(nchar(json) / 1024), "KB\n")
print(data.frame(View = names(recs), Records = recs), row.names = FALSE)
t3 <- pd$tables$coal_type
cat("\nVerify: median cost, all deliveries: page", pd$fig01$median, "| output/tables/q01:",
    rd("q01_distributions.csv")[1, ][[grep("edian", names(rd("q01_distributions.csv")))[1]]], "\n")
cat("Verify: explorer Bituminous|All median", ex[["Bituminous|All"]]$median, "and n", ex[["Bituminous|All"]]$n,
    "| q03:", t3[t3[[1]] == "Bituminous", "Median cost ($/MMBtu)"], t3[t3[[1]] == "Bituminous", "Deliveries"], "\n")

# ---- wrangling log note (Prompt 11.1 constraint: record summaries and rounding) -------------------
wl <- readLines("documentation/wrangling_log.md", warn = FALSE)
note <- c("<!-- PAGEDATA:START -->", "*Written by scripts/12_page_data.R. Do not edit by hand.*", "",
          "**Page data for the interactive report (docs/index.html).** No rows are removed from the processed file. The page holds:",
          paste0("- fig02, figm1, figm2: one value per delivery with a cost (", format(nrow(dc), big.mark = ","), " rows), rounded to 3 decimals. The 1 row with no cost is left out, as in the static figures."),
          "- fig01 and the explorer: counts per $0.25 band from $0 to $10; deliveries above $10 are counted separately, not drawn.",
          "- fig05, fig06, fig09, fig12, figm3: summaries only (box-plot numbers, medians, correlations with their row counts, probability bands of 0.05), rounded to 3 decimals.",
          "- Plant and supplier names are businesses, not people; no identifiers of people are included.",
          "<!-- PAGEDATA:END -->")
s <- grep("PAGEDATA:START", wl, fixed = TRUE); e <- grep("PAGEDATA:END", wl, fixed = TRUE)
wl <- if (length(s) == 1 && length(e) == 1) c(wl[seq_len(s - 1)], note, wl[-seq_len(e)]) else c(wl, "", note)
writeLines(wl, "documentation/wrangling_log.md")
