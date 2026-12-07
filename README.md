# Exporter's Shield: MATLAB pricing code

Code for a course project in Introduction to Financial Engineering. Exporter's Shield is a zero-premium, lock-in, average-rate collar on USD/THB for Thai exporters:

- floor K0 = 32.50, raised to K1 = 33.50 if any fixing reaches the trigger L = 34.75
- cap C = 33.90
- 12 monthly fixings, T = 1 year

Prices are risk-neutral Monte Carlo estimates under GBM, with drift r_d − r_f and σ = 8.56%. Variance reduction uses antithetic variates and a geometric-average collar control variate. For a given floor, the code solves the zero-cost cap with `fzero`.

## How to run

```matlab
cd matlab
run_all        % writes every result table to ../results (about 3 minutes)
make_figures   % MATLAB only: draws the figures from ../results into ../figures
```

Base MATLAB is enough; no toolboxes are needed. `run_all.m` also runs in GNU Octave, with plotting switched off.

## Folders

| Folder | Contents |
|---|---|
| `matlab/` | Source code. Start with `run_all.m`. |
| `data/` | Inputs: `USDTHB_daily.csv` holds 1,152 daily closes from 1 Dec 2021 to 4 Dec 2026 (Yahoo Finance, USDTHB=X). `market_params.csv` holds the spot, the rates and the volatility estimates, with their sources. |
| `results/` | Outputs of `run_all.m` |

## run_all.m sections and outputs

1. Data and volatility estimation: `estimation.csv`
2. Pricing and Monte Carlo convergence: `pricing.csv`, `convergence.csv`
3. Fair zero-cost cap: `caps.csv`
4. Value to the exporter vs spot: `value_vs_spot.csv`
5. Sensitivity of the price and the zero-cost cap to σ, the rate gap, the floor and the trigger: `sens_*.csv`
6. Exporter outcome distribution: `outcomes.csv`
7. Bank delta-hedging simulation, VaR and ES: `hedging.csv`, `hedge_*.csv`
8. Historical backtest on real USD/THB paths: `backtest.csv`

Results are reproducible because every section uses a fixed random seed (`set_seed.m`).
