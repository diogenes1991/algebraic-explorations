"""Elimination on the g-side, in rungs: the polynomial satisfied by (g_l, g_{l+1}).

The tower relations (with G = g_l, X = g_{l+1}, and w, v, p, q the
intermediate w-iterates w_{2l}, w_{2l+1}, w_{2l+2}, w_{2l+3}) are

    2 G^2 w^2 - w - 1 = 0        (from G = 1/(w v), v^2 = 2/(1+w))
    v^2 (1 + w) - 2 = 0
    p^2 (1 + v) - 2 = 0
    q^2 (1 + p) - 2 = 0
    X^2 p^2 q^2 - 1 = 0          (X = 1/(p q))

Each relation is linear in the previous variable, so elimination is a
chain of substitutions w = (2 - v^2)/v^2, v = (2 - p^2)/p^2,
p = (2 - q^2)/q^2.  The intermediate results (the "rungs" of README SS4.1)
stay small and factored:

    R1(v; G) = 2 (G v^2 - 2G - v)(G v^2 - 2G + v)          deg_v = 4, 3 terms
    R2(p; G) = 2 A_-(p; G) A_+(p; G),  A_s = (G + s) p^4 + (4G - 2s) p^2 - 4G
    R3(q; G) = 2 B_-(q; G) B_+(q; G),
        B_s(q; G) = (G + s) q^8 - 24G q^6 + (40G - 16s) q^4
                    - 32 (G - s) q^2 + 16 (G - s)          deg_q = 16, 5 terms/factor

The final relation X^2 (2 - q^2)^2 - q^2 = 0 is then resultant-ed against
R3 one factor at a time:

    Res_q(B_-, E) = 256 F1(X; G)^2,   Res_q(B_+, E) = 256 F0(X; G)^2,

with F1 the five-term degree-8 factor (a quartic in X^2) and
F0(X; G) = F1(X; -G).  With the factor 2 of R3 contributing
2^(deg_q E) = 16, the total is P_g = 2^20 * (F0 * F1)^2, of degree 32
in X.  The identity P_g = 2^20 (F0 F1)^2 is cross-checked in FORM by
check_factorization.frm.

Run:  python3 g_side_elimination.py     (writes Pg.txt next to this file)
"""

import os

import sympy as sp

HERE = os.path.dirname(os.path.abspath(__file__))

F1 = ("256*G^2*X^8 - (256*G^2 - 128*G)*X^6 - (32*G^2 + 64*G - 16)*X^4"
      " - (16*G^2 + 24*G + 8)*X^2 + (G^2 - 1)")


def main():
    G, v, p, q, X = sp.symbols("G v p q X")

    # Rung 1: w = (2 - v^2)/v^2 into 2 G^2 w^2 - w - 1 = 0, clearing v^4
    w_expr = (2 - v**2) / v**2
    R1 = sp.Poly(sp.expand((2 * G**2 * w_expr**2 - w_expr - 1) * v**4), v)
    print("Rung 1  R1: deg_v =", R1.degree(), ", terms =", len(R1.terms()))
    print("        R1 =", sp.factor(R1.as_expr()))

    # Rung 2: v = (2 - p^2)/p^2 into R1, clearing p^(2*deg R1)
    R2 = sp.Poly(sp.expand(R1.as_expr().subs(v, (2 - p**2) / p**2)
                           * p**(2 * R1.degree())), p)
    print("Rung 2  R2: deg_p =", R2.degree(), ", terms =", len(R2.terms()))
    print("        R2 =", sp.factor(R2.as_expr()))

    # Rung 3: p = (2 - q^2)/q^2 into R2, clearing q^(2*deg R2)
    R3 = sp.Poly(sp.expand(R2.as_expr().subs(p, (2 - q**2) / q**2)
                           * q**(2 * R2.degree())), q)
    print("Rung 3  R3: deg_q =", R3.degree(), ", terms =", len(R3.terms()))
    print("        R3 =", sp.factor(R3.as_expr()))

    # Rung 4: resultant against X^2 (2 - q^2)^2 - q^2 = 0, one factor at a time
    rel = X**2 * (2 - q**2)**2 - q**2
    F1e = sp.expand(sp.sympify(F1))
    F0e = sp.expand(F1e.subs(G, -G))
    Bm = (G - 1) * q**8 - 24 * G * q**6 + (40 * G + 16) * q**4 \
        - 32 * (G + 1) * q**2 + 16 * (G + 1)
    Bp = (G + 1) * q**8 - 24 * G * q**6 + (40 * G - 16) * q**4 \
        - 32 * (G - 1) * q**2 + 16 * (G - 1)
    assert sp.expand(2 * Bm * Bp - R3.as_expr()) == 0
    res_m = sp.expand(sp.resultant(Bm, rel, q))
    res_p = sp.expand(sp.resultant(Bp, rel, q))
    print("Rung 4  Res_q(B_-, E) == 256*F1^2 :", sp.expand(res_m - 256 * F1e**2) == 0)
    print("        Res_q(B_+, E) == 256*F0^2 :", sp.expand(res_p - 256 * F0e**2) == 0)

    Pg = sp.Poly(sp.expand(sp.resultant(R3.as_expr(), rel, q)), X)
    print("Pg: deg_X =", Pg.degree())
    for fac, mult in sp.factor_list(Pg.as_expr())[1]:
        print("  factor deg_X =", sp.Poly(fac, X).degree(), "mult =", mult)
    assert sp.expand(Pg.as_expr() - 2**20 * (F0e * F1e)**2) == 0
    print("        Pg == 2^20 * (F0*F1)^2    : True")

    with open(os.path.join(HERE, "Pg.txt"), "w") as fh:
        fh.write(str(Pg.as_expr()))
    print("saved Pg.txt")


if __name__ == "__main__":
    main()
