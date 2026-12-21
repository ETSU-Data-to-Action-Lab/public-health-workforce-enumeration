# Sourced by prepare_data.R; relies on the four imported data frames.
stopifnot(nrow(regions) == 10L, identical(sort(regions$region), 1:10),
          nrow(occupations) == 19L, identical(sort(occupations$id), 0:18),
          !anyDuplicated(occupations$occupation))
for (m in c("total", "local", "fte")) {
  stopifnot(all(regions[[paste0(m, "_lo")]] <= regions[[m]]),
            all(regions[[m]] <= regions[[paste0(m, "_hi")]]))
}
stopifnot(all(regions$local <= regions$total), all(regions$fte <= regions$local))
percent <- occupations[, which(names(occupations) == "aian"):ncol(occupations)]
stopifnot(all(is.finite(as.matrix(percent))), all(percent >= 0 & percent <= 100))
# Published marginal distributions may differ from 100 due to rounding.
sets <- list(race = c("aian","asian","black","hispanic","nhpi","white","multiracial"),
             age = c("age30","age40","age50","age60","age61"),
             gender = c("women","men","other_gender"),
             education = c("no_degree","associate","bachelor","master","doctoral"),
             tenure = c("tenure5","tenure10","tenure15","tenure20","tenure21"))
for (s in names(sets)) {
  sums <- rowSums(occupations[, sets[[s]], drop=FALSE])
  if (any(abs(sums - 100) > 0.5)) warning("Published distribution discrepancy: ", s)
}
# Historical inputs can grow as new comparable reference years become available.
stopifnot(!anyDuplicated(national[c("metric", "year")]),
          all(is.finite(national$year)), all(national$year == floor(national$year)),
          all(is.finite(national$estimate)), all(national$estimate >= 0),
          all(is.na(national$lo) == is.na(national$hi)))
known_ci <- !is.na(national$lo)
stopifnot(all(national$lo[known_ci] >= 0),
          all(national$lo[known_ci] <= national$estimate[known_ci]),
          all(national$estimate[known_ci] <= national$hi[known_ci]),
          sum(national$metric == "State and local employees") >= 2L,
          !anyDuplicated(completeness[c("measure", "year")]),
          all(is.finite(completeness$year)),
          all(completeness$year == floor(completeness$year)),
          all(is.finite(completeness$estimate)),
          all(completeness$estimate >= 0 & completeness$estimate <= 100),
          all(completeness$measure %in% c("Employee counts", "FTE counts", "Population denominators")),
          all(c("Employee counts", "FTE counts", "Population denominators") %in% completeness$measure))
