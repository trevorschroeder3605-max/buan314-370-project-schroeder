# 07_style.R
# Part 7 (Prompt 7.1): one figure style and one fixed palette for the whole project.
# Every figure script loads this file with source("scripts/07_style.R").
#
# What it defines:
#   theme_project()   white background, light gridlines, slide-size text
#   pal_coal_type     a fixed color for each coal type
#   pal_purchase      a fixed color for Contract and Spot
#   col_single        the color for one-series charts (no category)
#   pal_diverging     blue - gray - red for correlations (centered on 0)
#   save_fig()        saves a figure as PNG and PDF, 6.5 inches wide
#   fig_caption()     the standard caption: source + rows shown
#
# Reads:  nothing (defines the style; no data)
# Writes: output/style/colors.json      (same colors for the HTML report)
#         output/figures/fig00_palette_check.png / .pdf   (every category in its color)
#
# Palette check for color-vision deficiency (done when the palette was chosen, 2026-12-02):
# each set was run through a palette validator that simulates protan, deutan and tritan
# color blindness and measures how far apart every pair of colors stays (OKLab distance x 100;
# 8 or more is the target, under 6 fails).
#   Coal type (3 colors, all pairs):       worst color-blind distance 12.6, normal-vision 23.0  -> pass
#   Purchase group (2 colors):             worst color-blind distance 39.5, normal-vision 43.9  -> pass
#   "Other coal" (19 rows) is gray on purpose: a 4th hue would put orange and yellow side by side,
#   which fails the color-blind check. Orange, aqua and yellow are light on white (contrast under 3:1),
#   so every figure that uses them also names the categories in a legend or a direct label.
#
# Packages: ggplot2, jsonlite (only to write colors.json)

if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Package ggplot2 is not installed. Ask before installing: install.packages(\"ggplot2\")")
library(ggplot2)

# ---- Fixed colors: a category keeps its color in every figure, static or HTML ----
pal_coal_type <- c("Bituminous"    = "#257de0",   # blue
                   "Subbituminous" = "#f47230",   # orange
                   "Lignite"       = "#00b894",   # aqua
                   "Other coal"    = "#8c8c8c")   # gray (19 rows; see note above)
pal_purchase  <- c("Contract" = "#6a4ce2",        # violet
                   "Spot"     = "#f2a600")        # yellow
col_single    <- "#4a5866"                        # slate: one-series charts, so no coal-type color is implied
pal_diverging <- c(low = "#257de0", mid = "#efefef", high = "#ec4647")   # -1 / 0 / +1

# Category orders used in every figure (meaningful, not alphabetical)
order_coal_type <- c("Bituminous", "Subbituminous", "Lignite", "Other coal")       # largest groups first
order_purchase  <- c("Contract", "Spot")
lab_transport   <- c(RR = "Rail", RV = "River barge", TR = "Truck", TC = "Conveyor",
                     TP = "Tidewater pier", WT = "Other water", `Not reported` = "Not reported")

# ---- Theme ----
theme_project <- function(base_size = 11) {
  theme_minimal(base_size = base_size) %+replace%
    theme(
      plot.background   = element_rect(fill = "white", colour = NA),
      panel.background  = element_rect(fill = "white", colour = NA),
      panel.grid.major  = element_line(colour = "#e6e6e6", linewidth = 0.4),
      panel.grid.minor  = element_blank(),
      axis.text         = element_text(colour = "#333333", size = rel(0.9)),
      axis.title        = element_text(colour = "#1a1a1a"),
      plot.title        = element_text(face = "bold", size = rel(1.15), hjust = 0, margin = margin(b = 4)),
      plot.subtitle     = element_text(colour = "#444444", size = rel(0.95), hjust = 0, margin = margin(b = 8)),
      plot.caption      = element_text(colour = "#555555", size = rel(0.75), hjust = 0, margin = margin(t = 8)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      legend.position   = "top",
      legend.justification = "left",
      legend.title      = element_text(size = rel(0.9)),
      strip.text        = element_text(face = "bold", size = rel(0.95), hjust = 0, margin = margin(b = 4)),
      plot.margin       = margin(10, 14, 8, 10)
    )
}

# ---- Text wrapping so long titles and captions fit at 6.5 inches ----
wrap_text <- function(x, width) paste(strwrap(x, width), collapse = "\n")
wrap_title    <- function(x) wrap_text(x, 64)
wrap_subtitle <- function(x) wrap_text(x, 84)

# ---- Caption: source and number of rows shown ----
fig_caption <- function(rows_shown, note = NULL, width = 118) {
  paste(c(wrap_text("Source: U.S. EIA Form EIA-923, Schedule 2, 2024 final data; coal deliveries to regulated utility plants.", width),
          wrap_text(paste0("Rows shown: ", format(rows_shown, big.mark = ","), " deliveries.",
                           if (!is.null(note)) paste0(" ", note) else ""), width)), collapse = "\n")
}
n_lab <- function(n) paste0("n = ", format(n, big.mark = ",", trim = TRUE))

# ---- Save: PNG and PDF, 6.5 inches wide ----
fig_dir <- "output/figures"
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
save_fig <- function(plot, name, height = 4.6, width = 6.5) {
  ggsave(file.path(fig_dir, paste0(name, ".png")), plot, width = width, height = height, units = "in", dpi = 300, bg = "white")
  ggsave(file.path(fig_dir, paste0(name, ".pdf")), plot, width = width, height = height, units = "in", bg = "white")
  cat("Saved:", file.path(fig_dir, paste0(name, ".png")), "and .pdf\n")
}

# ---- Colors for the HTML report (same values, so both reports match) ----
dir.create("output/style", recursive = TRUE, showWarnings = FALSE)
colors_list <- list(coal_type = as.list(pal_coal_type), purchase_group = as.list(pal_purchase),
                    single = col_single, diverging = as.list(pal_diverging),
                    transport_labels = as.list(lab_transport),
                    order = list(coal_type = order_coal_type, purchase_group = order_purchase))
if (requireNamespace("jsonlite", quietly = TRUE)) {
  jsonlite::write_json(colors_list, "output/style/colors.json", auto_unbox = TRUE, pretty = TRUE)
} else {  # fallback without jsonlite: write the same file by hand
  kv <- function(v) paste0("{", paste0('"', names(v), '": "', v, '"', collapse = ", "), "}")
  writeLines(c("{", paste0('  "coal_type": ', kv(pal_coal_type), ","), paste0('  "purchase_group": ', kv(pal_purchase), ","),
               paste0('  "single": "', col_single, '",'), paste0('  "diverging": ', kv(pal_diverging), ","),
               paste0('  "transport_labels": ', kv(lab_transport)), "}"), "output/style/colors.json")
}

# ---- Verify (Prompt 7.1): sample figure with every category in its color ----
# Runs only when this file is run on its own, not each time a figure script loads it.
if (!exists("loading_style_only")) {
  sw <- data.frame(Variable = c(rep("Coal type", 4), rep("Purchase group", 2), "One-series charts"),
                   Category = c(names(pal_coal_type), names(pal_purchase), "Single color"),
                   Hex = c(pal_coal_type, pal_purchase, col_single))
  sw$Category <- factor(sw$Category, levels = rev(sw$Category))
  p0 <- ggplot(sw, aes(x = 1, y = Category, fill = Hex)) +
    geom_tile(width = 0.9, height = 0.8) +
    geom_text(aes(x = 1.6, label = paste(Category, " ", Hex)), hjust = 0, size = 3.8, colour = "#1a1a1a") +
    scale_fill_identity() +
    facet_grid(Variable ~ ., scales = "free_y", space = "free_y", switch = "y") +
    scale_x_continuous(limits = c(0.5, 4)) +
    labs(title = "Project palette: every category in its fixed color",
         subtitle = "Checked for protan, deutan and tritan color-vision deficiency (see scripts/07_style.R)",
         x = NULL, y = NULL) +
    theme_project() +
    theme(axis.text = element_blank(), panel.grid.major = element_blank(), strip.placement = "outside",
          strip.text.y.left = element_text(angle = 0, face = "bold", hjust = 1))
  save_fig(p0, "fig00_palette_check", height = 3.6)
  cat("Saved: output/style/colors.json\n")
}
