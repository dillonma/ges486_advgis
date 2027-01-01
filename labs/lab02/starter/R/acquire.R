# Run privately from Tenure.Rproj, outside the notebook. Never enter a key here.
# https://walker-data.com/tidycensus/reference/get_acs.html
fields <- c(occupied="B25003_001", owner="B25003_002", renter="B25003_003",
            rent="B25064_001", income="B19013_001")
format_acs <- function(x) {
  need <- c("GEOID",paste0(names(fields),"E"),paste0(names(fields),"M"))
  stopifnot(all(need %in% names(x)), is.character(x$GEOID),
            nrow(x)==199, !anyDuplicated(x$GEOID), all(grepl("^24510[0-9]{6}$",x$GEOID)))
  x <- x[order(x$GEOID),]
  key <- x$GEOID
  stem <- as.integer(substr(key,6,9))
  suffix <- substr(key,10,11)
  d <- data.frame(GEOID=key, tract=ifelse(suffix=="00",as.character(stem),paste0(stem,".",suffix)))
  for (nm in names(fields)) {
    for (tail in c("E","M")) {
      v <- x[[paste0(nm,tail)]]
      # Negative values are not usable estimates or margins for these five fields.
      v[v < 0] <- NA_real_
      d[[if (tail=="E") nm else paste0(nm,"_moe")]] <- v
    }
  }
  stopifnot(!anyNA(d[3:8]), all(d$renter+d$owner==d$occupied),sum(d$occupied==0)==1)
  d
}

acquire <- function() {
  raw <- tidycensus::get_acs(geography="tract", state="24", county="510",
    variables=fields, year=2024, survey="acs5", output="wide", geometry=FALSE,
    moe_level=90, show_call=FALSE)
  format_acs(raw)
}

save_query <- function() {
  d <- acquire()
  ref <- read.csv("data/tenure.csv",colClasses=c(GEOID="character",tract="character"))
  if (!isTRUE(all.equal(d[names(ref)],ref,check.attributes=FALSE)))
    stop("Tenure differs from the class vintage. Keep the archive and report the mismatch.")
  dir.create("output",showWarnings=FALSE)
  write.csv(d,"output/acs.csv",row.names=FALSE)
  message("Matched the archive. Retain output/acs.csv with your render.")
}
