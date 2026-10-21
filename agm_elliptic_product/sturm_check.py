"""Root pinning, exactly: F1(.; u) has one root in (0.77, 1) for u in [0.77, 1).

F1 is a quartic in Y = X^2:

    P_u(Y) = 256 u^2 Y^4 - (256 u^2 - 128 u) Y^3 - (32 u^2 + 64 u - 16) Y^2
             - (16 u^2 + 24 u + 8) Y + (u^2 - 1).

The argument that the number of roots of P_u in (0.77^2, 1) is constantly 1:

  1. The discriminant D(u) (degree 12 in u) is strictly negative on the
     whole parameter interval — certified by bernstein_sign, in exact
     rational arithmetic.  Hence no root is born, dies, or collides as
     u moves: the real-root count in any fixed Y-interval can change
     only through its endpoints (the leading coefficient 256 u^2 never
     vanishes either).
  2. The endpoint values never vanish for u in [0.77, 1): at Y = 0.77^2
     every coefficient of P_u(Y) as a polynomial in u is negative, and
     P_u(1) = (1 - u)(47 u + 7) > 0.  So no root crosses an endpoint.
  3. One exact Sturm count at a rational sample (u = 4/5) gives 1 root;
     by 1 and 2 the count is 1 for every u in [0.77, 1).

Since X -> X^2 is a bijection of (0, +infty), F1(x; u) = 0 has exactly
one solution x in (0.77, 1) for each such u: the root both orbits are
forced onto.  Both orbits in fact live in [sqrt(1+sqrt(2))/2, 1), a
subinterval (see README.md), so the induction h_l = g_l closes.

Run:  python3 sturm_check.py
"""

import os
import sys

import sympy as sp

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                "..", "src", "py"))
from interval_sign import bernstein_sign, sturm_count  # noqa: E402

u, Y = sp.symbols("u Y")
P = (256 * u**2 * Y**4 - (256 * u**2 - 128 * u) * Y**3
     - (32 * u**2 + 64 * u - 16) * Y**2 - (16 * u**2 + 24 * u + 8) * Y
     + (u**2 - 1))
LO, HI = sp.Rational(77, 100), sp.Integer(1)
A = sp.Rational(5929, 10000)  # 0.77^2


def main():
    D = sp.discriminant(P, Y)
    print("discriminant: deg_u =", sp.Poly(D, u).degree(),
          "| sign on [0.77, 1]:", bernstein_sign(D, u, LO, HI))
    print("P_u(0.77^2): sign:", bernstein_sign(sp.expand(P.subs(Y, A)), u, LO, HI))
    print("P_u(1) factored:", sp.factor(P.subs(Y, 1)))
    print("leading coefficient 256u^2: sign:", bernstein_sign(256 * u**2, u, LO, HI))
    for u0 in [sp.Rational(4, 5), sp.Rational(77, 100),
               sp.Rational(9, 10), sp.Rational(99, 100)]:
        print(f"u={u0}: roots in (0.5929, 1):", sturm_count(P.subs(u, u0), Y, A, 1),
              "| roots in (0, 10):", sturm_count(P.subs(u, u0), Y, 0, 10))


if __name__ == "__main__":
    main()
