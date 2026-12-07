# Chart functions shared by report.qmd, slides.qmd and dashboard.qmd.
# Each takes the processed flights data and returns a ggplot object.
# Titles/subtitles are added on the page, because report and slides word them differently.

source("R/theme.R")

hour_label <- function(h) {
  ifelse(h == 12, "noon",
         ifelse(h < 12, paste(h, "am"), paste(h - 12, "pm")))
}

# 1. How late are flights? -----------------------------------------------------
plot_delay_distribution <- function(d) {
  a <- arrived(d)
  share_early <- mean(a$arr_delay < 0)
  share_late  <- mean(a$late)

  a |>
    filter(arr_delay >= -60, arr_delay <= 180) |>
    ggplot(aes(arr_delay, fill = arr_delay > 15)) +
    geom_histogram(binwidth = 5, boundary = 15, colour = "white", linewidth = 0.2) +
    geom_vline(xintercept = 15, linetype = "dashed", colour = "grey30") +
    annotate("text", x = -55, y = Inf, vjust = 1.5, hjust = 0, size = 4.5,
             label = paste0(pct(share_early), " arrive\nearly")) +
    annotate("text", x = 60, y = Inf, vjust = 1.5, hjust = 0, size = 4.5,
             colour = story_accent, fontface = "bold",
             label = paste0(pct(share_late), " arrive more than\n15 minutes late")) +
    scale_fill_manual(values = c(`FALSE` = story_context, `TRUE` = story_accent)) +
    scale_x_continuous(breaks = seq(-60, 180, 30),
                       labels = function(x) paste(x, "min")) +
    scale_y_continuous(labels = scales::label_comma()) +
    labs(x = "Arrival compared with schedule", y = "Flights")
}

# 2. Time of day ---------------------------------------------------------------
late_by_hour <- function(d) {
  arrived(d) |>
    filter(hour >= 5, hour <= 21) |>
    group_by(hour) |>
    summarise(late = mean(late), n = n(), .groups = "drop")
}

plot_by_hour <- function(d) {
  h <- late_by_hour(d)
  ends <- filter(h, hour %in% c(6, 21))
  h |>
    ggplot(aes(hour, late, fill = hour <= 7)) +
    geom_col(width = 0.8) +
    geom_text(data = ends, aes(label = pct(late)), vjust = -0.5,
              fontface = "bold", size = 5) +
    scale_fill_manual(values = c(`FALSE` = story_context, `TRUE` = story_good)) +
    scale_x_continuous(breaks = seq(6, 20, 2), labels = hour_label) +
    scale_y_continuous(labels = pct, expand = expansion(mult = c(0, 0.1))) +
    labs(x = "Scheduled departure time", y = "Share of flights arriving late")
}

# 3. Season --------------------------------------------------------------------
late_by_month <- function(d) {
  arrived(d) |>
    group_by(month) |>
    summarise(late = mean(late), .groups = "drop")
}

plot_by_month <- function(d) {
  late_by_month(d) |>
    mutate(group = case_when(
      month %in% c("Sep", "Oct", "Nov") ~ "good",
      month %in% c("Jun", "Jul", "Dec") ~ "bad",
      TRUE ~ "other"
    )) |>
    ggplot(aes(month, late, fill = group)) +
    geom_col(width = 0.75) +
    geom_text(aes(label = pct(late)), vjust = -0.5, size = 4) +
    scale_fill_manual(values = c(good = story_good, bad = story_accent, other = story_context)) +
    scale_y_continuous(labels = pct, expand = expansion(mult = c(0, 0.1))) +
    labs(x = NULL, y = "Share of flights arriving late")
}

# 4. Weather -------------------------------------------------------------------
late_by_rain <- function(d) {
  arrived(d) |>
    filter(!is.na(rain)) |>
    mutate(condition = if_else(rain, "Raining at take-off hour", "Dry at take-off hour")) |>
    group_by(condition, rain) |>
    summarise(late = mean(late), n = n(), .groups = "drop")
}

plot_rain <- function(d) {
  late_by_rain(d) |>
    ggplot(aes(late, reorder(condition, late), fill = rain)) +
    geom_col(width = 0.6) +
    geom_text(aes(label = pct(late)), hjust = -0.2, fontface = "bold", size = 6) +
    scale_fill_manual(values = c(`FALSE` = story_context, `TRUE` = story_accent)) +
    scale_x_continuous(labels = pct, limits = c(0, 0.6), expand = c(0, 0)) +
    labs(x = "Share of flights arriving late", y = NULL) +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(colour = "grey90"))
}

# 5. Airlines ------------------------------------------------------------------
late_by_airline <- function(d, min_flights = 5000) {
  arrived(d) |>
    group_by(airline) |>
    summarise(late = mean(late), n = n(), .groups = "drop") |>
    filter(n >= min_flights) |>
    mutate(rank = case_when(
      late < 0.20 ~ "best",    # four airlines are tied around 18%
      late > 0.30 ~ "worst",
      TRUE ~ "other"
    ))
}

plot_airlines <- function(d) {
  late_by_airline(d) |>
    ggplot(aes(late, reorder(airline, -late), colour = rank)) +
    geom_segment(aes(x = 0, xend = late, yend = reorder(airline, -late)), linewidth = 1) +
    geom_point(size = 4) +
    geom_text(aes(label = pct(late)), hjust = -0.5, size = 4) +
    scale_colour_manual(values = c(best = story_good, worst = story_accent, other = "grey55")) +
    scale_x_continuous(labels = pct, limits = c(0, 0.37), expand = c(0, 0)) +
    labs(x = "Share of flights arriving late", y = NULL) +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(colour = "grey90"))
}

# 6. Best and worst slots: month x hour ----------------------------------------
plot_heatmap <- function(d) {
  arrived(d) |>
    filter(hour >= 6, hour <= 21) |>
    group_by(month, hour) |>
    summarise(late = mean(late), .groups = "drop") |>
    ggplot(aes(hour, forcats::fct_rev(month), fill = late)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    scale_fill_gradient(low = "#F4F6F7", high = story_accent, labels = pct,
                        name = "Share late") +
    scale_x_continuous(breaks = seq(6, 21, 3), labels = hour_label, expand = c(0, 0)) +
    labs(x = "Scheduled departure time", y = NULL) +
    theme(legend.position = "right", panel.grid = element_blank())
}
