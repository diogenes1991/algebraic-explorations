"""Elimination on the h-side: the polynomial satisfied by (h_l, h_{l+1}).

With H = h_l, X = h_{l+1}, (c, d) = (c_l, d_l) and (A, B) = (c_{l+1}, d_{l+1}),
the half-angle recurrences at k = i, squared, together with the definition
of h_l, give the polynomial system

    c^2 + d^2 - 2 = 0              (the invariant circle)
    (1 + c)(1 + d) - 4 H^2 = 0     (definition of H)
    A^2 (1 + d) - (c + d) = 0      (c_{l+1}^2)
    B^2 (1 + d) - (2 + d - c) = 0  (d_{l+1}^2)
    (1 + A)(1 + B) - 4 X^2 = 0     (definition of X)

Eliminating c and d gives one relation S(A, H) for A and one relation
T(B, H) for B; the last equation is linear in A, so A is substituted as a
rational function of B and X, and a final resultant in B closes the system.

The result P_h(X; H) has degree 128 in X (degree 64 in H) and factors over Q as

    P_h = 2^64 * H^32 * f1 * f2 * f3^2 * F1(H, X)^2 * f5^2 * f6^2,

with F1 exactly the g-side recurrence (see check_divisibility.py): the
degree-8 polynomial of the g-side divides the degree-128 polynomial of
the h-side, as it must if h_{l+1} is to satisfy the same recurrence.

Run:  python3 h_side_elimination.py     (writes Ph.txt next to this file)
"""

import os
import time

import sympy as sp

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    t0 = time.time()
    H, c, d, A, B, X = sp.symbols("H c d A B X")
    P1 = c**2 + d**2 - 2
    P2 = (1 + c) * (1 + d) - 4 * H**2

    # A-side: c = A^2 (1 + d) - d into P1, P2; eliminate d
    cA = A**2 * (1 + d) - d
    S = sp.factor(sp.resultant(sp.expand(P1.subs(c, cA)),
                               sp.expand(P2.subs(c, cA)), d))
    print(f"[{time.time() - t0:.0f}s] S(A, H): deg_A =", sp.Poly(S, A).degree(), flush=True)

    # B-side: c = 2 + d - B^2 (1 + d) into P1, P2; eliminate d
    cB = 2 + d - B**2 * (1 + d)
    T = sp.factor(sp.resultant(sp.expand(P1.subs(c, cB)),
                               sp.expand(P2.subs(c, cB)), d))
    print(f"[{time.time() - t0:.0f}s] T(B, H): deg_B =", sp.Poly(T, B).degree(), flush=True)

    # (1 + A)(1 + B) - 4 X^2 = 0  =>  A = 4 X^2/(1 + B) - 1 into S; take numerator
    U = sp.Poly(sp.expand(sp.fraction(sp.together(
        S.subs(A, 4 * X**2 / (1 + B) - 1)))[0]), B)
    print(f"[{time.time() - t0:.0f}s] U(B, X, H): deg_B =", U.degree(), flush=True)

    Ph = sp.Poly(sp.expand(sp.resultant(U.as_expr(), sp.Poly(T, B).as_expr(), B)), X)
    print(f"[{time.time() - t0:.0f}s] Ph: deg_X =", Ph.degree(), flush=True)
    for fac, mult in sp.factor_list(Ph.as_expr())[1]:
        print("  factor deg_X =", sp.Poly(fac, X).degree(), "mult =", mult, flush=True)

    with open(os.path.join(HERE, "Ph.txt"), "w") as fh:
        fh.write(str(Ph.as_expr()))
    print("saved Ph.txt")


if __name__ == "__main__":
    main()
