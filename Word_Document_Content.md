# Jensen's Alpha Estimation: CAPM vs Fama-French Five-Factor Model

Author: Shubham Oza
Submission type: Individual submission
Course context: Homework 2, Financial Econometrics / Quantitative Finance

## 1. Objective

This project investigates whether a diversified universe of real, liquid equities
and funds earns a statistically significant positive Jensen's alpha, that is,
whether they systematically outperform the market on a risk-adjusted basis. Two
competing asset pricing models are estimated for each asset: the market model
(CAPM) and the Fama-French five-factor model. The intercept (alpha) of each
regression is the Jensen's alpha measure of risk-adjusted outperformance.

## 2. Data

### 2.1 Asset universe

Twenty real, liquid tickers were selected to represent a genuinely diversified
portfolio across sectors and asset types:

| Ticker | Sector / Type | Ticker | Sector / Type |
|---|---|---|---|
| AAPL | Technology | PG | Consumer Staples |
| MSFT | Technology | KO | Consumer Staples |
| GOOGL | Technology | HON | Industrials |
| AMZN | Consumer Discretionary | NEE | Utilities |
| JPM | Financials | DUK | Utilities |
| BAC | Financials | O | REIT |
| XOM | Energy | PLD | REIT |
| CVX | Energy | VFIAX | Index Mutual Fund |
| JNJ | Healthcare | FCNTX | Active Mutual Fund |
| UNH | Healthcare | VZ | Telecom |

The market index is the S&P 500 (Yahoo Finance ticker `^GSPC`). Monthly adjusted
closing prices were downloaded directly from Yahoo Finance via the `quantmod`
package for the five full calendar years from January 2021 through December 2025
(60 monthly price observations per series, yielding 59 monthly returns).

### 2.2 Fama-French five-factor data and the risk-free rate

The Fama-French five-factor monthly data set (Mkt-RF, SMB, HML, RMW, CMA, RF) was
downloaded programmatically from the Ken French Data Library at Dartmouth
(`F-F_Research_Data_5_Factors_2x3_CSV.zip`). The RF column is the one-month
T-bill rate and is used as the risk-free rate throughout. All factor values were
converted from percent to decimal and merged with the asset and market returns by
year-month, producing a final analysis sample of 59 monthly observations spanning
February 2021 to December 2025.

## 3. Methodology

### 3.1 Exploratory data analysis

For every asset, monthly simple returns were computed as the percentage change in
adjusted closing price. Descriptive statistics (mean, median, standard deviation,
minimum, maximum, skewness, and excess kurtosis) were calculated, followed by
histograms with a fitted normal curve, empirical density curves compared against
the normal density, a comparative boxplot across all 20 assets, and a full
pairwise correlation matrix with an accompanying heatmap.

### 3.2 Jensen's alpha regressions

Two time-series regression models were estimated for each of the 20 assets using
monthly excess returns (asset return minus the risk-free rate):

Market model (CAPM):
`(Ri - Rf) = alpha + beta * (Rm - Rf) + e`

Fama-French five-factor model:
`(Ri - Rf) = alpha + beta * MktRF + s * SMB + h * HML + r * RMW + c * CMA + e`

The intercept, alpha, is Jensen's alpha: the average monthly return earned by the
asset that is not explained by its exposure to the model's risk factors. A
positive and statistically significant alpha indicates risk-adjusted
outperformance.

### 3.3 Significance testing

For each model, the t-ratio of alpha (estimate divided by its standard error) was
computed and compared against the two-tailed critical t-value at the 5%
significance level, with degrees of freedom equal to the number of observations
minus the number of regressors minus one (57 for CAPM, 53 for FF5).

## 4. Results

### 4.1 Descriptive statistics

All 20 assets show plausible monthly return behavior: mean monthly returns range
from about 0.14% (VZ) to 2.45% (GOOGL), with standard deviations between roughly
4.4% (VFIAX) and 9.0% (AMZN). The two mutual funds, VFIAX and FCNTX, have the
lowest volatility in the universe, consistent with their diversified, multi-stock
holdings. Skewness and excess kurtosis values are all within a plausible range for
monthly equity data (no extreme outlier values), and no descriptive statistic
falls outside an economically sensible range.

### 4.2 Histograms and distribution curves

The 20-panel histogram (`outputs/histograms_returns.png`) shows each asset's
monthly return distribution with a fitted normal curve overlaid in red. Most
assets display a roughly bell-shaped, symmetric distribution consistent with the
low skewness values in the descriptive table, though a few assets (for example
XOM and HON, which have the largest excess kurtosis) show fatter tails than a
normal distribution would predict, reflecting occasional large monthly moves. The
companion density-curve panel (`outputs/density_curves_returns.png`) overlays each
asset's empirical density (solid blue) against the fitted normal density (dashed
red) and makes the same pattern visually explicit: the two mutual funds trace
narrow, tightly peaked curves (low volatility, closely tracking the diversified
market), while individual equities such as AMZN and UNH show wider, flatter
curves.

### 4.3 Boxplot

The boxplot (`outputs/boxplot_returns.png`), assets sorted by descending mean
return, shows the spread and outliers of monthly returns side by side. Technology
and financial names (GOOGL, JPM, XOM) show higher median returns over the sample
period, while the mutual funds and defensive sectors (utilities, consumer
staples) show tighter interquartile ranges, consistent with their role as
lower-volatility holdings. The dashed zero line makes it easy to see that most
assets have a median return above zero over this five-year window, consistent
with the broad market's strong performance since 2021.

### 4.4 Correlation analysis

The correlation heatmap (`outputs/correlation_heatmap.png`) and the underlying
matrix (`outputs/correlation_matrix.csv`) show that correlations are, as
expected, all positive or near zero, never approaching -1, which is typical for
equities that all share exposure to the same broad market factor. The highest
pairwise correlations are between same-sector pairs: JPM and BAC (0.87), XOM and
CVX (0.85), and the two mutual funds VFIAX and FCNTX (0.94), since VFIAX
essentially replicates the S&P 500 and FCNTX is a large, diversified active fund
with heavy overlap with the same mega-cap names. The lowest correlations involve
XOM (energy) against the technology names (for example XOM-MSFT at -0.09),
reflecting the historically low correlation between the energy sector and
technology sector return drivers. This pattern confirms the 20-asset universe is
genuinely diversified rather than a collection of near-duplicate names.

### 4.5 Jensen's alpha: CAPM (market model)

The CAPM regression results (`outputs/capm_results.csv`) show betas ranging from
about 0.32 (VZ) to 1.43 (PLD), all within the plausible range for diversified
equities and funds, with R-squared values ranging from about 0.04 (UNH) to 0.9999
(VFIAX, as expected since it is designed to replicate the S&P 500 almost exactly).
Estimated alphas are all small in magnitude (roughly -0.6% to +1.7% per month),
consistent with theory. Only one asset, VFIAX, shows a statistically significant
alpha at the 5% level (alpha = 0.00119, t = 27.10, p < 0.0001); its beta of 1.001
and R-squared of 0.9999 confirm it is functioning as intended, an index fund that
tracks the market almost perfectly, with the tiny but highly precise positive
alpha likely reflecting small structural differences between the fund's return
and the price-only S&P 500 index used as the market proxy. No asset shows a
significant negative alpha.

### 4.6 Jensen's alpha: Fama-French five-factor model

Once the four additional Fama-French factors (size, value, profitability, and
investment) are added, VFIAX's CAPM-significant alpha disappears (alpha =
0.00007, t = 0.20), indicating that the small excess return detected under CAPM
is fully absorbed once the fund's exposure to these additional risk factors is
properly controlled for. No asset in the 20-name universe shows a statistically
significant alpha, positive or negative, under the five-factor model. R-squared
values rise for most names relative to CAPM (for example MSFT rises from 0.54 to
0.77, and BAC from 0.50 to 0.83), showing that the additional factors meaningfully
improve the model's explanatory power even though they do not uncover any hidden
outperformance.

### 4.7 Histogram of alpha t-ratios

The t-ratio histograms (`outputs/tratio_histogram_capm.png` and
`outputs/tratio_histogram_ff5.png`) plot the distribution of the 20 alpha
t-statistics for each model, with dashed red reference lines marking the
plus-or-minus critical t-value at the 5% level. Under CAPM, nineteen of the
twenty t-ratios fall inside the critical band (consistent with market
efficiency), and one clear outlier, VFIAX, sits far to the right at t = 27.1.
Under the five-factor model, every t-ratio falls inside the critical band, and
the distribution is noticeably more centered around zero, visually illustrating
that the five-factor model leaves no detectable evidence of outperformance
anywhere in this universe.

### 4.8 Assets with significant positive alpha at the 5% level

| Model | Significant positive alpha | Significant negative alpha | Tickers (positive) |
|---|---|---|---|
| CAPM | 1 of 20 | 0 of 20 | VFIAX |
| Fama-French 5-factor | 0 of 20 | 0 of 20 | none |

## 5. Conclusion

Under the simple market model, exactly one of the twenty assets, the S&P 500 index
mutual fund VFIAX, shows a statistically significant positive Jensen's alpha at
the 5% level, and even that result is a small, mechanical tracking difference
rather than genuine active outperformance, since its beta is essentially 1 and its
R-squared is essentially 1. Once the Fama-French five-factor model is used to
control for size, value, profitability, and investment risk exposures, no asset in
the universe, including VFIAX, shows a significant alpha in either direction. This
result is consistent with the efficient markets hypothesis and with the broader
academic literature on Jensen's alpha: after properly controlling for common risk
factors, it is very difficult for any individual stock, sector fund, or actively
managed mutual fund (FCNTX included) to demonstrate statistically reliable,
risk-adjusted outperformance over a five-year sample.

## 6. Files produced

- `Jensens_Alpha_Estimation_CAPM_vs_Fama_French_Five_Factor.R`: the full analysis script.
- `outputs/merged_monthly_dataset.csv`: the merged monthly return and factor data set.
- `outputs/descriptive_statistics.csv`: descriptive statistics for all 20 assets.
- `outputs/histograms_returns.png`, `outputs/density_curves_returns.png`, `outputs/boxplot_returns.png`: EDA charts.
- `outputs/correlation_matrix.csv`, `outputs/correlation_heatmap.png`: correlation analysis.
- `outputs/capm_results.csv`, `outputs/ff5_results.csv`: full regression output for both models.
- `outputs/tratio_histogram_capm.png`, `outputs/tratio_histogram_ff5.png`: alpha t-ratio histograms.
- `outputs/significance_summary.csv`: count of significant positive and negative alphas by model.
