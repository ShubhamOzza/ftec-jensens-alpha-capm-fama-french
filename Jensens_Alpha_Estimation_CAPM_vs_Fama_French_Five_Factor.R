#############################################################################
# Jensen's Alpha Estimation: CAPM vs. Fama-French Five-Factor Model
#
# Author:      Shubham Oza
# Submission:  Individual submission (solo project; no group members)
# Course use:  Homework 2 - Financial Econometrics / Quantitative Finance
#
# PURPOSE
#   This script studies whether a diversified set of 20 real, liquid
#   equities and funds earns a statistically significant positive Jensen's
#   alpha, i.e. whether they systematically "beat the market" after
#   controlling for risk. We:
#     1. Download 5 years of monthly adjusted price data for 20 assets and
#        the S&P 500 market index, plus the Fama-French 5-factor monthly
#        data set (which also supplies the 1-month T-bill / risk-free rate).
#     2. Perform exploratory data analysis (EDA) on monthly returns.
#     3. Estimate Jensen's alpha for every asset under two models:
#          (a) the market model / CAPM  : (Ri - Rf) = a + b*(Rm - Rf) + e
#          (b) the Fama-French 5-factor : (Ri - Rf) = a + b*MktRF + s*SMB
#                                          + h*HML + r*RMW + c*CMA + e
#     4. Build a histogram of the alpha t-ratios for each model.
#     5. Count how many assets show a significant positive alpha at the 5%
#        level under each model.
#
# All data are downloaded live from Yahoo Finance (via quantmod) and the
# Ken French Data Library (Dartmouth). No fabricated or hard-coded numbers
# are used; every statistic printed/saved is computed from the downloaded
# data at run time.
#############################################################################

## ------------------------------------------------------------------------
## 0. SETUP
## ------------------------------------------------------------------------

required_pkgs <- c("quantmod", "xts", "zoo", "TTR", "ggplot2")
invisible(lapply(required_pkgs, library, character.only = TRUE))

set.seed(42)  # reproducibility for any randomized steps

# Resolve paths relative to this script so the project is self-contained
get_script_dir <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) > 0) return(dirname(normalizePath(sub("^--file=", "", file_arg[1]))))
  getwd()
}
script_dir <- get_script_dir()
out_dir <- file.path(script_dir, "outputs")
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

# Colour tokens (dataviz palette: categorical slot 1 = blue, diverging blue/red)
COL_BLUE   <- "#2a78d6"
COL_RED    <- "#e34948"
COL_GRID   <- "#e1e0d9"
COL_MUTED  <- "#898781"
COL_INK    <- "#0b0b0b"
COL_NEUTRAL<- "#f0efec"

## ------------------------------------------------------------------------
## 1. UNIVERSE DEFINITION
## ------------------------------------------------------------------------
# 20 well-diversified, liquid, real tickers spanning technology, financials,
# energy, healthcare, consumer staples, industrials, utilities, REITs, and
# mutual funds (one passive index fund, one actively managed fund), so the
# "different types of financial assets" requirement is satisfied.

universe <- data.frame(
  ticker = c("AAPL","MSFT","GOOGL","AMZN","JPM","BAC","XOM","CVX","JNJ","UNH",
             "PG","KO","HON","NEE","DUK","O","PLD","VFIAX","FCNTX","VZ"),
  sector = c("Technology","Technology","Technology","Consumer Discretionary",
             "Financials","Financials","Energy","Energy","Healthcare","Healthcare",
             "Consumer Staples","Consumer Staples","Industrials","Utilities","Utilities",
             "REIT","REIT","Index Mutual Fund","Active Mutual Fund","Telecom"),
  stringsAsFactors = FALSE
)
tickers <- universe$ticker

market_ticker <- "^GSPC"   # S&P 500, used as the market index

# Most recent 5 full calendar years of monthly data available at run time
from_date <- "2021-01-01"
to_date   <- "2025-12-31"

cat("=========================================================\n")
cat("Jensen's Alpha Estimation - CAPM vs Fama-French 5-Factor\n")
cat("Author: Shubham Oza (individual submission)\n")
cat("Universe: 20 assets +", market_ticker, "| Period:", from_date, "to", to_date, "\n")
cat("=========================================================\n\n")

## ------------------------------------------------------------------------
## 2. DOWNLOAD MONTHLY ADJUSTED PRICES
## ------------------------------------------------------------------------

get_adj_prices <- function(ticker, from, to) {
  x  <- getSymbols(ticker, src = "yahoo", from = from, to = to,
                    periodicity = "monthly", auto.assign = FALSE)
  ad <- Ad(x)
  colnames(ad) <- gsub("\\^", "", ticker)
  ad
}

cat("Downloading monthly adjusted prices from Yahoo Finance ...\n")
price_list <- lapply(tickers, get_adj_prices, from = from_date, to = to_date)
prices     <- Reduce(merge, price_list)
colnames(prices) <- tickers

market_prices <- get_adj_prices(market_ticker, from_date, to_date)
colnames(market_prices) <- "SP500"

cat("  Downloaded", ncol(prices), "asset series and the market index.\n")
cat("  Sample: ", nrow(prices), "monthly price observations,",
    as.character(index(prices)[1]), "to", as.character(index(prices)[nrow(prices)]), "\n\n")

## ------------------------------------------------------------------------
## 3. COMPUTE MONTHLY SIMPLE RETURNS
## ------------------------------------------------------------------------

asset_returns  <- na.omit(ROC(prices, n = 1, type = "discrete"))
market_returns <- na.omit(ROC(market_prices, n = 1, type = "discrete"))

## ------------------------------------------------------------------------
## 4. DOWNLOAD FAMA-FRENCH 5-FACTOR MONTHLY DATA (includes RF = T-bill rate)
## ------------------------------------------------------------------------

read_ff_monthly <- function(url) {
  tmp_zip <- tempfile(fileext = ".zip")
  download.file(url, tmp_zip, mode = "wb", quiet = TRUE)
  csv_path <- unzip(tmp_zip, exdir = tempdir())[1]
  raw_lines <- readLines(csv_path)

  header_idx <- grep("^,", raw_lines)[1]           # first line starting ",Mkt-RF..."
  blank_idx  <- which(raw_lines == "")
  end_idx    <- min(blank_idx[blank_idx > header_idx]) - 1

  df <- read.csv(text = raw_lines[header_idx:end_idx], stringsAsFactors = FALSE)
  names(df)[1] <- "Date"
  df <- df[grepl("^\\s*[0-9]{6}\\s*$", df$Date), ]   # keep monthly (YYYYMM) rows only
  df$Date <- trimws(df$Date)
  df$YearMon <- as.yearmon(df$Date, "%Y%m")

  factor_cols <- setdiff(names(df), c("Date", "YearMon"))
  for (cl in factor_cols) df[[cl]] <- as.numeric(df[[cl]]) / 100  # percent -> decimal
  df[, c("YearMon", factor_cols)]
}

cat("Downloading Fama-French 5-factor monthly data (Dartmouth data library) ...\n")
ff5_url <- "https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/ftp/F-F_Research_Data_5_Factors_2x3_CSV.zip"
ff5 <- read_ff_monthly(ff5_url)
names(ff5)[names(ff5) == "Mkt.RF"] <- "MktRF"
cat("  FF5 factors loaded:", paste(names(ff5)[-1], collapse = ", "), "\n\n")

## ------------------------------------------------------------------------
## 5. MERGE RETURNS WITH FACTORS (inner join on year-month)
## ------------------------------------------------------------------------

ret_df <- data.frame(YearMon = as.yearmon(index(asset_returns)), coredata(asset_returns))
mkt_df <- data.frame(YearMon = as.yearmon(index(market_returns)), Rm = as.numeric(market_returns))

merged <- merge(ret_df, mkt_df, by = "YearMon")
merged <- merge(merged, ff5, by = "YearMon")
merged <- merged[order(merged$YearMon), ]

cat("Merged analysis sample:", nrow(merged), "monthly observations (",
    as.character(min(merged$YearMon)), "to", as.character(max(merged$YearMon)), ")\n\n")

write.csv(merged, file.path(out_dir, "merged_monthly_dataset.csv"), row.names = FALSE)

## ------------------------------------------------------------------------
## 6. EXPLORATORY DATA ANALYSIS (EDA)
## ------------------------------------------------------------------------

cat("=== 6. Exploratory Data Analysis ===\n")

# --- 6.1 Descriptive statistics -------------------------------------------
skewness <- function(x) { m <- mean(x); s <- sd(x); mean((x - m)^3) / s^3 }
kurtosis <- function(x) { m <- mean(x); s <- sd(x); mean((x - m)^4) / s^4 - 3 }  # excess kurtosis

desc_stats <- t(sapply(tickers, function(tk) {
  x <- merged[[tk]]
  c(Mean = mean(x), Median = median(x), SD = sd(x), Min = min(x), Max = max(x),
    Skewness = skewness(x), ExcessKurtosis = kurtosis(x))
}))
desc_stats <- round(desc_stats, 4)
print(desc_stats)
write.csv(desc_stats, file.path(out_dir, "descriptive_statistics.csv"))
cat("\nSaved: outputs/descriptive_statistics.csv\n\n")

# --- 6.2 Histograms with fitted normal curve overlay (small multiples) ----
png(file.path(out_dir, "histograms_returns.png"), width = 1600, height = 1400, res = 150)
par(mfrow = c(4, 5), mar = c(2.5, 2.5, 2, 1))
for (tk in tickers) {
  x <- merged[[tk]]
  mu <- mean(x); sigma <- sd(x)
  hist(x, breaks = 10, col = COL_BLUE, border = "white", main = tk,
       xlab = "", ylab = "", freq = FALSE, cex.main = 0.95)
  curve(dnorm(x, mean = mu, sd = sigma), add = TRUE, col = COL_RED, lwd = 2)
}
dev.off()
cat("Saved: outputs/histograms_returns.png (20-panel histogram + fitted normal curve)\n")

# --- 6.3 Density (distribution) curves: empirical vs normal, small multiples
png(file.path(out_dir, "density_curves_returns.png"), width = 1600, height = 1400, res = 150)
par(mfrow = c(4, 5), mar = c(2.5, 2.5, 2, 1))
for (tk in tickers) {
  x <- merged[[tk]]
  mu <- mean(x); sigma <- sd(x)
  d <- density(x)
  plot(d, main = tk, col = COL_BLUE, lwd = 2, xlab = "", ylab = "", cex.main = 0.95)
  curve(dnorm(x, mean = mu, sd = sigma), add = TRUE, col = COL_RED, lwd = 2, lty = 2)
}
dev.off()
cat("Saved: outputs/density_curves_returns.png (empirical density, solid blue, vs normal, dashed red)\n")

# --- 6.4 Boxplot across all 20 assets --------------------------------------
ord <- order(sapply(tickers, function(tk) mean(merged[[tk]])), decreasing = TRUE)
png(file.path(out_dir, "boxplot_returns.png"), width = 1600, height = 900, res = 150)
par(mar = c(6, 4, 3, 1))
boxplot(merged[, tickers[ord]], col = COL_BLUE, border = COL_INK, outline = TRUE,
        las = 2, ylab = "Monthly Return", main = "Distribution of Monthly Returns by Asset")
abline(h = 0, col = COL_MUTED, lty = 2)
dev.off()
cat("Saved: outputs/boxplot_returns.png\n")

# --- 6.5 Correlation analysis ----------------------------------------------
cor_mat <- cor(merged[, tickers])
write.csv(round(cor_mat, 4), file.path(out_dir, "correlation_matrix.csv"))

cor_long <- data.frame(
  Var1 = rep(tickers, times = length(tickers)),
  Var2 = rep(tickers, each  = length(tickers)),
  Correlation = as.vector(cor_mat)
)
cor_long$Var1 <- factor(cor_long$Var1, levels = tickers)
cor_long$Var2 <- factor(cor_long$Var2, levels = rev(tickers))

heatmap_plot <- ggplot(cor_long, aes(x = Var1, y = Var2, fill = Correlation)) +
  geom_tile(color = "white") +
  scale_fill_gradient2(low = COL_RED, mid = COL_NEUTRAL, high = COL_BLUE,
                        midpoint = 0, limits = c(-1, 1)) +
  geom_text(aes(label = sprintf("%.2f", Correlation)), size = 2.2, color = COL_INK) +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1),
        panel.grid = element_blank()) +
  labs(title = "Correlation Matrix of Monthly Returns (20 Assets)", x = NULL, y = NULL)

ggsave(file.path(out_dir, "correlation_heatmap.png"), heatmap_plot, width = 10, height = 9, dpi = 150)
cat("Saved: outputs/correlation_matrix.csv and outputs/correlation_heatmap.png\n\n")

## ------------------------------------------------------------------------
## 7. JENSEN'S ALPHA: MARKET MODEL (CAPM) AND FAMA-FRENCH 5-FACTOR
## ------------------------------------------------------------------------

cat("=== 7. Jensen's Alpha Regressions ===\n\n")

merged$MktRF_excess <- merged$Rm - merged$RF  # market excess return

capm_results <- data.frame()
ff5_results  <- data.frame()

for (tk in tickers) {
  excess_ret <- merged[[tk]] - merged$RF

  # (a) Market model / CAPM: excess return regressed on market excess return
  capm_fit <- lm(excess_ret ~ MktRF_excess, data = merged)
  cs <- summary(capm_fit)$coefficients
  capm_results <- rbind(capm_results, data.frame(
    Ticker = tk,
    Alpha = cs["(Intercept)", "Estimate"],
    Alpha_SE = cs["(Intercept)", "Std. Error"],
    Alpha_t = cs["(Intercept)", "t value"],
    Alpha_p = cs["(Intercept)", "Pr(>|t|)"],
    Beta = cs["MktRF_excess", "Estimate"],
    R2 = summary(capm_fit)$r.squared
  ))

  # (b) Fama-French 5-factor model
  ff5_fit <- lm(excess_ret ~ MktRF + SMB + HML + RMW + CMA, data = merged)
  fs <- summary(ff5_fit)$coefficients
  ff5_results <- rbind(ff5_results, data.frame(
    Ticker = tk,
    Alpha = fs["(Intercept)", "Estimate"],
    Alpha_SE = fs["(Intercept)", "Std. Error"],
    Alpha_t = fs["(Intercept)", "t value"],
    Alpha_p = fs["(Intercept)", "Pr(>|t|)"],
    Beta_Mkt = fs["MktRF", "Estimate"],
    Beta_SMB = fs["SMB", "Estimate"],
    Beta_HML = fs["HML", "Estimate"],
    Beta_RMW = fs["RMW", "Estimate"],
    Beta_CMA = fs["CMA", "Estimate"],
    R2 = summary(ff5_fit)$r.squared
  ))
}

capm_results[ , -1] <- round(capm_results[ , -1], 5)
ff5_results[ , -1]  <- round(ff5_results[ , -1], 5)

cat("--- CAPM (Market Model) Jensen's Alpha Results ---\n")
print(capm_results, row.names = FALSE)
write.csv(capm_results, file.path(out_dir, "capm_results.csv"), row.names = FALSE)

cat("\n--- Fama-French 5-Factor Jensen's Alpha Results ---\n")
print(ff5_results, row.names = FALSE)
write.csv(ff5_results, file.path(out_dir, "ff5_results.csv"), row.names = FALSE)

## ------------------------------------------------------------------------
## 8. HISTOGRAM OF ALPHA T-RATIOS
## ------------------------------------------------------------------------

cat("\n=== 8. Histogram of Alpha t-ratios ===\n")

df_crit <- nrow(merged) - 1 - 1        # CAPM: n - k - 1, k = 1 regressor
df_crit_ff5 <- nrow(merged) - 5 - 1    # FF5: k = 5 regressors
crit_capm <- qt(0.975, df_crit)
crit_ff5  <- qt(0.975, df_crit_ff5)

png(file.path(out_dir, "tratio_histogram_capm.png"), width = 1100, height = 800, res = 150)
hist(capm_results$Alpha_t, breaks = 8, col = COL_BLUE, border = "white",
     main = "Histogram of Alpha t-ratios: CAPM (Market Model)",
     xlab = "t-ratio of alpha (intercept)")
abline(v = c(-crit_capm, crit_capm), col = COL_RED, lty = 2, lwd = 2)
legend("topright", legend = sprintf("+-critical t (5%%) = %.2f", crit_capm),
       col = COL_RED, lty = 2, lwd = 2, bty = "n", cex = 0.8)
dev.off()

png(file.path(out_dir, "tratio_histogram_ff5.png"), width = 1100, height = 800, res = 150)
hist(ff5_results$Alpha_t, breaks = 8, col = COL_BLUE, border = "white",
     main = "Histogram of Alpha t-ratios: Fama-French 5-Factor",
     xlab = "t-ratio of alpha (intercept)")
abline(v = c(-crit_ff5, crit_ff5), col = COL_RED, lty = 2, lwd = 2)
legend("topright", legend = sprintf("+-critical t (5%%) = %.2f", crit_ff5),
       col = COL_RED, lty = 2, lwd = 2, bty = "n", cex = 0.8)
dev.off()

cat("Saved: outputs/tratio_histogram_capm.png and outputs/tratio_histogram_ff5.png\n\n")

## ------------------------------------------------------------------------
## 9. COUNT SIGNIFICANT POSITIVE ALPHAS AT THE 5% LEVEL
## ------------------------------------------------------------------------

cat("=== 9. Assets with Significant Positive Alpha at 5% Level ===\n\n")

capm_sig_pos <- capm_results[capm_results$Alpha_p < 0.05 & capm_results$Alpha > 0, ]
ff5_sig_pos  <- ff5_results[ff5_results$Alpha_p < 0.05 & ff5_results$Alpha > 0, ]
capm_sig_neg <- capm_results[capm_results$Alpha_p < 0.05 & capm_results$Alpha < 0, ]
ff5_sig_neg  <- ff5_results[ff5_results$Alpha_p < 0.05 & ff5_results$Alpha < 0, ]

cat("CAPM: ", nrow(capm_sig_pos), "of", length(tickers),
    "assets show a significant POSITIVE alpha at the 5% level.\n")
if (nrow(capm_sig_pos) > 0) cat("  Tickers:", paste(capm_sig_pos$Ticker, collapse = ", "), "\n")
cat("CAPM: ", nrow(capm_sig_neg), "assets show a significant NEGATIVE alpha at the 5% level.\n")
if (nrow(capm_sig_neg) > 0) cat("  Tickers:", paste(capm_sig_neg$Ticker, collapse = ", "), "\n\n")

cat("FF5:  ", nrow(ff5_sig_pos), "of", length(tickers),
    "assets show a significant POSITIVE alpha at the 5% level.\n")
if (nrow(ff5_sig_pos) > 0) cat("  Tickers:", paste(ff5_sig_pos$Ticker, collapse = ", "), "\n")
cat("FF5:  ", nrow(ff5_sig_neg), "assets show a significant NEGATIVE alpha at the 5% level.\n")
if (nrow(ff5_sig_neg) > 0) cat("  Tickers:", paste(ff5_sig_neg$Ticker, collapse = ", "), "\n\n")

summary_counts <- data.frame(
  Model = c("CAPM", "FF5"),
  N_Assets = length(tickers),
  Significant_Positive_Alpha = c(nrow(capm_sig_pos), nrow(ff5_sig_pos)),
  Significant_Negative_Alpha = c(nrow(capm_sig_neg), nrow(ff5_sig_neg))
)
write.csv(summary_counts, file.path(out_dir, "significance_summary.csv"), row.names = FALSE)
print(summary_counts, row.names = FALSE)

cat("\n=========================================================\n")
cat("Script completed successfully. All outputs saved to:", out_dir, "\n")
cat("=========================================================\n")
