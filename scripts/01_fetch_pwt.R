#!/usr/bin/env Rscript

# Milestone 1: Fetch PWT 11.0 raw data
# Uses only base R, readr, and readxl (if available)

url  <- "https://dataverse.nl/api/access/datafile/554105"
doi  <- "https://doi.org/10.34894/FABVLR"
dest_dir <- "data/raw/pwt110"
dest_file <- file.path(dest_dir, "pwt110.xlsx")

# Create output directory if missing
dir.create(dest_dir, recursive = TRUE, showWarnings = FALSE)

# Set a generous timeout (default 60 s is too short for large files)
options(timeout = 300)

# Download the file
cat("Downloading PWT 11.0 from", url, "...\n")
download.file(url, dest_file, mode = "wb", method = "libcurl")

# Validate file size (100 KB – 50 MB)
file_size <- file.info(dest_file)$size

if (is.na(file_size)) {
  stop("Download failed: file not found at ", dest_file)
}

if (file_size < 100 * 1024) {
  stop("File too small (", file_size, " bytes). Expected at least 100 KB. Download may have failed.")
}

if (file_size > 50 * 1024 * 1024) {
  stop("File too large (", file_size, " bytes). Expected at most 50 MB.")
}

cat("File size:", file_size, "bytes (", round(file_size / 1024, 1), "KB)\n")

# Validate PK header (xlsx files start with "PK" = 0x50 0x4b)
header <- readBin(dest_file, "raw", 2)
if (!identical(header, as.raw(c(0x50, 0x4b)))) {
  stop("File does not start with PK header. Expected an Excel (.xlsx) file.")
}

cat("PK header OK.\n")

# Compute MD5 (base R, no package needed)
file_md5 <- tools::md5sum(dest_file)[1]

# Write RETRIEVED.csv (overwrite each run)
retrieved <- data.frame(
  file         = basename(dest_file),
  url          = url,
  doi          = doi,
  retrieved_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
  bytes        = file_size,
  md5          = as.character(file_md5),
  stringsAsFactors = FALSE
)

readr::write_csv(retrieved, file.path(dest_dir, "RETRIEVED.csv"))

cat("\nDone. Files created:\n")
cat("  ", dest_file, "\n")
cat("  ", file.path(dest_dir, "RETRIEVED.csv"), "\n")
