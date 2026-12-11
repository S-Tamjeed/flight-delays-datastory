# The Early Bird Catches the Plane

When should you fly out of New York if you hate waiting? A data story about 336,000 flights from 2013.

Data story for **MDSSB-MET-03 Visual Communication and Data Story-telling** (Constructor University, Fall 2026).

Team: Syed Tamjeed (Tsyed@constructor.university) · Syed Arshan (Asyed@constructor.university)

🌐 Website: https://s-tamjeed.github.io/flight-delays-datastory/

## About this project

Everyone who flies has waited at a gate for a delayed flight. Is that just bad luck, or can travellers see it coming? This data story answers that question using every one of the 336,776 flights that departed New York City's three main airports (JFK, LaGuardia and Newark) in 2013, combined with hourly weather records from each airport.

A flight counts as late when it arrives more than 15 minutes after its scheduled time, the official definition used in the United States. Overall, about one flight in four was late, even though more than half of all flights actually landed early.

The story is built around three questions. First, timing: how does the risk of a late arrival change over the day? Delays pile up from morning to night: 11% of flights scheduled at 6 am arrived late, compared with 37% at 9 pm. Second, season and weather: September was the calmest month (13% late), June, July and December were the worst, and rain at take-off more than doubled the risk, from 22% to 48%. Third, airlines and the best time slot: the best airlines were late on about 18% of flights and the worst on 31%, but the time slot matters even more. Early-morning flights in autumn were late only 8% of the time, while summer and December evenings reached 47%.

The project is a Quarto website with four parts: a written report in news-article style for non-experts, a slide deck for the class presentation, an interactive dashboard for exploring airports and airlines, and a technical appendix with methods, limitations and fully reproducible R code.

The data come from the US Bureau of Transportation Statistics via the R package nycflights13. The project was created by Syed Tamjeed and Syed Arshan for the course Visual Communication and Data Storytelling at Constructor University (Fall 2026).

## Structure

| File | What it is |
|---|---|
| `index.qmd` | Landing page |
| `report.qmd` | Written report (news-article form) — code hidden |
| `slides.qmd` | Slide deck (revealjs) for the presentation |
| `dashboard.qmd` | Optional interactive exploration |
| `appendix.qmd` | Data source, methods, code, reproducibility |
| `R/01_prepare_data.R` | Raw → processed data |
| `R/theme.R` | Shared chart theme and colours |
| `R/charts.R` | Chart functions used by report, slides and dashboard |
| `data/processed/` | Cleaned data (raw data comes from the nycflights13 package) |
| `docs/` | Rendered website (served by GitHub Pages) |

## Reproduce

Requires [Quarto](https://quarto.org) and R with `nycflights13`, `ggplot2`, `dplyr`, `forcats`, `scales`, `knitr`, `rmarkdown`.

```sh
Rscript R/01_prepare_data.R
quarto render
quarto preview      # live preview while writing
```

If the project folder has a very long path on Windows and Quarto fails with
"unable to open database file", run `.\render.ps1` instead of `quarto render`.

Note: the dashboard's interactive charts need a web server (GitHub Pages or `quarto preview`);
opening `docs/dashboard.html` by double-click will not run them.

## Publish

Render, commit `docs/`, push. Then on GitHub: **Settings → Pages → Deploy from a branch → `main` / `/docs`**.
