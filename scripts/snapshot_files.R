list_package_snapshots <- function(data_dir, pkg_name) {
  date <- "[0-9]{4}-[0-9]{2}-[0-9]{2}"
  suffix <- paste0("_", date, "_", date, "\\.rds$")
  files <- list.files(data_dir, pattern = suffix, full.names = TRUE)
  files[sub(suffix, "", basename(files)) == pkg_name]
}

retain_package_snapshots <- function(data_dir, pkg_name, keep) {
  files <- list_package_snapshots(data_dir, pkg_name)
  if (length(files) > keep) {
    newest_first <- files[order(file.mtime(files), decreasing = TRUE)]
    to_remove <- newest_first[seq.int(keep + 1L, length(files))]
    files <- files[!files %in% to_remove[file.remove(to_remove)]]
  }
  files[order(file.mtime(files))]
}
