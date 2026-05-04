# =============================================================================
# Cricket statistics — linear & multiple regression + IPL / squad summary
# =============================================================================
# Place Excel files on your Desktop (or set CRICKET_DATA_DIR to another folder).
# Required packages: readxl, plotrix, scatterplot3d

library(readxl)
library(plotrix)
library(scatterplot3d)

DATA_DIR <- Sys.getenv("CRICKET_DATA_DIR", unset = file.path(Sys.getenv("HOME"), "Desktop"))

read_sheet <- function(filename) {
  readxl::read_excel(file.path(DATA_DIR, filename))
}

# --- helpers: year vs average (avoids reusing y1 / y2 / y3 across sections) ----

plot_batting_trend <- function(file, title) {
  d <- read_sheet(file)
  fit <- lm(avg ~ year, data = d)
  plot(d$year, d$avg,
    main = title, xlab = "Year", ylab = "Batting Average",
    col = "red", pch = 16
  )
  abline(fit)
  invisible(fit)
}

plot_bowling_trend <- function(file, title) {
  d <- read_sheet(file)
  fit <- lm(AVE ~ YEAR, data = d)
  plot(d$YEAR, d$AVE,
    main = title, xlab = "Year", ylab = "Bowling Average",
    col = "blue", pch = 16
  )
  abline(fit)
  invisible(fit)
}

# =============================================================================
# 1. Batting — yearly average vs year (simple linear regression)
# =============================================================================

plot_batting_trend("virat.xlsx", "Virat Kohli's Batting Performance Over the Years")
plot_batting_trend("shubmangill.xlsx", "Shubman Gill's Batting Performance Over the Years")
plot_batting_trend("fafduplesis.xlsx", "Faf Du Plesis's Batting Performance Over the Years")
plot_batting_trend("dhoni.xlsx", "M.S Dhoni's Batting Performance Over the Years")

# =============================================================================
# 2. Bowling — yearly bowling average vs year
# =============================================================================

plot_bowling_trend("shami.xlsx", "Mohammed Shami's Bowling Performance Over the Years")
plot_bowling_trend("rashid.xlsx", "Rashid Khan's Bowling Performance Over the Years")
plot_bowling_trend("bumrah.xlsx", "Jasprit Bumrah's Bowling Performance Over the Years")
plot_bowling_trend("chahal.xlsx", "Yuzvendra Chahal's Bowling Performance Over the Years")

# =============================================================================
# 3. IPL 2023 — batting & bowling visuals
# =============================================================================

ipl_bat <- read_sheet("iplbat.xlsx")
View(ipl_bat)

hun <- ipl_bat$six
names(hun) <- ipl_bat$Player
pie(hun, labels = names(hun), main = "Sixes by Players")

hun1 <- ipl_bat$four
names(hun1) <- ipl_bat$Player
pie(hun1, labels = names(hun1), main = "Fours by Players")

barplot(
  height = ipl_bat$Avg,
  names.arg = ipl_bat$Player,
  main = "IPL 2023 BATTING PERFORMANCE",
  las = 2,
  cex.names = 0.9,
  col = "blue"
)

ipl_ball <- read_sheet("iplball.xlsx")
View(ipl_ball)

barplot(
  height = ipl_ball$Avg,
  names.arg = ipl_ball$Player,
  main = "IPL 2023 BOWLING PERFORMANCE",
  las = 2,
  cex.names = 0.9,
  col = "blue"
)

# =============================================================================
# 4. World Cup–style selection — multiple regression on ODI stats
# =============================================================================

STATS <- read_sheet("BATTER_STATS.xlsx")
View(STATS)

# 4a) Batting model: AVERAGE ~ STRIKERATE + RUNS
model_bat <- lm(AVERAGE ~ STRIKERATE + RUNS, data = STATS)
coeff_bat <- coef(model_bat)

print("Batting multiple regression equation (AVERAGE ~ STRIKERATE + RUNS):")
print(paste0(
  "y = ", coeff_bat[["STRIKERATE"]], " * (STRIKERATE) + ",
  coeff_bat[["RUNS"]], " * (RUNS) + ", coeff_bat[["(Intercept)"]]
))

s3d_bat <- with(STATS, scatterplot3d(STRIKERATE, RUNS, AVERAGE, pch = 16, highlight.3d = TRUE, angle = 60))
s3d_bat$plane3d(model_bat)

STATS$PERFORMANCE <- predict(model_bat, newdata = STATS)

barplot(
  STATS$PERFORMANCE,
  ylab = "PERFORMANCE",
  main = "BATTING PERFORMANCE OF EACH INDIAN TEAM PLAYER OF WORLDCUP 2019",
  names.arg = STATS$PLAYERS,
  col = "blue",
  ylim = c(0, 100),
  xlim = c(0, 19),
  las = 2,
  cex.names = 0.9,
  width = 1
)

BATTING <- as.list(STATS$PERFORMANCE)
names(BATTING) <- STATS$PLAYERS
BATTING <- BATTING[rev(order(unlist(BATTING)))]
BATTING <- BATTING[1:5]

# 4b) Bowling model: BOWLINGAVERAGE ~ MATCHES + WKTS
model_bowl <- lm(BOWLINGAVERAGE ~ MATCHES + WKTS, data = STATS)
coeff_bowl <- coef(model_bowl)

print("Bowling multiple regression equation (BOWLINGAVERAGE ~ MATCHES + WKTS):")
print(paste0(
  "y = ", coeff_bowl[["MATCHES"]], " * (MATCHES) + ",
  coeff_bowl[["WKTS"]], " * (WICKETS) + ", coeff_bowl[["(Intercept)"]]
))

s3d_bowl <- with(STATS, scatterplot3d(MATCHES, WKTS, BOWLINGAVERAGE, pch = 16, highlight.3d = TRUE, angle = 60))
s3d_bowl$plane3d(model_bowl)

STATS$BOWLING_PERFORMANCE <- predict(model_bowl, newdata = STATS)

barplot(
  STATS$BOWLING_PERFORMANCE,
  ylab = "BOWLING_PERFORMANCE",
  main = "BOWLING PERFORMANCE OF EACH INDIAN PLAYER OF WORLDCUP 2019",
  names.arg = STATS$PLAYERS,
  col = "blue",
  ylim = c(0, 100),
  xlim = c(0, 19),
  las = 2,
  cex.names = 0.9,
  width = 1
)

BOWLING <- as.list(STATS$BOWLING_PERFORMANCE)
names(BOWLING) <- STATS$PLAYERS
BOWLING <- BOWLING[rev(order(unlist(BOWLING)))]
BOWLING <- BOWLING[1:6]

TEAM <- union(names(BATTING), names(BOWLING))

# --- IPL form picks (rank by numeric average, not string order) ---
ipl_batting <- c(
  "Gill" = 59.33, "Jaiswal" = 48.08, "S.Yadav" = 43.21,
  "R.Gaikwad" = 42.14, "Rinku Singh" = 59.25, "I. Kishan" = 30.27,
  "Shivam Dube" = 38.00
)
o_bat <- order(as.numeric(ipl_batting), decreasing = TRUE)
ipl_batting <- names(ipl_batting)[o_bat][1:3]

ipl_bowling <- c(
  "Varun" = 21.45, "M. Siraj" = 19.78, "Arshdeep" = 29.00,
  "R. Bishnoi" = 24.43, "H. Patel" = 32.42, "R. Ashwin" = 26.28
)
o_bowl <- order(as.numeric(ipl_bowling), decreasing = FALSE)
ipl_bowling <- names(ipl_bowling)[o_bowl][1:3]

TEAM <- union(TEAM, ipl_batting)
TEAM <- union(TEAM, ipl_bowling)

# =============================================================================
# 5. Final merged shortlist
# =============================================================================

print("FINAL TEAM FOR WORLD CUP 2023!!!")
for (nm in TEAM) {
  print(nm)
}
