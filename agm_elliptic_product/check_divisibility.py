"""The divisibility check: F1 divides the h-side resultant P_h, exactly.

Loads Ph.txt (produced by h_side_elimination.py), factors it over Q, and
for every factor tests (a) divisibility against the g-side recurrence
F1(H, X) in both directions and (b) the residual on the numerical h-orbit.
The outcome: F1 itself is a factor (quotient 1, remainder 0), with
multiplicity 2, and it is the *only* factor annihilating the orbit —
every other factor misses the orbit values by >= 0.39, while F1's
residuals are at machine precision.  The extraneous factors belong to
the other sheets of the radical towers (sign choices in the squared
recurrences); the principal-root orbit never sees them.

Run:  python3 check_divisibility.py
"""

import math
import os

import sympy as sp

HERE = os.path.dirname(os.path.abspath(__file__))
X, H = sp.symbols("X H")

F1 = (256 * H**2 * X**8 - (256 * H**2 - 128 * H) * X**6
      - (32 * H**2 + 64 * H - 16) * X**4 - (16 * H**2 + 24 * H + 8) * X**2
      + (H**2 - 1))
F1p = sp.Poly(F1, X, H)


def h_orbit(n):
    c, d = 0.0, math.sqrt(2.0)
    out = []
    for _ in range(n):
        out.append(0.5 * math.sqrt((1.0 + c) * (1.0 + d)))
        c, d = (math.sqrt((c + d) / (1.0 + d)),
                math.sqrt(1.0 + (1.0 - c) / (1.0 + d)))
    return out


def main():
    Ph_expr = sp.sympify(open(os.path.join(HERE, "Ph.txt")).read())
    content, facs = sp.factor_list(Ph_expr)
    print("content:", content, "| factors:", len(facs))
    h = h_orbit(8)

    def resid(f_expr):
        return max(abs(float(sp.N(f_expr.subs({X: h[l + 1], H: h[l]}), 15)))
                   for l in range(6))

    for i, (f_expr, m) in enumerate(facs):
        f = sp.Poly(f_expr, X, H)
        _, r_f_in_F1 = sp.div(F1p, f, domain="QQ")   # does f divide F1?
        _, r_F1_in_f = sp.div(f, F1p, domain="QQ")   # does F1 divide f?
        print(f"factor {i}: deg_X={f.degree()} mult={m} "
              f"F1|f: {r_F1_in_f == 0}  f|F1: {r_f_in_F1 == 0}  "
              f"orbit residual: {resid(f_expr):.1e}")


if __name__ == "__main__":
    main()
