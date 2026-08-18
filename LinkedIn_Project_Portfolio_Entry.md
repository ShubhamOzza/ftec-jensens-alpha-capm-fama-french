# LinkedIn Project Portfolio Entry

## Title

Jensen's Alpha Estimation: CAPM vs Fama-French Five-Factor Model

## Description

Independently designed and built an end-to-end R pipeline that tests whether a
diversified 20-asset universe (mega-cap tech, financials, energy, healthcare,
consumer staples, industrials, utilities, REITs, and two mutual funds) earns
statistically significant risk-adjusted outperformance, i.e. Jensen's alpha.

The project downloads five years of monthly adjusted price data live from Yahoo
Finance and the Fama-French five-factor data set from the Ken French Data Library
at Dartmouth, then merges them into a single monthly panel. It performs a full
exploratory data analysis (descriptive statistics, histograms with fitted normal
curves, empirical density curves, boxplots, and a correlation heatmap), estimates
both the CAPM market model and the Fama-French five-factor model for every asset,
and builds a histogram of the alpha t-ratios to visualize where, if anywhere,
significant outperformance shows up.

Key finding: under CAPM, only the S&P 500 index mutual fund in the sample shows a
statistically significant positive alpha at the 5% level, and that result
disappears entirely once the five-factor model controls for size, value,
profitability, and investment risk exposures. No stock or actively managed fund
in the 20-asset universe demonstrates significant risk-adjusted outperformance
under either model, a result consistent with market efficiency.

## Skills

R programming, quantitative finance, asset pricing theory, CAPM, Fama-French
factor models, time-series regression, exploratory data analysis, data
visualization, statistical hypothesis testing, financial data engineering,
Yahoo Finance API (quantmod), Ken French data library integration.

## Media recommendations

- `outputs/correlation_heatmap.png`: visually striking, immediately communicates the diversification of the asset universe.
- `outputs/tratio_histogram_capm.png` and `outputs/tratio_histogram_ff5.png`: side by side, these make the headline finding (one significant alpha shrinking to zero) instantly clear to a non-technical viewer.
- `outputs/boxplot_returns.png`: a clean, professional summary chart of return distributions across all 20 assets.
- A short excerpt of the printed CAPM and FF5 alpha/beta tables from the console output, formatted as a screenshot or small table graphic.
