# 00_run_all.R
# Master script: runs every numbered script in order from a clean session.
# Open buan314-370-project-schroeder.Rproj first so paths are relative to the project folder.
# Scripts are added here as they are written (01_..., 02_..., and so on).

rm(list = ls())
start_time <- Sys.time()

scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
scripts <- scripts[basename(scripts) != "00_run_all.R"]

for (s in scripts) {
  message("Running ", basename(s), " ...")
  source(s, local = new.env())
  message("Finished ", basename(s))
}

message("All scripts finished in ", round(difftime(Sys.time(), start_time, units = "mins"), 1), " minutes.")
