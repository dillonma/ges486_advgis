# From the course root, configure your Census key privately, then stage new inputs.
source("labs/lab02/starter/R/acquire.R")
d <- acquire()
out <- tempfile("Tenure-",tmpdir=getwd())
stopifnot(dir.create(out))
write.csv(d[1:8],file.path(out,"tenure.csv"),row.names=FALSE)
write.csv(d,file.path(out,"acs.csv"),row.names=FALSE)
cat("Review the candidate files in",out,"before updating any archive.\n")
