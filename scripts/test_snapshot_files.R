source("scripts/snapshot_files.R")

(function() {
  data_dir <- tempfile()
  dir.create(data_dir)
  on.exit(unlink(data_dir, recursive = TRUE))

  expected <- c(
    "foo.bar_2023-08-01_2026-10-15.rds",
    "foo.bar_2023-08-01_2026-11-01.rds"
  )
  other <- c("fooxbar_2023-08-01_2026-11-01.rds",
             "foo.bar_extra_2023-08-01_2026-11-01.rds", "foo.bar_backup.rds")
  paths <- file.path(data_dir, c(expected, other))
  for (i in seq_along(paths)) {
    saveRDS(i, paths[[i]])
    stopifnot(Sys.setFileTime(paths[[i]], as.POSIXct("2026-10-15", tz = "UTC") + 60 * i))
  }

  files <- retain_package_snapshots(data_dir, "foo.bar", keep = 5L)
  stopifnot(identical(lapply(files, readRDS), list(1L, 2L)), all(file.exists(paths)))

  files <- retain_package_snapshots(data_dir, "foo.bar", keep = 1L)
  stopifnot(identical(lapply(files, readRDS), list(2L)))
  stopifnot(!file.exists(paths[[1]]), all(file.exists(paths[-1L])))
})()
