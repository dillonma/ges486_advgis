# Presentation helper. You supply the class assignments, in GEOID order,
# and the exact breaks. This function never reclassifies the values.
panels <- function(city, classes, cuts) {
  stopifnot(length(classes) == 3L, identical(names(classes), names(cuts)),
            all(vapply(classes, length, integer(1)) == nrow(city)))
  titles <- vapply(names(cuts), function(k) {
    paste0(k, "\n", paste(formatC(cuts[[k]][2:5], digits=2, format="f"), collapse=" / "))
  }, character(1))
  long <- do.call(rbind,lapply(seq_along(classes), function(i) {
    g <- city[, "GEOID"]
    g$method <- factor(titles[i],levels=titles)
    g$band <- factor(classes[[i]], levels=1:5)
    g
  }))
  ggplot2::ggplot(long) +
    ggplot2::geom_sf(ggplot2::aes(fill=band), color="white", linewidth=0.15) +
    ggplot2::facet_wrap(~method, nrow=1) +
    ggplot2::scale_fill_manual(name="Class from low to high",drop=FALSE,
      values=c("#e2f4ee","#a2d9ca","#58b3ac","#227e87","#153e5e"),
      limits=c("1","2","3","4","5",NA), na.value="#a08075",
      labels=c("1","2","3","4","5","Undefined")) +
    ggplot2::labs(title="Renter share of occupied housing units in Baltimore City",
      subtitle="Interior breaks in percent, rounded for display. Each scale runs from 0 to 100.",
      caption=paste("Lower limits included. Class 5 includes 100%. Brown: no defined share.",
                    "US Census Bureau | ACS 2020-2024 B25003 | 2024 TIGER/Line tracts | NAD83 / Maryland",sep="\n")) +
    ggplot2::guides(fill=ggplot2::guide_legend(nrow=1)) +
    ggplot2::theme_void(base_size=13) +
    ggplot2::theme(legend.position="bottom", strip.text=ggplot2::element_text(size=11, lineheight=1.12),
                   plot.title=ggplot2::element_text(face="bold"),
                   plot.subtitle=ggplot2::element_text(margin=ggplot2::margin(b=14)),
                   plot.caption=ggplot2::element_text(hjust=0, lineheight=1.12),
                   plot.margin=ggplot2::margin(15,15,15,15))
}
