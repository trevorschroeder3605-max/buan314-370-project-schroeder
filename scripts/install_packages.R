# install_packages.R
# Prompt 9.2: installs the R packages this project's scripts load, at the versions recorded in
# documentation/package_versions.csv. Run it once before scripts/00_run_all.R.
#
# Reads:  documentation/package_versions.csv
# Writes: nothing in the project (installs packages into your R library)
# Packages: none needed to start; installs readxl, ggplot2, jsonlite

rec <- read.csv("documentation/package_versions.csv", stringsAsFactors = FALSE)
repo <- "https://cloud.r-project.org"
current <- available.packages(repos = repo)
for (i in seq_len(nrow(rec))) {
  p <- rec$package[i]; v <- rec$version[i]
  have <- if (requireNamespace(p, quietly = TRUE)) as.character(packageVersion(p)) else NA
  if (!is.na(have) && have == v) { message(p, " ", v, ": already installed"); next }
  if (p %in% rownames(current) && current[p, "Version"] == v) {
    message(p, ": installing version ", v, " from CRAN"); install.packages(p, repos = repo)
  } else {
    url <- paste0(repo, "/src/contrib/Archive/", p, "/", p, "_", v, ".tar.gz")
    message(p, ": installing archived version ", v, " from source (may need build tools)")
    install.packages(url, repos = NULL, type = "source")
  }
}
now <- vapply(rec$package, function(p) if (requireNamespace(p, quietly = TRUE)) as.character(packageVersion(p)) else NA_character_, "")
print(data.frame(package = rec$package, recorded = rec$version, installed = now, match = now == rec$version), row.names = FALSE)
