function bt = backtest_shield(p, d, S)
%BACKTEST_SHIELD Rolling historical backtest with levels set relative to spot.
%   Each month-start from the data, a 1y Shield is struck with the same
%   moneyness as today's term sheet. Monthly fixings every 21 trading days.
kK0 = p.K0/p.S0; kL = p.L/p.S0; kK1 = p.K1/p.S0; kC = p.C/p.S0;
starts = 1:21:(numel(S) - 252);
bt = struct('date',[],'S0',[],'A',[],'eff',[],'hit',[],'floorPaid',[],'capPaid',[]);
for j = 1:numel(starts)
    i0 = starts(j); s0 = S(i0);
    F = S(i0 + (21:21:252));
    A = mean(F); hit = any(F >= kL*s0);
    Kst = s0*(kK0 + (kK1 - kK0)*hit);
    pay = max(Kst - A,0) - p.part*max(A - kC*s0,0);
    bt.date(j,1) = d(i0); bt.S0(j,1) = s0; bt.A(j,1) = A; bt.eff(j,1) = A + pay;
    bt.hit(j,1) = hit; bt.floorPaid(j,1) = pay > 0; bt.capPaid(j,1) = pay < 0;
end
end
