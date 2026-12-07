# 00_run_all.R
# Master script (Prompt 9.1): runs every numbered script in order from a clean session,
# reports each step as it finishes, and lists every file the run wrote.
#
# How to use: open buan314-370-project-schroeder.Rproj in RStudio (so paths are relative to
# the project folder), then run:  source("scripts/00_run_all.R")
#
# Reads:  scripts/01_... to scripts/10_... (and everything they read)
# Writes: everything the numbered scripts write, plus
#         documentation/software_versions.txt and documentation/package_versions.csv (Prompt 9.2)
#         the script table in README.md
# Packages: none itself; the numbered scripts need readxl and ggplot2 (jsonlite optional).
#           Install them first with source("scripts/install_packages.R")

rm(list = ls())
needed <- c("readxl", "ggplot2")
missing_pkgs <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_pkgs) > 0) stop("Missing packages: ", paste(missing_pkgs, collapse = ", "),
                                   ". Run source(\"scripts/install_packages.R\") first.")

# Snapshot of file times, so the run can list what it wrote
snap <- function() {
  f <- list.files(".", recursive = TRUE, all.files = FALSE)
  f <- f[!grepl("^(scratch|course_materials|\\.git)/", f)]
  setNames(file.mtime(f), f)
}
before <- snap()
start_time <- Sys.time()

scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
scripts <- scripts[basename(scripts) != "00_run_all.R"]
steps <- data.frame(Script = basename(scripts), Seconds = NA_real_)
for (i in seq_along(scripts)) {
  t0 <- Sys.time()
  message("\n>>> [", i, "/", length(scripts), "] Running ", basename(scripts[i]), " ...")
  source(scripts[i], local = new.env())
  steps$Seconds[i] <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  message(">>> [", i, "/", length(scripts), "] Finished ", basename(scripts[i]), " in ", steps$Seconds[i], " seconds")
}

# ---- Prompt 9.2: record the software versions (only packages the project's scripts load) ----
pkgs <- c("readxl", "ggplot2", "jsonlite")
vers <- data.frame(package = pkgs,
                   version = vapply(pkgs, function(p) if (requireNamespace(p, quietly = TRUE)) as.character(packageVersion(p)) else NA_character_, ""),
                   used_by = c("01, 02, 03, 06 (reading the raw Excel file)", "07, 08, 10 (figures)",
                               "07 (writes output/style/colors.json; optional, a fallback writes the same file)"),
                   row.names = NULL)
write.csv(vers, "documentation/package_versions.csv", row.names = FALSE)
writeLines(c("Software versions used to produce every output in this repository",
             paste0("Recorded by scripts/00_run_all.R on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z")), "",
             paste0("R: ", R.version.string), paste0("Platform: ", R.version$platform),
             paste0("Operating system: ", utils::sessionInfo()$running), "",
             "Packages loaded by the scripts (name, version):",
             paste0("  ", vers$package, " ", vers$version, "   used by ", vers$used_by), "",
             "To restore: install R (the version above or close to it), open the project in RStudio and run",
             "source(\"scripts/install_packages.R\"). It installs any package that is missing or at a different",
             "version, using the exact versions in documentation/package_versions.csv."),
           "documentation/software_versions.txt")

# ---- Prompt 9.1: rebuild the script table in README.md by reading each script's header ----
read_header <- function(f) {
  x <- readLines(f, n = 40, warn = FALSE)
  k <- 2; desc <- character(0)
  while (k <= length(x) && grepl("^#\\s*\\S", x[k]) && !grepl("^#\\s*(Reads|Writes|Packages):", x[k])) {
    desc <- c(desc, sub("^#\\s*", "", x[k])); k <- k + 1 }
  desc <- paste(desc, collapse = " ")
  desc <- gsub("\\s*\\(Prompts? [^)]*\\)", "", desc)                 # drop "(Prompt 9.1)" notes
  desc <- sub("^(Part [0-9]+|Prompts? [0-9.]+)\\s*:\\s*", "", desc)     # drop a leading "Part 6:" or "Prompt 9.2:"
  desc <- sub("^(.*?\\.)(\\s.*)?$", "\\1", desc, perl = TRUE)          # first sentence
  desc <- paste0(toupper(substr(desc, 1, 1)), substring(desc, 2))
  field <- function(key) {
    i <- grep(paste0("^#\\s*", key, ":"), x)
    if (length(i) == 0) return("")
    out <- sub(paste0("^#\\s*", key, ":\\s*"), "", x[i[1]]); j <- i[1] + 1
    while (j <= length(x) && grepl("^#\\s{5,}\\S", x[j])) { out <- paste(out, sub("^#\\s+", "", x[j])); j <- j + 1 }
    gsub("\\|", "/", out)
  }
  c(desc = desc, reads = field("Reads"), writes = field("Writes"), packages = field("Packages"))
}
all_scripts <- c("scripts/install_packages.R", "scripts/00_run_all.R", scripts)
rows <- vapply(seq_along(all_scripts), function(k) {
  h <- read_header(all_scripts[k])
  order <- if (k == 1) "before" else as.character(k - 2)
  paste0("| ", order, " | ", basename(all_scripts[k]), " | ", h["desc"], " | ", h["reads"], " | ", h["writes"], " | ", h["packages"], " |")
}, "")
table_lines <- c("<!-- SCRIPTS:START -->", "*Built by scripts/00_run_all.R from each script's header.*", "",
                 "| Order | Script | What it does | Reads | Writes | Packages |", "| --- | --- | --- | --- | --- | --- |",
                 rows, "<!-- SCRIPTS:END -->")
rd <- readLines("README.md", warn = FALSE)
s <- grep("<!-- SCRIPTS:START -->", rd, fixed = TRUE); e <- grep("<!-- SCRIPTS:END -->", rd, fixed = TRUE)
if (length(s) == 1 && length(e) == 1) writeLines(c(rd[seq_len(s - 1)], table_lines, if (e < length(rd)) rd[(e + 1):length(rd)]), "README.md")

# ---- Report: time and files written ----
after <- snap()
changed <- names(after)[is.na(before[names(after)]) | after > before[names(after)]]
total <- round(as.numeric(difftime(Sys.time(), start_time, units = "secs")), 1)
message("\n================ Run finished ================")
message("Total time: ", total, " seconds (", round(total / 60, 1), " minutes)")
print(steps, row.names = FALSE)
message("\nFiles written or updated by this run (", length(changed), "):")
cat(paste0("  ", sort(changed)), sep = "\n")
