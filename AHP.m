function [w, CR, CI, lambdaMax] = AHP(A)
%AHP  Priority vector and consistency of a pairwise comparison matrix.
%
%   w = AHP(A) returns the normalised principal right eigenvector of the
%   positive reciprocal matrix A (Saaty, 1980).
%
%   [w, CR, CI, lambdaMax] = AHP(A) also returns the consistency ratio,
%   the consistency index and the principal eigenvalue:
%       CI = (lambdaMax - n) / (n - 1),   CR = CI / RI(n)
%   A matrix is usually regarded as acceptably consistent when CR <= 0.10.
%
%   Reference
%     Saaty, T. L. (1980). The Analytic Hierarchy Process. McGraw-Hill.

validateattributes(A, {'numeric'}, {'2d', 'square', 'positive', 'finite'}, mfilename, 'A', 1);
n = size(A, 1);

[V, L] = eig(A);
[lambdaMax, k] = max(real(diag(L)));
w = real(V(:, k));
w = w / sum(w);

% Saaty's random index for n = 1..15
RI = [0, 0, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49, 1.51, 1.48, 1.56, 1.57, 1.59];
if n > 1
    CI = (lambdaMax - n) / (n - 1);
else
    CI = 0;
end
if n <= numel(RI) && RI(n) > 0
    CR = CI / RI(n);
elseif n > numel(RI)
    CR = CI / RI(end);
else
    CR = 0;
end
end
