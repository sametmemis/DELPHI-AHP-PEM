function [s, dm, op, details] = DELPHI_AHP_PEM(D, W, H)
%DELPHI_AHP_PEM  Hybrid DELPHI-AHP-PEM soft decision-making method.
%
%   [s, dm, op] = DELPHI_AHP_PEM(D, W, H) ranks m alternatives evaluated by
%   n experts (or firms) with the hybrid model of Memiş & Yıldız (2026),
%   Algorithm 1:
%
%     D  m-by-n Delphi matrix; D(i,j) is the score given by expert j to
%        alternative i (e.g. a 7-point Likert value).
%     W  1-by-n (or n-by-1) vector of the experts' total experience.
%     H  m-by-1 (or 1-by-m) vector of AHP weights of the alternatives
%        (the "prevalence effect of the alternatives", pea).
%
%   Outputs
%     s        m-by-1 score vector
%     dm       m-by-1 decision vector, dm = s / max(s)
%     op       indices of the optimal alternative(s)
%     details  struct with the intermediate quantities of Algorithm 1:
%              B (feature-fuzzified Delphi matrix, Definition 3),
%              W1 (W normalised by its maximum), F (the fpfs-matrix [W1; B])
%              and pep (prevalence effect of the parameters).
%
%   Steps (Memiş & Yıldız, 2026, Algorithm 1)
%     Line 2   B = FeatureFuzzy(D):  b_ij = d_ij / max(D(:,j)), or 1 if the
%              column maximum is zero (Definition 3)
%     Line 3   W1 = W / max(W)
%     Line 4   F = [W1; B] is an fpfs-matrix parameterised by the experts
%     Lines 5-10
%              pep_j = (1/m) * sum_k b_kj,  pea_i = H(i)
%              s_i   = sum_j pep_j * pea_i * W1_j * b_ij
%     Line 12  dm = s / max(s)  (Definition 4)
%     Line 13  op = indices of max(dm)
%
%   Example (Section 4.3.1 of the paper)
%     D = [2 1 5; 4 5 5; 8 5 1];  W = [2 5 10];  H = [0.4; 0.2; 0.6];
%     [s, dm, op] = DELPHI_AHP_PEM(D, W, H)
%     % s  = [0.3343; 0.2317; 0.3780],  dm = [0.8845; 0.6129; 1],  op = 3
%
%   Reference
%     Memiş, S., & Yıldız, R. Ö. (2026). Green human resource management:
%     A hybrid soft decision-making approach. Management Decision.
%     https://doi.org/10.1108/MD-06-2025-1700
%
%   PEM was introduced in
%     Enginoğlu, S., & Çağman, N. (2020). Fuzzy parameterized fuzzy soft
%     matrices and their application in decision-making. TWMS Journal of
%     Applied and Engineering Mathematics, 10(4), 1105-1115.
%
%   See also AHP, demo_illustrative_example, robustness_analysis.

%% Input checks
validateattributes(D, {'numeric'}, {'2d', 'nonempty', 'real', 'nonnegative', 'finite'}, mfilename, 'D', 1);
[m, n] = size(D);
validateattributes(W, {'numeric'}, {'vector', 'numel', n, 'real', 'nonnegative', 'finite'}, mfilename, 'W', 2);
validateattributes(H, {'numeric'}, {'vector', 'numel', m, 'real', 'nonnegative', 'finite'}, mfilename, 'H', 3);
W = W(:).';
H = H(:);

%% Line 2: feature fuzzification of the Delphi matrix (Definition 3)
colMax = max(D, [], 1);
B = ones(m, n);
nz = colMax ~= 0;
B(:, nz) = D(:, nz) ./ colMax(nz);

%% Line 3: normalised experience weights
if max(W) ~= 0
    W1 = W / max(W);
else
    W1 = ones(1, n);
end

%% Line 4: fpfs-matrix
F = [W1; B];

%% Lines 5-10: prevalence effects and scores
pep = sum(B, 1) / m;                 % prevalence effect of the parameters
s = zeros(m, 1);
for i = 1:m
    pea = H(i);                      % prevalence effect of alternative i (AHP)
    for j = 1:n
        s(i) = s(i) + pep(j) * pea * F(1, j) * F(i + 1, j);
    end
end

%% Line 12: decision vector (Definition 4)
if max(s) ~= 0
    dm = s / max(s);
else
    dm = ones(m, 1);
end

%% Line 13: optimal alternative(s)
op = find(dm == max(dm)).';

if nargout > 3
    details = struct('B', B, 'W1', W1, 'F', F, 'pep', pep, 'pea', H);
end
end
