function res = hedge_sim(p, nOuter, nInner, stepsPerMonth, seed, worldSigma)
%HEDGE_SIM Bank's delta hedge of a short Shield (bank pays the payoff).
%   The bank sells the Shield for zero premium (its margin is -V0) and holds DELTA USD,
%   rebalanced stepsPerMonth times a month. Deltas come from an inner GBM
%   Monte Carlo at the pricing volatility p.sigma. The simulated world is GBM
%   with volatility worldSigma (default p.sigma); setting worldSigma ~= p.sigma
%   measures volatility (model) risk: the bank hedges with the wrong vol.
%   Output: final hedging P&L per USD notional (THB), discounted to t = 0.
if nargin < 6 || isempty(worldSigma), worldSigma = p.sigma; end
set_seed(seed);
nFix = p.nFix; ns = nFix*stepsPerMonth; dt = p.T/ns;
tGrid = (1:ns)*dt; fixStep = (1:nFix)*stepsPerMonth;
% ---- outer (real-world = risk-neutral here) paths on the fine grid
Z = randn(nOuter, ns);
inc = (p.rd - p.rf - 0.5*worldSigma^2)*dt + worldSigma*sqrt(dt)*Z;
S = p.S0*exp(cumsum(inc, 2)); S = [p.S0*ones(nOuter,1), S];
% ---- inner MC delta: fixed inner normals (common random numbers)
Zin = randn(nInner, nFix);
V0  = inner_value(p, p.S0, 0, [], 0, Zin);
pnl = zeros(nOuter,1);
for w = 1:nOuter
    cash = 0; delta = 0; past = []; hitSoFar = false;  % zero premium at t = 0
    for k = 0:ns-1
        t = k*dt; s = S(w,k+1);
        if k > 0 && any(fixStep == k)
            past(end+1) = s; hitSoFar = hitSoFar || s >= p.L; %#ok<AGROW>
        end
        hS = 0.005*s;
        vu = inner_value(p, s+hS, t, past, hitSoFar, Zin);
        vd = inner_value(p, s-hS, t, past, hitSoFar, Zin);
        newDelta = (vu - vd)/(2*hS);          % short V + delta*S is delta-neutral
        % THB cash account accrues r_d; USD holding accrues r_f
        cash = cash - (newDelta - delta)*s;
        delta = newDelta;
        cash = cash*exp(p.rd*dt) + delta*S(w,k+2)*(exp(p.rf*dt) - 1);
    end
    past(end+1) = S(w,end);
    F = past; A = mean(F); Kst = p.K0 + (p.K1-p.K0)*any(F >= p.L);
    pay = max(Kst - A,0) - p.part*max(A - p.C,0);
    pnl(w) = (cash + delta*S(w,end) - pay)*exp(-p.rd*p.T);
end
res.pnl = pnl; res.V0 = V0;
% unhedged bank: receives V0, pays the payoff
F = S(:, fixStep+1); A = mean(F,2); Kst = p.K0 + (p.K1-p.K0)*any(F >= p.L,2);
res.unhedged = -(max(Kst - A,0) - p.part*max(A - p.C,0))*exp(-p.rd*p.T);
end

function v = inner_value(p, s, t, past, hitSoFar, Zin)
% GBM value at time t of the Shield given past fixings, by inner MC.
nFix = p.nFix; nDone = numel(past);
tf = p.tFix(nDone+1:end); nRem = numel(tf);
if nRem == 0, v = 0; return; end
dts = diff([t, tf]);
inc = (p.rd - p.rf - 0.5*p.sigma^2)*dts + p.sigma*sqrt(dts).*Zin(:,1:nRem);
F = s*exp(cumsum(inc, 2));
A = (sum(past) + sum(F,2))/nFix;
hit = hitSoFar | any(F >= p.L, 2);
Kst = p.K0 + (p.K1 - p.K0)*hit;
v = exp(-p.rd*(p.T - t))*mean(max(Kst - A,0) - p.part*max(A - p.C,0));
end
