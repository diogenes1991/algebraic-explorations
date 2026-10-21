"""Elimination on the g-side: the polynomial satisfied by (g_l, g_{l+1}).

The tower relations (with G = g_l, X = g_{l+1}, and w, v, p, q the
intermediate w-iterates w_{2l}, w_{2l+1}, w_{2l+2}, w_{2l+3}) are

    2 G^2 w^2 - w - 1 = 0        (from G = 1/(w v), v^2 = 2/(1+w))
    v^2 (1 + w) - 2 = 0
    p^2 (1 + v) - 2 = 0
    q^2 (1 + p) - 2 = 0
    X^2 p^2 q^2 - 1 = 0          (X = 1/(p q))

Each relation is linear in the previous variable, so elimination is a
chain of substitutions; one resultant at the end closes it.  The result
P_g(X; G) has degree 32 in X and factors over Q as

    P_g = 2^20 * (F0 * F1)^2,

with F1 the five-term degree-8 factor displayed below (a quartic in X^2)
and F0 its conjugate under G -> -G.  The identity P_g = 2^20 (F0 F1)^2 is
cross-checked in FORM by check_factorization.frm.

Run:  python3 g_side_elimination.py     (writes Pg.txt next to this file)
"""

import os

import sympy as sp

HERE = os.path.dirname(os.path.abspath(__file__))

F1 = ("256*G^2*X^8 - (256*G^2 - 128*G)*X^6 - (32*G^2 + 64*G - 16)*X^4"
      " - (16*G^2 + 24*G + 8)*X^2 + (G^2 - 1)")


def main():
    G, v, p, q, X = sp.symbols("G v p q X")

    # w = (2 - v^2)/v^2 into 2 G^2 w^2 - w - 1 = 0, clearing v^4
    w_expr = (2 - v**2) / v**2
    R1 = sp.Poly(sp.expand((2 * G**2 * w_expr**2 - w_expr - 1) * v**4), v)
    print("R1: deg_v =", R1.degree())

    # v = (2 - p^2)/p^2 into R1
    R2 = sp.Poly(sp.expand(R1.as_expr().subs(v, (2 - p**2) / p**2)
                           * p**(2 * R1.degree())), p)
    print("R2: deg_p =", R2.degree())

    # p = (2 - q^2)/q^2 into R2
    R3 = sp.Poly(sp.expand(R2.as_expr().subs(p, (2 - q**2) / q**2)
                           * q**(2 * R2.degree())), q)
    print("R3: deg_q =", R3.degree())

    # X^2 p^2 q^2 - 1 = 0 with p substituted: X^2 (2 - q^2)^2 - q^2 = 0
    rel = X**2 * (2 - q**2)**2 - q**2
    Pg = sp.Poly(sp.expand(sp.resultant(R3.as_expr(), rel, q)), X)
    print("Pg: deg_X =", Pg.degree())
    for fac, mult in sp.factor_list(Pg.as_expr())[1]:
        print("  factor deg_X =", sp.Poly(fac, X).degree(), "mult =", mult)

    with open(os.path.join(HERE, "Pg.txt"), "w") as fh:
        fh.write(str(Pg.as_expr()))
    print("saved Pg.txt")


if __name__ == "__main__":
    main()
