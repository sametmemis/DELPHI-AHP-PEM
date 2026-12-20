function results = robustness_analysis(D, W, H, target, p, iters, seed, makePlot)
%ROBUSTNESS_ANALYSIS  Monte Carlo robustness of DELPHI-AHP-PEM (Figures 5-6).
%
%   results = robustness_analysis(D, W, H, 'H')  perturbs the AHP weights by +-10 %
%   results = robustness_analysis(D, W, H, 'D')  perturbs the Delphi matrix by +-10 %
%   results = robustness_analysis(D, W, H, target, p, iters, seed, makePlot)
%
%   D, W and H are the inputs of DELPHI_AHP_PEM.
%
%   Each run multiplies the chosen input by (1 + p*randn); negative values
%   are clipped to zero. H is re-normalised to sum to one; every column of D
%   is rescaled to its original sum so that perturbed matrices remain
%   comparable with the baseline. The ranking of each run is compared with
%   the baseline ranking through Spearman's rho and absolute rank shifts.
%
%   Defaults: p = 0.10, iters = 500, seed = 1, makePlot = true.
%   No toolbox is required (Spearman's rho is computed directly).

if nargin < 4 || isempty(target), target = 'H'; end
if nargin < 5 || isempty(p), p = 0.10; end
if nargin < 6 || isempty(iters), iters = 500; end
if nargin < 7 || isempty(seed), seed = 1; end
if nargin < 8 || isempty(makePlot), makePlot = true; end
H = H(:); W = W(:).';
target = upper(char(target));

rng(seed);
[~, dm0] = DELPHI_AHP_PEM(D, W, H);
r0 = ranks(dm0);
K = numel(r0);
colsum0 = sum(D, 1);

rho = zeros(1, iters);
dRank = zeros(K, iters);
for t = 1:iters
    Dp = D; Hp = H;
    switch target
        case 'H'
            Hp = max(H .* (1 + p * randn(size(H))), 0);
            Hp = Hp / sum(Hp);
        case 'D'
            Dp = max(D .* (1 + p * randn(size(D))), 0);
            cs = sum(Dp, 1);
            nz = cs > 0 & colsum0 > 0;
            Dp(:, nz) = Dp(:, nz) .* (colsum0(nz) ./ cs(nz));
        otherwise
            error('target must be ''H'' or ''D''.');
    end
    [~, dm] = DELPHI_AHP_PEM(Dp, W, Hp);
    r = ranks(dm);
    dRank(:, t) = abs(r - r0);
    rho(t) = 1 - 6 * sum((r - r0).^2) / (K * (K^2 - 1));
end

results = struct('rho', rho, 'meanRho', mean(rho), 'minRho', min(rho), ...
    'share95', mean(rho >= 0.95), 'meanShift', mean(dRank, 2), ...
    'maxShift', max(dRank, [], 2), 'stability', 1 - mean(dRank, 2) / K);

fprintf('Perturbation of %s by %.0f%% (%d runs): mean rho = %.4f, min rho = %.4f, share rho >= 0.95 = %.1f%%\n', ...
    target, 100 * p, iters, results.meanRho, results.minRho, 100 * results.share95);

if makePlot
    f = figure('Color', 'w', 'Position', [80 80 1500 420]);
    tl = tiledlayout(f, 1, 4, 'Padding', 'compact', 'TileSpacing', 'compact');
    title(tl, sprintf('DELPHI-AHP-PEM: %.0f%% perturbation of %s', 100 * p, target));
    nexttile; histogram(rho, 'Normalization', 'probability'); xline(0.95, 'r--');
    xlabel('Spearman \rho'); ylabel('Probability'); title('(a) Rank correlation'); grid on;
    nexttile; plot(1:K, results.meanShift, 'o-'); xlabel('Alternative'); ylabel('mean |\Deltarank|');
    title('(b) Average rank change'); grid on; xlim([1 K]); xticks(1:K);
    nexttile; plot(1:K, results.maxShift, 'd-'); xlabel('Alternative'); ylabel('max |\Deltarank|');
    title('(c) Worst-case rank change'); grid on; xlim([1 K]); xticks(1:K);
    nexttile; plot(1:K, results.stability, 's-'); xlabel('Alternative'); ylabel('1 - mean|\Deltarank| / K');
    title('(d) Rank stability'); grid on; xlim([1 K]); ylim([0 1]); xticks(1:K);
end
end

function r = ranks(x)
[~, order] = sort(x(:), 'descend');
r = zeros(numel(x), 1);
r(order) = 1:numel(x);
end
