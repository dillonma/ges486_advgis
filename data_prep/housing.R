# Rscript data_prep/housing.R
suppressPackageStartupMessages(library(sf))
source("data_prep/geography.R")
out <- tempfile("Housing-", tmpdir = getwd())
stopifnot(dir.create(out))
tracts <- tract_layer()
names(tracts)[names(tracts) == "NAME"] <- "tr_name"
tracts <- tracts[order(tracts$GEOID), ]
d <- read.csv("labs/lab02/starter/data/tenure.csv", colClasses=c(GEOID="character", tract="character"))
d$pct <- ifelse(d$occupied == 0, NA_real_, 100*d$renter/d$occupied)
i <- match(tracts$GEOID, d$GEOID)
stopifnot(nrow(tracts) == 199L, nrow(d)==199L, !anyDuplicated(d$GEOID),
          !anyDuplicated(tracts$GEOID), !anyNA(i), all(tracts$tr_name==d$tract[i]),
          st_crs(tracts)$epsg==4269, all(st_is_valid(tracts)), sum(is.na(d$pct))==1)
write.csv(d, file.path(out,"lab02.csv"),row.names=FALSE)
st_write(tracts, file.path(out,"tracts.gpkg"),layer="tracts",quiet=TRUE)
restart <- st_transform(tracts,26985)
restart$tract <- d$tract[i]
restart$pct <- d$pct[i]
st_write(restart, file.path(out,"restart.gpkg"),layer="housing",quiet=TRUE)
stopifnot(file.copy("labs/vertical-city/starter/data/centres.csv",out))
cat("Review:",out,"\n")
