%DEMO_ILLUSTRATIVE_EXAMPLE  Section 4.3.1 of Memiş & Yıldız (2026).
%
%   Three alternatives, three experts. The script prints every line of
%   Algorithm 1 and checks the values reported in the paper.

clear; clc;

D = [2 1 5;
     4 5 5;
     8 5 1];          % Delphi matrix
W = [2 5 10];         % experience-based matrix
H = [0.4; 0.2; 0.6];  % AHP-based practice weights

[s, dm, op, det] = DELPHI_AHP_PEM(D, W, H);

disp('Line 2  - B = FeatureFuzzy(D):');   disp(det.B);
disp('Line 3  - W1 = W / max(W):');       disp(det.W1);
disp('Line 4  - fpfs-matrix F = [W1; B]:'); disp(det.F);
disp('Line 11 - S:');                    disp(s.');
disp('Line 12 - DM:');                   disp(dm.');
fprintf('Line 13 - optimal alternative: %d\n\n', op);

% Values reported in the paper (rounded to four decimals)
sPaper  = [0.3343; 0.2317; 0.3780];
dmPaper = [0.8845; 0.6129; 1.0000];
assert(all(abs(round(s, 4) - sPaper) < 1e-12),  'S differs from the paper.');
assert(all(abs(round(dm, 4) - dmPaper) < 1e-12), 'DM differs from the paper.');
assert(isequal(op, 3), 'Optimal alternative differs from the paper.');
disp('The illustrative example of Section 4.3.1 is reproduced.');
