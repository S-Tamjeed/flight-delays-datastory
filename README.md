# The Early Bird Catches the Plane

When should you fly out of New York if you hate waiting? A data story about 336,000 flights from 2013.

Data story for **MDSSB-MET-03 Visual Communication and Data Story-telling** (Constructor University, Fall 2026).

Team: Syed Tamjeed (Tsyed@constructor.university) · Syed Arshan (Asyed@constructor.university)

🌐 Website: https://YOUR-ORG.github.io/YOUR-REPO/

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
