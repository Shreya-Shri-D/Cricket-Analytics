# Cricket regression analysis (R)

This folder contains a single R script that reproduces your coursework workflow: **simple linear regression** on yearly batting/bowling averages, **IPL 2023** bar and pie charts, **multiple regression** on squad statistics, and a **combined player shortlist**.

## Files

| File | Description |
|------|-------------|
| `cricket_regression_analysis.R` | Main script — run this in R or RStudio. |
| `README.md` | This file. |

The previous script name `R FINAL PACKAGE NEW.R` has been replaced by `cricket_regression_analysis.R` (same logic, clearer layout).

## Required R packages

Install once (in R):

```r
install.packages(c("readxl", "plotrix", "scatterplot3d"))
```

## Data files (Excel on your Desktop)

By default the script reads from **your user Desktop** (`~/Desktop`). To use another folder, set the environment variable before starting R:

```r
Sys.setenv(CRICKET_DATA_DIR = "/path/to/your/excel/folder")
```

Expected filenames (same as in the original project):

**Batting trends:** `virat.xlsx`, `shubmangill.xlsx`, `fafduplesis.xlsx`, `dhoni.xlsx` — columns `year`, `avg`.

**Bowling trends:** `shami.xlsx`, `rashid.xlsx`, `bumrah.xlsx`, `chahal.xlsx` — columns `YEAR`, `AVE`.

**IPL:** `iplbat.xlsx` (columns include `Player`, `six`, `four`, `Avg`), `iplball.xlsx` (`Player`, `Avg`).

**Squad model:** `BATTER_STATS.xlsx` — columns used include `AVERAGE`, `STRIKERATE`, `RUNS`, `MATCHES`, `WKTS`, `BOWLINGAVERAGE`, `PLAYERS`.

## How to run

1. Put the Excel files on the Desktop (or set `CRICKET_DATA_DIR`).
2. In RStudio: **File → Open** `cricket_regression_analysis.R`, then **Source** (or run line by line).

Or in a terminal:

```bash
Rscript cricket_regression_analysis.R
```

Plots open in the **R graphics device**; `View()` opens data frames in RStudio when interactive.

## Notes

- Batting regression summary printed as **STRIKERATE** and **RUNS** (not “MATCHES”), matching `lm(AVERAGE ~ STRIKERATE + RUNS, ...)`.
- Bowling trend plots use **distinct** year/avg variables inside helpers so earlier batting objects are not overwritten.
- IPL **batting** top 3 uses **highest** numeric averages; **bowling** uses **lowest** averages (better bowling figures).
# Cricket-Analytics
# Cricket-Analytics
