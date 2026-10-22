# agm_elliptic_product

Direct proof of the termwise equality \(h_l = g_l\) left open in the author's
Quora answer on the nested-mean recursion
\(a_1 = 0,\ a_2 = 1,\ a_n = \sqrt{\tfrac{a_{n-1}+a_{n-2}}{2} \cdot a_{n-1}}\),
whose limit is \(B(1/2, 3/4)/\pi\). `README.md` is the full self-contained
write-up (the whole journey: recursion → elliptic product → evaluation →
the \(h_l = g_l\) proof, with the eliminations staged in intermediate
rungs); `agm_elliptic_product.tex` is the same text as a preprint-style
paper (compile with `pdflatex` twice). This file carries notation and
workflow only.

## Notation

- \(w_{n+1} = 1/\sqrt{(1+w_n)/2}\), \(w_0 = \sqrt 2\) — ratio tower of the \(a_n\).
- \(g_l = 1/(w_{2l} w_{2l+1})\) — the factors of \(a_\infty\) as an infinite product.
- \((c_l, d_l)\) — half-angle sequences of \(\operatorname{arccn}(0, i)\);
  \(c_0 = 0\), \(d_0 = \sqrt 2\), invariant \(c_l^2 + d_l^2 = 2\).
- \(h_l = \tfrac12\sqrt{(1+c_l)(1+d_l)}\) — the factors of the \(\operatorname{arccn}\) product.
- \(F_1(x; u)\) — the shared degree-8 recurrence (quartic in \(x^2\));
  \(F_0(x; u) = F_1(x; -u)\) its conjugate sheet.
- \(P_g, P_h\) — the g-/h-side elimination resultants (degrees 32 and 128 in \(x\)).

## State

Complete. \(F_1 \mid P_h\) exactly; root pinning is exact (discriminant +
Sturm, rational arithmetic throughout); both orbits are confined to
\([\tfrac12\sqrt{1+\sqrt2},\, 1)\) by elementary bounds; the induction is
assembled in `README.md`. Cross-verified in FORM (`DIFF = 0`).

## Running

All Python files run from this folder and need only SymPy:

- `python3 orbits.py` — numerical identification of \(F_1\) (evidence, not proof).
- `python3 g_side_elimination.py` — prints the four elimination rungs
  (factored R1/R2/R3, per-factor resultants 256·F1² / 256·F0²); writes `Pg.txt`.
- `python3 h_side_elimination.py` — prints the three rungs (shared
  S = T = 16H²·s, degrees of U, factor degrees of Ph); writes `Ph.txt` (~10 s).
- `python3 check_divisibility.py` — factors `Ph.txt`, tests every factor
  against \(F_1\) and against the numerical h-orbit.
- `python3 sturm_check.py` — the pinning certificates; imports
  `bernstein_sign` / `sturm_count` from `../src/py/interval_sign.py`.
- `form check_factorization.frm` — FORM cross-check of
  \(P_g = 2^{20} (F_0 F_1)^2\). FORM is not preinstalled; build 5.0.0 from
  github.com/vermaseren/form (`./configure --disable-float && make`) if missing.

## Conventions

- Exact arithmetic only in proof-bearing steps; floats appear solely in
  `orbits.py` / `check_divisibility.py`, where they *identify* which factor
  is ours — the proof never depends on them.
- Generated polynomials (`Pg.txt`, `Ph.txt`) are committed so the checks
  run without the eliminations; regenerate rather than hand-edit.
