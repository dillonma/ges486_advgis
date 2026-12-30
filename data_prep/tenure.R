# Run at the course root with Rscript data_prep/tenure.R [path/to/download.dat].
# A local copy is optional. Classroom notebooks use only the resulting CSV.
url <- paste0("https://www2.census.gov/programs-surveys/acs/summary_file/2024/",
              "table-based-SF/data/5YRData/acsdt5y2024-b25003.dat")
args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
  src <- args[1]
} else {
  src <- tempfile(fileext = ".dat")
  options(timeout = max(180, getOption("timeout")))
  download.file(url, src, mode = "wb")
}
raw <- readLines(src, warn = FALSE)
# 140 = tract; 24 = Maryland; 510 = Baltimore city (not Baltimore County).
rows <- grep("^1400000US24510[0-9]{6}[|]", raw, value = TRUE)
d <- read.delim(text = paste(c(raw[1], rows), collapse = "\n"),
                sep = "|", colClasses = c("character", rep("integer", 6)))
stopifnot(identical(names(d), c("GEO_ID", "B25003_E001", "B25003_M001",
  "B25003_E002", "B25003_M002", "B25003_E003", "B25003_M003")))
geoid <- sub("^1400000US", "", d$GEO_ID)
label <- sub("^0+", "", substr(geoid, 6, 9))
suffix <- substr(geoid, 10, 11)
tracts <- data.frame(GEOID = geoid,
  tract = ifelse(suffix == "00", label, paste0(label, ".", suffix)),
  occupied = d$B25003_E001, occupied_moe = d$B25003_M001,
  owner = d$B25003_E002, owner_moe = d$B25003_M002,
  renter = d$B25003_E003, renter_moe = d$B25003_M003)
stopifnot(nrow(tracts) == 199, !anyDuplicated(geoid), !anyNA(tracts),
          all(tracts[3:8] >= 0), all(tracts$owner + tracts$renter == tracts$occupied),
          sum(tracts$occupied == 0) == 1)
write.csv(tracts[order(geoid), ], "labs/lab02/starter/data/tenure.csv",
          row.names = FALSE)
