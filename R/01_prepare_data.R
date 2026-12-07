# Data preparation: raw -> processed
# Run once from the project root:  Rscript R/01_prepare_data.R
#
# Source: R package {nycflights13} (Wickham 2021), which contains all flights
# that departed from New York City airports (JFK, LGA, EWR) in 2013, taken from
# the US Bureau of Transportation Statistics, plus hourly weather (ASOS stations).
# install.packages("nycflights13") if needed.

library(dplyr)
library(nycflights13)

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)

# A flight counts as "late" if it arrives more than 15 minutes after schedule.
# This is the official US definition of an on-time flight (FAA / BTS).
late_threshold <- 15

airport_names <- c(
  EWR = "Newark",
  JFK = "JFK",
  LGA = "LaGuardia"
)

flights_clean <- flights |>
  left_join(airlines, by = "carrier") |>
  left_join(
    weather |> select(origin, time_hour, precip, visib, wind_speed),
    by = c("origin", "time_hour")
  ) |>
  mutate(
    cancelled = is.na(dep_time),                    # never departed
    late      = arr_delay > late_threshold,         # NA if cancelled / diverted
    airline   = sub(" (Inc\\.|Co\\.|Corporation)$", "", name),
    airport   = airport_names[origin],
    month     = factor(month.abb[month], levels = month.abb),
    # POSIXlt wday: 0 = Sunday. Not using weekdays(), which depends on the system language.
    weekday   = factor(c("Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat")[as.POSIXlt(time_hour)$wday + 1],
                       levels = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")),
    rain      = precip > 0
  ) |>
  select(
    date = time_hour, month, weekday,
    hour,                                           # scheduled departure hour
    airport, airline, dest,
    dep_delay, arr_delay, late, cancelled,
    rain, visib, wind_speed
  )

saveRDS(flights_clean, "data/processed/flights_clean.rds")
message("Wrote ", nrow(flights_clean), " flights to data/processed/flights_clean.rds")
