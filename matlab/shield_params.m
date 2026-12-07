function p = shield_params()
%SHIELD_PARAMS  Term sheet and market inputs for the Exporter's Shield.
%   Exporter's Shield = zero-premium lock-in average-rate collar on USD/THB.
%   All FX levels are THB per 1 USD. Market data as of 4 Dec 2026 close.

% ---- Market data -------------------------------------------------------
p.S0   = 33.814;     % USD/THB spot (Yahoo Finance USDTHB=X, 2026-12-04)
p.rd   = 0.0100;     % THB (domestic) rate: BoT policy rate 1.00%
p.rf   = 0.03875;    % USD (foreign) rate: Fed funds midpoint 3.75-4.00%

% ---- Model parameter (estimated in estimate_params.m) ------------------
p.sigma  = 0.0856;   % GBM volatility (5y historical, annualised)

% ---- Product terms -----------------------------------------------------
p.N    = 1e6;        % notional, USD
p.T    = 1;          % tenor, years
p.nFix = 12;         % monthly fixings
p.tFix = (1:p.nFix)/p.nFix * p.T;   % fixing times
p.K0   = 32.50;      % initial floor
p.L    = 34.75;      % lock-in trigger (checked on fixings)
p.K1   = 33.50;      % locked floor
p.C    = 33.90;      % cap
p.part = 1.0;        % share of upside above cap given to bank
end
