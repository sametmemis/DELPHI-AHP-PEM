# DELPHI-AHP-PEM

MATLAB implementation of the hybrid soft decision-making model **DELPHI-AHP-PEM** introduced in

> Memiş, S., & Yıldız, R. Ö. (2026). Green human resource management: A hybrid soft decision-making approach. *Management Decision*. https://doi.org/10.1108/MD-06-2025-1700

The model combines

- **Delphi** – expert consensus on the alternatives (the Delphi matrix `D`, alternatives × experts),
- **AHP** – weights of the alternatives (`H`, the prevalence effect of the alternatives), and
- **PEM** – the Prevalence Effect Method on fuzzy parameterized fuzzy soft matrices (fpfs-matrices) of Enginoğlu & Çağman (2020), where the experts are the parameters and their experience `W` gives the parameter weights.

## Algorithm

Given `D` (m×n), `W` (1×n) and `H` (m×1):

1. Feature fuzzification of the Delphi matrix: `b_ij = d_ij / max(D(:,j))` (1 if the column maximum is zero)
2. Normalised experience weights: `W1 = W / max(W)`
3. fpfs-matrix `F = [W1; B]`
4. Prevalence of the parameters `pep_j = mean(B(:,j))`, prevalence of the alternatives `pea_i = H(i)`
5. Scores `s_i = Σ_j pep_j · pea_i · W1_j · b_ij`
6. Decision values `dm = s / max(s)`; the optimal alternative maximises `dm`

## Files

| File | Purpose |
|---|---|
| `DELPHI_AHP_PEM.m` | The method (Algorithm 1 of the paper); returns `s`, `dm`, `op` and the intermediate values |
| `AHP.m` | Principal-eigenvector AHP weights with λmax, CI and CR |
| `demo_illustrative_example.m` | The worked example of Section 4.3.1 (checks every reported value) |
| `robustness_analysis.m` | ±10 % Monte Carlo perturbation of `H` or `D` with Spearman's ρ and rank-shift statistics (the procedure behind Figures 5–6) |

## Quick start

```matlab
% Illustrative example (Section 4.3.1)
D = [2 1 5; 4 5 5; 8 5 1];
W = [2 5 10];
H = [0.4; 0.2; 0.6];
[s, dm, op] = DELPHI_AHP_PEM(D, W, H)
% s  = 0.3343  0.2317  0.3780
% dm = 0.8845  0.6129  1.0000
% op = 3

% Robustness with your own data
robustness_analysis(D, W, H, 'H');   % ±10 % on the AHP weights
robustness_analysis(D, W, H, 'D');   % ±10 % on the Delphi matrix
```

`DELPHI_AHP_PEM.m` and `AHP.m` run on any recent MATLAB release. The plots of `robustness_analysis.m` use `tiledlayout` (MATLAB R2019b or newer). No toolbox is required.

## Online version

The same model runs in the browser, together with classical, fuzzy and more than one hundred fpfs-matrix soft decision-making methods, in the **Decision Hub**: https://sametmemis.com/decision-hub.html#method=DELPHI-AHP-PEM (no data leaves the browser).

## Citation

If you use this code, please cite the paper:

```bibtex
@article{memis2026ghrm,
  title   = {Green Human Resource Management: A Hybrid Soft Decision-Making Approach},
  author  = {Memi{\c{s}}, Samet and Y{\i}ld{\i}z, R. {\"O}.},
  journal = {Management Decision},
  year    = {2026},
  doi     = {10.1108/MD-06-2025-1700}
}
```

and the paper introducing PEM:

```bibtex
@article{enginoglu2020fpfsmatrices,
  title   = {Fuzzy Parameterized Fuzzy Soft Matrices and Their Application in Decision-Making},
  author  = {Engino{\u{g}}lu, Serdar and {\c{C}}a{\u{g}}man, Naim},
  journal = {TWMS Journal of Applied and Engineering Mathematics},
  volume  = {10},
  number  = {4},
  pages   = {1105--1115},
  year    = {2020}
}
```
