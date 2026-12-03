# 01_get_data.R
# Part 4 (Prompt 4.1): get the raw data and record its facts.
#
# What it does:
#   1. Checks whether the three EIA-923 2024 workbooks are already in data/raw/f923_2024/
#      with the expected checksums (MD5). If they are, it downloads nothing.
#   2. If any file is missing, it downloads f923_2024.zip from EIA and unzips ONLY the missing files.
#      It never overwrites a file that is already there.
#   3. Counts the rows and columns of the sheet this project uses.
#   4. Writes those facts into documentation/data_provenance.md, between the AUTO markers.
#
# Reads:  data/raw/f923_2024/*.xlsx (or the EIA website, only if files are missing)
# Writes: documentation/data_provenance.md (the AUTO block only)
# Packages: readxl (plus base R)
# Open buan314-370-project-schroeder.Rproj first so paths are relative to the project folder.

library(readxl)

zip_url  <- "https://www.eia.gov/electricity/data/eia923/archive/xls/f923_2024.zip"
page_url <- "https://www.eia.gov/electricity/data/eia923/"
raw_dir  <- "data/raw/f923_2024"

# Checksums of the files used in this project (recorded 2026-11-23/30).
# If EIA revises the 2024 files again, a fresh download will not match: the script stops and says so.
expected <- c(
  "EIA923_Schedules_2_3_4_5_M_12_2024_Final.xlsx"           = "6ea34338512d56e09a30345101d27d6a",
  "EIA923_Schedule_8_Annual_Envir_Infor_2024_Final.xlsx"     = "dc4df4a051e7a99ff7a8f357b16805a9",
  "EIA923_Schedules_6_7_NU_SourceNDisposition_2024_Final.xlsx" = "48fba0a51d779a3fb490c63b65dfc214"
)

dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
paths   <- file.path(raw_dir, names(expected))
missing <- names(expected)[!file.exists(paths)]
downloaded <- FALSE

if (length(missing) > 0) {
  message("Missing: ", paste(missing, collapse = ", "), ". Downloading ", zip_url)
  tmp_zip <- tempfile(fileext = ".zip")
  download.file(zip_url, tmp_zip, mode = "wb")
  tmp_dir <- tempfile()
  unzip(tmp_zip, exdir = tmp_dir)
  for (f in missing) {
    src <- list.files(tmp_dir, pattern = paste0("^", f, "$"), recursive = TRUE, full.names = TRUE)
    if (length(src) == 0) stop("The downloaded ZIP does not contain ", f, ". EIA may have renamed it.")
    file.copy(src[1], file.path(raw_dir, f), overwrite = FALSE)
  }
  downloaded <- TRUE
} else {
  message("All three files already present. Nothing downloaded.")
}

downloaded <- length(missing) > 0   # set from the facts, so running lines one at a time cannot mislabel it

# Check every file against its recorded checksum
actual <- unname(tools::md5sum(paths))
check  <- data.frame(file = names(expected), bytes = file.size(paths),
                     md5 = actual, matches = actual == unname(expected))
print(check, row.names = FALSE)
if (!all(check$matches)) {
  stop("A file does not match its recorded checksum. It is not the file this project used. ",
       "Nothing was overwritten; tell Trevor before going on.")
}

# Rows and columns of the sheet the project uses (headers are on row 5)
fuel <- read_excel(paths[1], sheet = "Page 5 Fuel Receipts and Costs", skip = 4, guess_max = 40000)
message("Page 5 Fuel Receipts and Costs: ", nrow(fuel), " rows x ", ncol(fuel), " columns")

# Write the AUTO block of the provenance record
prov_file <- "documentation/data_provenance.md"
prov  <- readLines(prov_file, warn = FALSE)
start <- grep("<!-- AUTO:START -->", prov, fixed = TRUE)
end   <- grep("<!-- AUTO:END -->", prov, fixed = TRUE)
if (length(start) != 1 || length(end) != 1) stop("AUTO markers not found in ", prov_file)

block <- c(
  "<!-- AUTO:START -->",
  "*Written by scripts/01_get_data.R. Do not edit by hand.*",
  "",
  paste0("- Last run: ", format(Sys.time(), "%Y-%m-%d %H:%M %Z")),
  paste0("- Landing page: ", page_url),
  paste0("- File address: ", zip_url),
  paste0("- Downloaded on this run: ", ifelse(downloaded, paste("yes:", paste(missing, collapse = ", ")),
                                              "no (files already present with matching checksums)")),
  paste0("- Sheet used: Page 5 Fuel Receipts and Costs, ", nrow(fuel), " rows x ", ncol(fuel), " columns"),
  "",
  "| File | Size (bytes) | MD5 checksum | Matches record |",
  "| --- | --- | --- | --- |",
  paste0("| ", check$file, " | ", format(check$bytes, big.mark = ","), " | ", check$md5, " | ",
         ifelse(check$matches, "yes", "NO"), " |"),
  "<!-- AUTO:END -->"
)
after <- if (end < length(prov)) prov[(end + 1):length(prov)] else character(0)
writeLines(c(prov[seq_len(start - 1)], block, after), prov_file)
message("Updated the AUTO block in ", prov_file)
