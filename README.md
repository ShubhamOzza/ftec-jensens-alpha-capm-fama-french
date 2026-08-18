# Jensen's Alpha Estimation: CAPM vs Fama-French Five-Factor Model

Author: Shubham Oza (individual submission)

## What this project does

Downloads five years (2021-01 to 2025-12) of real monthly adjusted price data for
20 diversified, liquid tickers plus the S&P 500 index from Yahoo Finance, merges
it with the Fama-French five-factor monthly data set (which supplies the T-bill
risk-free rate), and estimates each asset's Jensen's alpha under both the CAPM
market model and the Fama-French five-factor model. Produces full exploratory
data analysis, regression tables, and an alpha t-ratio histogram used to count how
many assets significantly outperform the market at the 5% level.

## Requirements

- R (tested on R 4.6.1)
- Packages: `quantmod`, `xts`, `zoo`, `TTR`, `ggplot2` (all available on CRAN; on
  this machine they are already installed under the user library and loaded via
  `~/.Renviron`)
- Working internet access (the script downloads live data from Yahoo Finance and
  the Ken French Data Library on every run; it does not use any cached or
  hard-coded data)

## How to run

From a terminal with R's `bin` directory on the PATH, for example:

```bash
export PATH="$PATH:/c/Program Files/R/R-4.6.1/bin"
cd "Jensens_Alpha_Estimation_CAPM_vs_Fama_French_Five_Factor"
Rscript "Jensens_Alpha_Estimation_CAPM_vs_Fama_French_Five_Factor.R"
```

On Windows PowerShell:

```powershell
$env:PATH += ";C:\Program Files\R\R-4.6.1\bin"
Rscript "Jensens_Alpha_Estimation_CAPM_vs_Fama_French_Five_Factor.R"
```

The script prints all tables to the console as it runs and writes every table and
chart to the `outputs/` subfolder. A full run takes about 30 to 60 seconds,
depending on network speed for the Yahoo Finance and Dartmouth downloads.

## Project structure

```
Jensens_Alpha_Estimation_CAPM_vs_Fama_French_Five_Factor/
  Jensens_Alpha_Estimation_CAPM_vs_Fama_French_Five_Factor.R   analysis script
  Word_Document_Content.md                                     full written report
  LinkedIn_Project_Portfolio_Entry.md                           portfolio summary
  README.md                                                     this file
  outputs/                                                      generated CSVs and PNG charts
```

## Results summary

- Universe: 20 assets across technology, financials, energy, healthcare, consumer
  staples, industrials, utilities, REITs, and two mutual funds (VFIAX, an S&P 500
  index fund, and FCNTX, an actively managed fund), plus the S&P 500 (`^GSPC`) as
  the market index.
- Sample: 59 monthly observations, February 2021 through December 2025.
- CAPM (market model): only **VFIAX** shows a statistically significant positive
  alpha at the 5% level (alpha = 0.00119 per month, t = 27.10), a small tracking
  premium consistent with it being an index fund with beta approximately 1 and
  R-squared approximately 1. No other asset shows a significant alpha in either
  direction.
- Fama-French five-factor model: **no asset** in the 20-name universe shows a
  significant alpha, positive or negative, once size, value, profitability, and
  investment factors are controlled for. VFIAX's small CAPM alpha is fully
  absorbed by the additional factors.
- All betas, R-squared values, and descriptive statistics fall within
  economically plausible ranges; see `Word_Document_Content.md` for the full
  discussion of every chart and table.

## Data sources

- Stock and index prices: Yahoo Finance, via `quantmod::getSymbols()`.
- Fama-French five factors (Mkt-RF, SMB, HML, RMW, CMA) and the risk-free rate
  (RF, the one-month T-bill rate): Ken French Data Library, Dartmouth
  (`https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/data_library.html`),
  downloaded programmatically as a zip file and parsed directly by the script.
