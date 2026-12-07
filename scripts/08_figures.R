# 08_figures.R
# Part 7 (Prompt 7.2): the six report figures, each tied to a sub-question in
# documentation/eda_plan.md and numbered to match it.
#
#   fig01  Q1  Delivered cost, stacked by coal type ...... histogram   (2 variables)
#   fig02  Q2  Cost vs heat content, a panel per coal type  scatter     (3 variables)
#   fig05  Q5  Contract vs spot inside each coal type ..... box plot    (3 variables)
#   fig06  Q6  Median cost by transport mode, by coal type  bar chart   (3 variables)
#   fig09  Q9  Monthly median cost by coal type ........... line chart  (3 variables)
#   fig12  Q12 Correlation matrix ......................... heat map    (12 variables)
#
# TITLES ARE PLACEHOLDERS: the course asks for Trevor's own finding sentence as each title.
# Until he writes them, each title is built from the numbers only (no "because", no causes).
# Replace the text in the title_* lines below with his sentences.
#
# Every figure: project style (scripts/07_style.R), codebook labels and units,
# caption with source and rows shown, PNG + PDF at 6.5 inches wide in output/figures.
# For each figure the script prints the summary table behind it and the variable mapping.
#
# Reads:  data/processed/coal_receipts_2024.csv (processed data only)
# Writes: output/figures/fig01_... to fig12_... (.png and .pdf)
# Packages: ggplot2

loading_style_only <- TRUE
source("scripts/07_style.R", local = TRUE)
rm(loading_style_only)

text_cols <- c("plant_id", "operator_id", "mine_msha_id", "mine_county", "contract_exp_mmyy")
d <- read.csv("data/processed/coal_receipts_2024.csv",
              colClasses = setNames(rep("character", length(text_cols)), text_cols),
              na.strings = "", stringsAsFactors = FALSE)
d$coal_type      <- factor(d$coal_type, levels = order_coal_type)
d$purchase_group <- factor(d$purchase_group, levels = order_purchase)
dc <- d[!is.na(d$cost_per_mmbtu), ]            # rows with a cost (5,127 of 5,128)

money <- function(x) paste0("$", formatC(x, format = "f", digits = 2))
show  <- function(title, tab, mapping) {
  cat("\n==========", title, "==========\nSummary table behind the figure:\n")
  print(tab, row.names = FALSE, right = FALSE)
  cat("\nMapping (element -> variable [type]):\n")
  print(mapping, row.names = FALSE, right = FALSE)
}
map_tab <- function(...) { x <- c(...); data.frame(Element = names(x), `Variable [type]` = unname(x), check.names = FALSE) }

# =====================================================================
# fig01 (Q1): distribution of delivered cost
# =====================================================================
q <- quantile(dc$cost_per_mmbtu, c(.25, .5, .75), names = FALSE)
n_over10 <- sum(dc$cost_per_mmbtu > 10)
tab1 <- data.frame(Deliveries = nrow(dc), Q1 = round(q[1], 2), Median = round(q[2], 2), Q3 = round(q[3], 2),
                   Mean = round(mean(dc$cost_per_mmbtu), 2), `Above $5` = sum(dc$cost_per_mmbtu > 5),
                   `Above $10 (off the chart)` = n_over10, check.names = FALSE)
title_1 <- paste0("Half of 2024 coal deliveries cost between ", money(q[1]), " and ", money(q[3]), " per MMBtu")
# Bars are stacked by coal type (Prompt 7.3 fix, 2026-12-07): the outline is still all deliveries,
# and the colors show which coal type makes up each part of it.
tab1b <- data.frame(`Coal type` = levels(dc$coal_type), Deliveries = as.vector(table(dc$coal_type)),
                    Median = round(tapply(dc$cost_per_mmbtu, dc$coal_type, median), 2), check.names = FALSE, row.names = NULL)
p1 <- ggplot(dc, aes(x = cost_per_mmbtu, fill = coal_type)) +
  geom_histogram(binwidth = 0.25, boundary = 0, colour = "white", linewidth = 0.25, position = position_stack(reverse = TRUE)) +
  geom_vline(xintercept = q[2], linetype = "dashed", colour = "#1a1a1a", linewidth = 0.5) +
  annotate("text", x = q[2] + 0.15, y = Inf, vjust = 1.6, hjust = 0, size = 3.4,
           label = paste0("Median, all deliveries: ", money(q[2]))) +
  coord_cartesian(xlim = c(0, 10)) +
  scale_fill_manual(values = pal_coal_type, name = "Coal type") +
  scale_x_continuous(breaks = 0:10, labels = function(x) paste0("$", x)) +
  scale_y_continuous(expand = expansion(mult = c(0, .05))) +
  labs(title = wrap_title(title_1), subtitle = wrap_subtitle("Number of deliveries in each $0.25 price band, stacked by coal type"),
       x = "Delivered cost (dollars per million Btu)", y = "Deliveries",
       caption = fig_caption(nrow(dc), paste0(n_over10, " deliveries above $10 are counted but sit beyond the right edge; 1 row with no cost is excluded."))) +
  theme_project()
save_fig(p1, "fig01_cost_distribution")
show("fig01 (Q1) histogram", tab1,
     map_tab(`x axis` = "Delivered cost, $/MMBtu [numeric, continuous]", `y axis` = "Count of deliveries [numeric, computed]",
             color = "Coal type [categorical, 4 groups] (stacked)", size = "none", shape = "none", panel = "none"))
print(tab1b, row.names = FALSE)

# =====================================================================
# fig02 (Q2): cost vs heat content, colored by coal type
# =====================================================================
r_heat <- cor(dc$heat_mmbtu_per_ton, dc$cost_per_mmbtu)
tab2 <- do.call(rbind, lapply(split(dc, dc$coal_type), function(x)
  data.frame(`Coal type` = as.character(x$coal_type[1]), Deliveries = nrow(x),
             `Median heat (MMBtu/ton)` = round(median(x$heat_mmbtu_per_ton), 2),
             `Median cost ($/MMBtu)` = round(median(x$cost_per_mmbtu), 2),
             `Correlation heat-cost within type` = if (nrow(x) > 2) round(cor(x$heat_mmbtu_per_ton, x$cost_per_mmbtu), 2) else NA,
             check.names = FALSE)))
tab2 <- rbind(tab2, data.frame(`Coal type` = "All", Deliveries = nrow(dc),
                               `Median heat (MMBtu/ton)` = round(median(dc$heat_mmbtu_per_ton), 2),
                               `Median cost ($/MMBtu)` = round(median(dc$cost_per_mmbtu), 2),
                               `Correlation heat-cost within type` = round(r_heat, 2), check.names = FALSE))
# One panel per coal type (Prompt 7.3 fix, 2026-12-07), so the within-type pattern is visible.
# Each panel's heading gives its own correlation and row count.
r_in <- tab2$`Correlation heat-cost within type`[match(levels(dc$coal_type), tab2$`Coal type`)]
n_in <- tab2$Deliveries[match(levels(dc$coal_type), tab2$`Coal type`)]
strip2 <- setNames(paste0(levels(dc$coal_type), "\ncorrelation ", sprintf("%.2f", r_in), ", ", n_lab(n_in),
                          ifelse(n_in < 30, " (under 30)", "")), levels(dc$coal_type))
r_main <- r_in[1:2]
title_2 <- paste0("Overall correlation of heat and cost is ", sprintf("%.2f", r_heat), "; inside bituminous it is ",
                  sprintf("%.2f", r_main[1]), " and inside subbituminous ", sprintf("%.2f", r_main[2]))
set.seed(314)                                        # draw order only; no randomness in the data shown
p2 <- ggplot(dc[sample(nrow(dc)), ], aes(x = heat_mmbtu_per_ton, y = cost_per_mmbtu, colour = coal_type)) +
  geom_point(size = 0.9, alpha = 0.4, stroke = 0) +
  facet_wrap(~ coal_type, ncol = 2, scales = "free_x", labeller = as_labeller(strip2)) +
  coord_cartesian(ylim = c(0, 10)) +
  scale_colour_manual(values = pal_coal_type, drop = FALSE, guide = "none") +
  scale_y_continuous(breaks = seq(0, 10, 2), labels = function(x) paste0("$", x)) +
  labs(title = wrap_title(title_2), subtitle = wrap_subtitle("Each dot is one delivery. Heat-content axes differ by panel so each cloud fills its panel."),
       x = "Heat content (million Btu per ton)", y = "Delivered cost ($ per million Btu)",
       caption = fig_caption(nrow(dc), paste0(n_over10, " deliveries above $10 are beyond the top edge."))) +
  theme_project() + theme(panel.spacing = unit(14, "pt"))
save_fig(p2, "fig02_cost_vs_heat_by_coal_type", height = 5.6)
show("fig02 (Q2) scatter", tab2,
     map_tab(`x axis` = "Heat content, MMBtu/ton [numeric, continuous]", `y axis` = "Delivered cost, $/MMBtu [numeric, continuous]",
             color = "Coal type [categorical, 4 groups] (same as panel)", size = "none", shape = "none", panel = "Coal type [categorical, 4 panels]"))

# =====================================================================
# fig05 (Q5): contract vs spot inside each coal type
# =====================================================================
d5 <- dc[dc$coal_type %in% c("Bituminous", "Subbituminous"), ]
d5$coal_type <- droplevels(d5$coal_type)
tab5 <- aggregate(cost_per_mmbtu ~ coal_type + purchase_group, d5, function(x)
  c(Deliveries = length(x), Q1 = round(quantile(x, .25, names = FALSE), 2), Median = round(median(x), 2),
    Q3 = round(quantile(x, .75, names = FALSE), 2)))
tab5 <- do.call(data.frame, tab5); names(tab5) <- c("Coal type", "Purchase group", "Deliveries", "Q1", "Median", "Q3")
med5 <- setNames(tab5$Median, paste(tab5$`Coal type`, tab5$`Purchase group`))
title_5 <- "Spot coal cost more than contract coal for bituminous, less for subbituminous"
sub_5 <- paste0("Median $/MMBtu, bituminous: spot ", money(med5["Bituminous Spot"]), " vs contract ", money(med5["Bituminous Contract"]),
                ". Subbituminous: spot ", money(med5["Subbituminous Spot"]), " vs contract ", money(med5["Subbituminous Contract"]), ".")
n_lab5 <- data.frame(coal_type = tab5$`Coal type`, purchase_group = tab5$`Purchase group`, label = n_lab(tab5$Deliveries))
n_off5 <- sum(d5$cost_per_mmbtu > 8)
p5 <- ggplot(d5, aes(x = coal_type, y = cost_per_mmbtu, fill = purchase_group)) +
  geom_boxplot(width = 0.62, outlier.size = 0.6, outlier.alpha = 0.35, outlier.colour = "#555555",
               colour = "#333333", linewidth = 0.35, position = position_dodge(width = 0.72)) +
  geom_text(data = n_lab5, aes(y = 0.05, label = label, group = purchase_group), position = position_dodge(width = 0.72),
            size = 3, colour = "#333333", vjust = 0) +
  coord_cartesian(ylim = c(0, 8)) +
  scale_fill_manual(values = pal_purchase, name = "Purchase group") +
  scale_y_continuous(breaks = 0:8, labels = function(x) paste0("$", x)) +
  labs(title = wrap_title(title_5), subtitle = wrap_subtitle(sub_5), x = "Coal type", y = "Delivered cost ($ per million Btu)",
       caption = fig_caption(nrow(d5), paste0("Lignite and other coal are left out: they had no spot deliveries. ",
                                              n_off5, " deliveries above $8 are beyond the top edge.\nBox = middle half of deliveries; line = median."))) +
  theme_project()
save_fig(p5, "fig05_contract_vs_spot_by_coal_type")
show("fig05 (Q5) box plot", tab5,
     map_tab(`x axis` = "Coal type [categorical, 2 of 4 groups]", `y axis` = "Delivered cost, $/MMBtu [numeric, continuous]",
             color = "Purchase group [categorical, 2 groups]", size = "none", shape = "none", panel = "none"))

# =====================================================================
# fig06 (Q6): median cost by transport mode, inside each coal type
# (Prompt 7.3 fix, 2026-12-07: modes carry different coal types, so modes are compared
#  within a coal type. Groups under 30 deliveries are left out and listed in the caption.)
# =====================================================================
tab6 <- aggregate(cost_per_mmbtu ~ coal_type + transport_primary, dc, function(x) c(Deliveries = length(x), Median = round(median(x), 3)))
tab6 <- do.call(data.frame, tab6); names(tab6) <- c("Coal type", "Code", "Deliveries", "Median")
tab6$`Transport mode` <- unname(lab_transport[tab6$Code])
tab6$Shown <- ifelse(tab6$Deliveries >= 30, "yes", "no (under 30 rows)")
tab6 <- tab6[order(tab6$`Coal type`, tab6$Median), c("Coal type", "Transport mode", "Code", "Deliveries", "Median", "Shown")]
d6 <- tab6[tab6$Shown == "yes" & tab6$`Coal type` %in% c("Bituminous", "Subbituminous"), ]
d6$`Coal type` <- droplevels(factor(d6$`Coal type`, levels = order_coal_type))
d6$`Transport mode` <- factor(d6$`Transport mode`, levels = c("Conveyor", "Rail", "River barge", "Truck"))   # same order in both panels
hidden6 <- tab6[!(paste(tab6$`Coal type`, tab6$Code) %in% paste(d6$`Coal type`, d6$Code)), ]
mm <- function(ct, mode) money(d6$Median[d6$`Coal type` == ct & d6$`Transport mode` == mode])
title_6 <- paste0("Within bituminous: rail ", mm("Bituminous", "Rail"), ", river ", mm("Bituminous", "River barge"), ", truck ",
                  mm("Bituminous", "Truck"), ". Within subbituminous: conveyor ", mm("Subbituminous", "Conveyor"),
                  ", rail ", mm("Subbituminous", "Rail"), " (median $/MMBtu)")
p6 <- ggplot(d6, aes(x = `Transport mode`, y = Median, fill = `Coal type`)) +
  geom_col(width = 0.62) +
  geom_text(aes(label = money(Median)), vjust = -0.5, size = 3.4, colour = "#1a1a1a") +
  geom_text(aes(y = 0, label = n_lab(Deliveries)), vjust = 1.6, size = 2.9, colour = "#444444") +
  facet_grid(. ~ `Coal type`, scales = "free_x", space = "free_x") +
  scale_fill_manual(values = pal_coal_type, guide = "none") +
  scale_y_continuous(labels = function(x) paste0("$", x), expand = expansion(mult = c(0.1, 0.12))) +
  labs(title = wrap_title(title_6), subtitle = wrap_subtitle("Median delivered cost by primary transport mode, inside each coal type"),
       x = "Primary transport mode (longest leg of the trip)", y = "Median delivered cost ($ per million Btu)",
       caption = fig_caption(sum(d6$Deliveries), paste0("Left out (under 30 deliveries, or lignite/other coal): ",
                             paste0(hidden6$`Coal type`, " by ", tolower(hidden6$`Transport mode`), " (", hidden6$Deliveries, ")", collapse = ", "), "."))) +
  theme_project() + theme(panel.grid.major.x = element_blank(), panel.spacing = unit(18, "pt"))
save_fig(p6, "fig06_median_cost_by_transport_mode", height = 4.9)
show("fig06 (Q6) bar chart", tab6,
     map_tab(`x axis` = "Primary transport mode [categorical, fixed order]", `y axis` = "Median delivered cost, $/MMBtu [numeric, computed]",
             color = "Coal type [categorical] (same as panel)", size = "none", shape = "none", panel = "Coal type [categorical, 2 panels]"))

# =====================================================================
# fig09 (Q9): monthly median cost by coal type
# =====================================================================
d9 <- dc[dc$coal_type %in% c("Bituminous", "Subbituminous"), ]
d9$coal_type <- droplevels(d9$coal_type)
tab9 <- aggregate(cost_per_mmbtu ~ coal_type + month, d9, function(x) c(Deliveries = length(x), Median = round(median(x), 3)))
tab9 <- do.call(data.frame, tab9); names(tab9) <- c("coal_type", "month", "Deliveries", "Median")
tab9 <- tab9[order(tab9$coal_type, tab9$month), ]
rng9 <- tapply(tab9$Median, tab9$coal_type, function(x) c(min = min(x), max = max(x)))
title_9 <- paste0("Monthly median cost moved between ", money(rng9$Bituminous["min"]), " and ", money(rng9$Bituminous["max"]),
                  " (bituminous) and ", money(rng9$Subbituminous["min"]), " and ", money(rng9$Subbituminous["max"]), " (subbituminous)")
end9 <- tab9[tab9$month == 12, ]
p9 <- ggplot(tab9, aes(x = month, y = Median, colour = coal_type)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 2.2) +
  geom_text(data = end9, aes(label = coal_type), hjust = 0, nudge_x = 0.25, size = 3.5, show.legend = FALSE) +
  scale_colour_manual(values = pal_coal_type, name = "Coal type") +
  scale_x_continuous(breaks = 1:12, labels = month.abb, expand = expansion(add = c(0.3, 2.4))) +
  scale_y_continuous(limits = c(0, NA), labels = function(x) paste0("$", formatC(x, format = "f", digits = 2)),
                     expand = expansion(mult = c(0, .08))) +
  labs(title = wrap_title(title_9), subtitle = "Median delivered cost in each month of 2024",
       x = "Month of delivery (2024)", y = "Median delivered cost ($ per million Btu)",
       caption = fig_caption(nrow(d9), paste0("Each point is the median of ", min(tab9$Deliveries), " to ", max(tab9$Deliveries),
                             " deliveries. Lignite (93) and other coal (19) are left out: under 30 deliveries a month."))) +
  theme_project() + theme(legend.position = "none")
save_fig(p9, "fig09_monthly_median_cost_by_coal_type")
names(tab9)[1:2] <- c("Coal type", "Month")
show("fig09 (Q9) line chart", tab9,
     map_tab(`x axis` = "Month [time, ordered, 12 values]", `y axis` = "Median delivered cost, $/MMBtu [numeric, computed]",
             color = "Coal type [categorical, 2 of 4 groups] (also direct labels)", size = "none", shape = "none", panel = "none"))

# =====================================================================
# fig12 (Q12): correlation heat map (report version of the Prompt 6.4 heat map)
# =====================================================================
lab12 <- c(cost_per_mmbtu = "Delivered cost ($/MMBtu)", above_median = "Above monthly median (1/0)",
           heat_mmbtu_per_ton = "Heat content (MMBtu/ton)", moisture_pct = "Moisture (%)", ash_pct = "Ash (%)",
           sulfur_pct = "Sulfur (%)", quantity_tons = "Quantity (tons)", months_to_expiration = "Months to contract expiration",
           month = "Month (1-12)", spot = "Spot purchase (1/0)", exact_copy = "Exact copy of another row (1/0)",
           cost_over_10 = "Cost over $10/MMBtu (1/0)")
v12 <- names(lab12)
m12 <- suppressWarnings(cor(d[v12], use = "pairwise.complete.obs"))  # spot x months to expiration has no variation -> NA
n12 <- crossprod(!is.na(as.matrix(d[v12])))
long <- expand.grid(row = seq_along(v12), col = seq_along(v12))
long <- long[long$row > long$col, ]                                   # lower triangle, no diagonal (always 1)
long$r <- m12[cbind(long$row, long$col)]
long$x <- factor(lab12[v12[long$col]], levels = lab12[-length(lab12)])
long$y <- factor(lab12[v12[long$row]], levels = rev(lab12[-1]))
long$label <- ifelse(is.na(long$r), "n/a", sub("^-0\\.00$", "0.00", sprintf("%.2f", long$r)))
title_12 <- paste0("Moisture (", sprintf("%.2f", m12["moisture_pct", "cost_per_mmbtu"]), ") and heat content (",
                   sprintf("%.2f", m12["heat_mmbtu_per_ton", "cost_per_mmbtu"]), ") have the strongest correlations with delivered cost")
tab12 <- data.frame(Variable = unname(lab12[-1]), `Correlation with cost` = round(m12[-1, "cost_per_mmbtu"], 2),
                    `Correlation with above-median` = round(m12[-1, "above_median"], 2),
                    `Rows used (with cost)` = n12[-1, "cost_per_mmbtu"], check.names = FALSE, row.names = NULL)
tab12 <- tab12[order(-abs(tab12$`Correlation with cost`)), ]
p12 <- ggplot(long, aes(x = x, y = y, fill = r)) +
  geom_tile(colour = "white", linewidth = 0.8) +
  geom_text(aes(label = label), size = 2.6, colour = "#1a1a1a") +
  scale_fill_gradient2(low = pal_diverging[["low"]], mid = pal_diverging[["mid"]], high = pal_diverging[["high"]],
                       midpoint = 0, limits = c(-1, 1), na.value = "#d9d9d9", name = "Correlation",
                       breaks = c(-1, -0.5, 0, 0.5, 1)) +
  scale_x_discrete(position = "bottom") +
  labs(title = wrap_text(title_12, 72), subtitle = wrap_text("Pearson correlation for every pair of numeric variables; blue = negative, red = positive", 90),
       x = NULL, y = NULL,
       caption = fig_caption(nrow(d), paste0("Each cell uses the rows where both variables are present (",
                             format(min(n12[lower.tri(n12)]), big.mark = ","), " to ", format(max(n12[lower.tri(n12)]), big.mark = ","),
                             "). n/a: every row with a contract date is a contract, so spot does not vary there."), width = 128)) +
  coord_fixed() +
  theme_project(base_size = 10) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1), panel.grid.major = element_blank(),
        legend.position = "right", legend.justification = "center",
        plot.title = element_text(face = "bold", size = rel(1.05), hjust = 0, margin = margin(b = 4)))
save_fig(p12, "fig12_correlation_heatmap", height = 6.2)
show("fig12 (Q12) heat map", tab12,
     map_tab(`x axis` = "Variable [categorical, 12 numeric variables, codebook order]", `y axis` = "Variable [same]",
             color = "Correlation [numeric, -1 to 1, diverging at 0]", size = "none", shape = "none", panel = "none"))

message("\nDone: 6 figures saved in output/figures (PNG + PDF). Titles are number-only placeholders until Trevor writes his findings.")
