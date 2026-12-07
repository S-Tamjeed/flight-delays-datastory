# Shared look for every chart, so report, slides and dashboard match.
# Source this at the top of each page: source("R/theme.R")

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
})

story_accent  <- "#C8553D"   # the thing the story is about
story_good    <- "#2A7F86"   # "good news" (e.g. the best time to fly)
story_context <- "#B8BDC2"   # everything else

theme_story <- function(base_size = 14) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.title    = element_text(face = "bold", size = rel(1.15)),
      plot.subtitle = element_text(colour = "grey35", margin = margin(b = 10)),
      plot.caption  = element_text(colour = "grey50", hjust = 0, size = rel(0.75)),
      panel.grid.minor   = element_blank(),
      panel.grid.major.x = element_blank(),
      legend.position = "none"   # prefer direct labels over legends
    )
}

theme_set(theme_story())

source_caption <- "Data: US Bureau of Transportation Statistics via R package nycflights13. All flights departing New York City (JFK, LGA, EWR) in 2013."

pct <- scales::label_percent(accuracy = 1)

# Load the processed data (created by R/01_prepare_data.R)
load_flights <- function() readRDS("data/processed/flights_clean.rds")

# Flights that actually arrived (late is defined)
arrived <- function(d) filter(d, !is.na(late))
