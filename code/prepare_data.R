# All data preparation and derived estimates are calculated here in R.
# Input files are published aggregate estimates, not individual-level data.
read_source <- function(name) {
  read.csv(file.path("data", paste0(name, ".csv")),
           na.strings = c("", "NA", "N/A"), check.names = FALSE,
           fileEncoding = "UTF-8", stringsAsFactors = FALSE)
}
regions <- read_source("regions")
occupations <- read_source("occupations")
national <- read_source("national")
completeness <- read_source("completeness")
source("code/validate_data.R", local = TRUE)

# These three inputs are single-period published snapshots. Update these years
# only when replacing the corresponding regional or occupational estimates.
region_year <- 2022L
fte_year <- 2019L
survey_year <- 2021L

fmt <- function(x, digits = 0) {
  ifelse(is.na(x), "N/A", formatC(x, format = "f", digits = digits, big.mark = ","))
}
pct <- function(x, digits = 1) ifelse(is.na(x), "N/A", paste0(fmt(x, digits), "%"))
signed <- function(x, digits = 0, suffix = "") {
  ifelse(is.na(x), "N/A", paste0(ifelse(x > 0, "+", ifelse(x < 0, "−", "")), fmt(abs(x), digits), suffix))
}
ci_text <- function(lo, hi) ifelse(is.na(lo) | is.na(hi), "CI not published", paste0("95% CI: ", fmt(lo), "–", fmt(hi)))
latest <- function(metric) {
  rows <- national[national$metric == metric, , drop = FALSE]
  stopifnot(nrow(rows) > 0L)
  rows[which.max(rows$year), , drop = FALSE]
}
workforce <- national[national$metric == "State and local employees", ]
workforce <- workforce[order(workforce$year), ]
recent <- tail(workforce, 2L)
previous <- recent[1, ]
current <- recent[2, ]
local <- latest("Local employees")
local_fte <- latest("Local FTEs")
absolute_change <- current$estimate - previous$estimate
relative_change <- if (previous$estimate > 0) 100 * absolute_change / previous$estimate else NA_real_
change_period <- paste(previous$year, current$year, sep = "–")

# Calculate the share only when numerator and denominator refer to the same year.
local_same_year <- national[national$metric == "Local employees" & national$year == current$year, ]
local_share <- if (nrow(local_same_year) == 1L && current$estimate > 0) 100 * local_same_year$estimate / current$estimate else NA_real_
if (!is.na(local_share)) stopifnot(local_share >= 0, local_share <= 100)
setting <- data.frame(label = c("Local", "State"), share = c(local_share, 100 - local_share))

all_occ <- occupations[occupations$id == 0, ]
occ <- occupations[occupations$id != 0, ]
top <- head(occ[order(occ$total_fte, decreasing = TRUE, na.last = NA), ], 8)
top_jobs <- data.frame(label = top$occupation, estimate = top$total_fte)
recent_jobs <- data.frame(label = as.character(recent$year), estimate = recent$estimate)
workforce_profile <- data.frame(
  label = c("Women", "Age 40 or younger", "Master’s or doctoral degree", "Formal public health degree", "0–5 years in public health", "Intend to leave within 1 year"),
  estimate = c(all_occ$women, all_occ$age30 + all_occ$age40, all_occ$master + all_occ$doctoral,
               all_occ$ph_degree, all_occ$tenure5, all_occ$leave))

# Prepare distributions, labels and reference values in R for the OJS charts.
groups <- list(
  race = c(aian="American Indian / Alaska Native", asian="Asian", black="Black / African American", hispanic="Hispanic / Latino", nhpi="Native Hawaiian / Pacific Islander", white="White", multiracial="Two or more races"),
  age = c(age30="≤30", age40="31–40", age50="41–50", age60="51–60", age61="61+"),
  gender = c(women="Women", men="Men", other_gender="Other gender identities"),
  education = c(no_degree="No degree", associate="Associate", bachelor="Bachelor’s", master="Master’s", doctoral="Doctoral"),
  tenure = c(tenure5="0–5 years", tenure10="6–10 years", tenure15="11–15 years", tenure20="16–20 years", tenure21="21+ years"))
distributions <- do.call(rbind, lapply(names(groups), function(group) {
  labels <- groups[[group]]
  do.call(rbind, lapply(seq_along(labels), function(i) {
    key <- names(labels)[i]
    data.frame(id = occ$id, group = group, category = unname(labels[i]),
               estimate = occ[[key]], benchmark = all_occ[[key]],
               value_label = pct(occ[[key]]), benchmark_label = pct(all_occ[[key]]))
  }))
}))

# A common ranking schema means the browser only selects a precomputed subset.
rank_data <- function(data, id, label, measures, percent_keys = character()) {
  do.call(rbind, lapply(names(measures), function(key) {
    estimate <- data[[key]]
    z <- data.frame(id = data[[id]], label = data[[label]], measure = key,
                    measure_label = unname(measures[key]), estimate = estimate,
                    value_label = if (key %in% percent_keys) pct(estimate) else fmt(estimate),
                    stringsAsFactors = FALSE)
    z <- z[order(z$estimate, decreasing = TRUE, na.last = TRUE), ]
    z$rank <- seq_len(nrow(z))
    z
  }))
}
occupation_measures <- c(total_fte = "Published total FTEs", local_fte = "Local FTEs", state_fte = "State FTEs",
                         ph_degree = "Formal public health degree", age61 = "Age 61+", women = "Women", tenure5 = "0–5 years in practice")
retention_measures <- c(leave = "Intend to leave within 1 year", retire = "Intend to retire within 5 years", tenure5 = "0–5 years in public health", age61 = "Age 61+")
region_measures <- c(density = "State + local employees per 100,000", total = "State + local employees", local_density = "Local employees per 100,000", local = "Local employees", fte_density = "Local FTEs per 100,000", fte = "Local FTEs")
regions$label <- paste("Region", regions$region)
region_ranks <- rank_data(regions, "region", "label", region_measures)
occupation_ranks <- rank_data(occ, "id", "occupation", occupation_measures, c("ph_degree", "age61", "women", "tenure5"))
retention_ranks <- rank_data(occ, "id", "occupation", retention_measures, names(retention_measures))
retention_ranks$benchmark <- vapply(retention_ranks$measure, function(key) all_occ[[key]], numeric(1))
# The benchmark above is repeated in ranking row order, not calculated across occupations.
retention_ranks$benchmark_label <- pct(retention_ranks$benchmark)

occ_display <- data.frame(id = occ$id, occupation = occ$occupation,
                          total_label = fmt(occ$total_fte), local_label = fmt(occ$local_fte),
                          state_label = fmt(occ$state_fte), degree_label = pct(occ$ph_degree),
                          total_note = ifelse(occ$id == 4, "Local only; state unavailable", "Published Table 7 estimate"),
                          leave = occ$leave, retire = occ$retire,
                          leave_label = pct(occ$leave), retire_label = pct(occ$retire))
region_intervals <- do.call(rbind, lapply(c("total", "local", "fte"), function(key) {
  z <- regions[order(regions[[key]], decreasing = TRUE), ]
  data.frame(id = z$region, label = z$label, measure = key, measure_label = unname(region_measures[key]),
             estimate = z[[key]], lo = z[[paste0(key, "_lo")]], hi = z[[paste0(key, "_hi")]],
             value_label = fmt(z[[key]]), interval_label = ci_text(z[[paste0(key, "_lo")]], z[[paste0(key, "_hi")]]))
}))
region_display <- data.frame(id = regions$region, label = regions$label, states = regions$states,
                             total_label = fmt(regions$total), local_label = fmt(regions$local),
                             fte_label = fmt(regions$fte), density_label = fmt(regions$density))

# State tile positions reused from the earlier prototype; they are schematic,
# not geographic polygons. Each tile inherits its HHS region's estimate.
tiles <- read.csv("data/state_tiles.csv", stringsAsFactors = FALSE)
state_lookup <- do.call(rbind, lapply(seq_len(nrow(regions)), function(i) {
  data.frame(state = strsplit(regions$states[i], " +")[[1]], id = regions$region[i])
}))
stopifnot(!anyDuplicated(tiles$state), !anyDuplicated(state_lookup$state),
          setequal(tiles$state, state_lookup$state), nrow(tiles) == 51L)
tile_regions <- merge(tiles, state_lookup, by = "state", sort = FALSE)
tile_data <- merge(tile_regions, region_ranks, by = "id", sort = FALSE)
# Map palette is precomputed in R so Plot uses literal colors, not a second scale.
tile_data$tile_color <- ""
tile_data$text_color <- ""
for (key in names(region_measures)) {
  i <- which(tile_data$measure == key)
  vals <- tile_data$estimate[i]
  limits <- range(vals)
  t <- if (diff(limits) == 0) rep(0.5, length(vals)) else (vals - limits[1]) / diff(limits)
  colors <- grDevices::colorRampPalette(c("#e4edf8", "#16418b"))(101)
  tile_data$tile_color[i] <- colors[1L + round(t * 100)]
  tile_data$text_color[i] <- ifelse(t > .55, "#ffffff", "#101b45")
}
region_scale <- do.call(rbind, lapply(names(region_measures), function(key) {
  vals <- region_ranks$estimate[region_ranks$measure == key]
  data.frame(measure = key, min_label = fmt(min(vals)), max_label = fmt(max(vals)))
}))
completeness <- completeness[order(completeness$measure, completeness$year), ]
completeness$value_label <- pct(completeness$estimate, 2)
# Selected region's table, prepared in R (rather than assembled in JavaScript).
region_details <- region_ranks
region_details$interval <- vapply(seq_len(nrow(region_details)), function(i) {
  row <- region_details[i, ]
  match <- region_intervals[region_intervals$id == row$id & region_intervals$measure == row$measure, ]
  if (nrow(match) == 0L) "Not reported" else match$interval_label
}, character(1))
retention_table <- data.frame(Occupation = occupations$occupation,
  `Leave within 1 year` = pct(occupations$leave), `Retire within 5 years` = pct(occupations$retire),
  `0–5 years in practice` = pct(occupations$tenure5), `Age 61+` = pct(occupations$age61),
  check.names = FALSE)
