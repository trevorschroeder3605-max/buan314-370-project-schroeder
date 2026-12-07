# fresh_copy_test.R
# Prompt 9.3: proof that the repository reproduces the results by itself.
# 1. Downloads a fresh copy of the repository from GitHub into a NEW temporary folder outside this project.
# 2. Removes the outputs that come with the download (so they must be rebuilt), then, following only the README,
#    restores the packages and runs the master script there, in a separate R session.
# 3. Compares the processed data, every table, every figure and the generated documents with this project.
# Nothing is copied from this working folder into the fresh copy. Nothing is fixed: problems are only listed.
# The temporary folder is kept until you delete it (the last line printed says how).
#
# Reads:  https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder (master branch)
# Writes: a temporary folder outside the project (in the system temp folder, kept until you delete it);
#         documentation/fresh_copy_test.md (the results table)
# Packages: base R (the fresh copy itself needs readxl and ggplot2)

repo_zip <- "https://github.com/trevorschroeder3605-max/buan314-370-project-schroeder/archive/refs/heads/master.zip"
project  <- normalizePath(".")
test_dir <- file.path(dirname(tempdir()), paste0("fresh_copy_", format(Sys.time(), "%Y%m%d_%H%M%S")))
dir.create(test_dir, recursive = TRUE)
zip_file <- file.path(test_dir, "repo.zip")
message("Downloading a fresh copy from GitHub ...")
download.file(repo_zip, zip_file, mode = "wb", quiet = TRUE)
unzip(zip_file, exdir = test_dir)
fresh <- list.dirs(test_dir, recursive = FALSE)[1]
message("Fresh copy: ", fresh)

# The repository already contains the outputs, so a run that did nothing would still "match".
# Remove every regenerated output from the fresh copy first, so the run has to rebuild them.
removed <- c(list.files(file.path(fresh, "data/processed"), pattern = "\\.csv$", full.names = TRUE),
             list.files(file.path(fresh, "output"), recursive = TRUE, full.names = TRUE))
removed <- removed[!grepl("\\.gitkeep$", removed)]
unlink(removed)
message("Removed ", length(removed), " output files from the fresh copy before running")

problems <- character(0)
rscript <- file.path(R.home("bin"), "Rscript")
run_in_fresh <- function(code, label) {
  log <- file.path(test_dir, paste0(label, ".log"))
  t0 <- Sys.time()
  status <- system2(rscript, c("-e", shQuote(code)), stdout = log, stderr = log)
  secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  if (!identical(status, 0L)) problems <<- c(problems, paste0(label, " failed (exit ", status, "); see ", log))
  message(label, ": exit ", status, " after ", secs, " seconds (log: ", log, ")")
  secs
}
# README step: restore packages, then run the master script (in the fresh copy's own folder)
run_in_fresh(paste0("setwd(", deparse(fresh), "); source('scripts/install_packages.R')"), "restore_packages")
run_secs <- run_in_fresh(paste0("setwd(", deparse(fresh), "); source('scripts/00_run_all.R')"), "run_all")

# ---- Compare outputs ----
pdf_key <- function(f) {               # a PDF records the time it was made; compare everything else
  x <- readBin(f, "raw", file.info(f)$size)
  txt <- rawToChar(x[x != as.raw(0)])
  txt <- gsub("/(CreationDate|ModDate) \\([^)]*\\)", "", txt, useBytes = TRUE)
  tmp <- tempfile(); writeLines(txt, tmp, useBytes = TRUE); on.exit(unlink(tmp))
  unname(tools::md5sum(tmp))
}
md_key <- function(f) {                # generated documents record the run time; ignore those lines
  x <- readLines(f, warn = FALSE)
  x <- x[!grepl("^- (Last run|Run|Recorded)|^Recorded by|^\\*Written by scripts/00_run_all", x)]
  x <- gsub("^\\| ([0-9]+) \\| [0-9]{4}-[0-9]{2}-[0-9]{2} \\|", "| \\1 | DATE |", x)   # wrangling log step dates
  paste(x, collapse = "\n")
}
same <- function(a, b) {
  if (!file.exists(a) || !file.exists(b)) return(NA)
  ext <- tolower(tools::file_ext(a))
  if (ext == "pdf") return(identical(pdf_key(a), pdf_key(b)))
  if (ext == "md") return(identical(md_key(a), md_key(b)))
  unname(tools::md5sum(a) == tools::md5sum(b))
}
targets <- c("data/processed/coal_receipts_2024.csv",
             file.path("output", list.files(file.path(project, "output"), recursive = TRUE)),
             "output/style/colors.json",
             paste0("documentation/", c("codebook.md", "wrangling_log.md", "validation.md", "data_audit.md",
                                        "data_provenance.md", "model_results.md")))
targets <- unique(targets[!grepl("\\.gitkeep$", targets)])
res <- data.frame(File = targets,
                  `In project` = file.exists(file.path(project, targets)),
                  `In fresh copy` = file.exists(file.path(fresh, targets)),
                  Match = vapply(targets, function(f) same(file.path(project, f), file.path(fresh, f)), NA),
                  check.names = FALSE, row.names = NULL)
res$Result <- ifelse(is.na(res$Match), "MISSING", ifelse(res$Match, "match", "DIFFERS"))
print(res[c("File", "Result")], row.names = FALSE, right = FALSE)
n_ok <- sum(res$Result == "match")
writeLines(c("# Fresh-copy test (Prompt 9.3)", "",
             paste0("Run on ", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), " with ", R.version.string, " on ", utils::sessionInfo()$running, "."),
             paste0("Fresh copy downloaded from GitHub (master) into a temporary folder; its ", length(removed), " output files (processed data, tables, figures, colors) were removed so the run had to rebuild them; packages restored with scripts/install_packages.R; master script run in a separate R session in ", run_secs, " seconds."),
             paste0("Result: ", n_ok, " of ", nrow(res), " files match."),
             "PDFs are compared without their creation and modification times; generated documents without their run-time lines.", "",
             if (length(problems)) c("**Problems (nothing was fixed):**", paste0("- ", problems), "") else "No step failed.", "",
             "| File | Result |", "| --- | --- |", paste0("| ", res$File, " | ", res$Result, " |")),
           file.path(project, "documentation/fresh_copy_test.md"))
message("\n", n_ok, " of ", nrow(res), " files match. Results: documentation/fresh_copy_test.md")
if (length(problems)) message("PROBLEMS:\n", paste0("  ", problems, collapse = "\n"))
message("Temporary folder kept: ", test_dir, "\nTo delete it when you are done:  unlink(\"", test_dir, "\", recursive = TRUE)")
