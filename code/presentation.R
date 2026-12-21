# Reusable R presentation helpers. Layout, headings and panel placement remain
# in index.qmd; this file contains only chart themes and small display helpers.
library(ggplot2)
navy <- "#080d43"
blue <- "#244d91"
gold <- "#966c25"
muted <- "#9aafc6"
ink <- "#101b45"
plot_theme <- theme_minimal(base_size = 11) +
  theme(text = element_text(colour = ink),
        axis.text = element_text(colour = "#52617a"),
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = "#e1e5ed", linewidth = 0.35),
        plot.margin = margin(8, 12, 8, 8), legend.position = "bottom")

bar_chart <- function(data, percent = FALSE, limit = NULL) {
  if (is.null(limit)) limit <- if (percent) 100 else max(data$estimate, na.rm = TRUE)
  data$label <- factor(data$label, levels = rev(data$label))
  data$value <- if (percent) pct(data$estimate) else fmt(data$estimate)
  ggplot(data, aes(y = label)) +
    geom_col(aes(x = limit), fill = "#e9edf3", width = .55) +
    geom_col(aes(x = estimate), fill = blue, width = .55) +
    geom_text(aes(x = limit, label = value), hjust = -0.16, size = 3.35, colour = ink) +
    scale_x_continuous(limits = c(0, limit * 1.20), expand = expansion(mult = c(0, 0))) +
    labs(x = NULL, y = NULL) + plot_theme +
    theme(panel.grid = element_blank(), axis.text.x = element_blank(), axis.ticks = element_blank(),
          axis.text.y = element_text(colour = ink, size = 10), plot.margin = margin(3, 5, 3, 3))
}

workforce_trend <- function() {
  ggplot(workforce, aes(year, estimate)) +
    geom_line(colour = blue, linewidth = .9) +
    geom_errorbar(data = workforce[!is.na(workforce$lo), ], aes(ymin = lo, ymax = hi), width = .13, colour = blue) +
    geom_point(colour = blue, size = 2.7) +
    scale_x_continuous(breaks = workforce$year) +
    scale_y_continuous(limits = c(0, NA), labels = function(x) fmt(x), expand = expansion(mult = c(0, .08))) +
    labs(x = NULL, y = NULL) + plot_theme + theme(panel.grid.major.x = element_blank())
}

setting_chart <- function() {
  if (anyNA(setting$share)) return(NULL)
  # Use a common reference year; the state component is the arithmetic remainder.
  data <- transform(setting, label = factor(label, levels = c("Local", "State")))
  ggplot(data, aes(x = share, y = "", fill = label)) +
    geom_col(position = position_stack(reverse = TRUE), width = .75) +
    geom_text(aes(label = paste0("≈", round(share), "% ", label)),
              position = position_stack(vjust = .5, reverse = TRUE), colour = "white", size = 4) +
    scale_fill_manual(values = c(Local = blue, State = gold)) +
    scale_x_continuous(limits = c(0, 100), expand = expansion(mult = 0)) +
    theme_void() + theme(legend.position = "none", plot.margin = margin(5, 2, 5, 2))
}

# Generate accessible static KPI markup from R; no browser-side calculations.
kpis <- function(labels, values, details) {
  stopifnot(length(labels) == length(values), length(values) == length(details))
  t <- htmltools::tags
  cards <- lapply(seq_along(labels), function(i) {
    t$div(class = "kpi", t$div(class = "kpi-label", labels[i]),
          t$div(class = "kpi-number", values[i]), t$div(class = "kpi-detail", details[i]))
  })
  knitr::asis_output(as.character(t$div(class = "kpis", htmltools::tagList(cards))))
}

# Data URI downloads are constructed during render, so the CSV buttons do not
# require a server, external files or an additional JavaScript application.
downloads <- function(files, labels) {
  t <- htmltools::tags
  links <- Map(function(file, label) {
    uri <- paste0("data:text/csv;base64,", base64enc::base64encode(file))
    t$a(class = "download-link", href = uri, download = basename(file), label)
  }, files, labels)
  knitr::asis_output(as.character(t$div(class = "download-row", htmltools::tagList(links))))
}
