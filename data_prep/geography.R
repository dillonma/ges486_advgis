# Requests only through tidycensus. Preserve full-resolution 2024 TIGER/Line geometry.
baltimore <- function(level) {
  stopifnot(level %in% c("tract","block group"))
  x <- tidycensus::get_acs(geography=level, variables="B01003_001", state="24",
    county="510",year=2024,survey="acs5",geometry=TRUE,cb=FALSE,moe_level=90)
  stopifnot(inherits(x,"sf"), !anyDuplicated(x$GEOID),
            all(startsWith(x$GEOID,"24510")),all(sf::st_is_valid(x)))
  x[order(x$GEOID),]
}
tract_layer <- function() {
  city <- baltimore("tract")[,"GEOID"]
  stem <- as.integer(substr(city$GEOID,6,9))
  tail <- substr(city$GEOID,10,11)
  city$NAME <- ifelse(tail=="00",as.character(stem),paste0(stem,".",tail))
  stopifnot(nrow(city)==199)
  city
}
