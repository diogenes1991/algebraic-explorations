"""The two orbits, numerically: identification of the shared recurrence.

Builds the g-orbit (from the w-tower of the nested-mean recursion) and the
h-orbit (from the (c, d) half-angle recurrences of arccn at k = i), and
evaluates the two candidate factors F0, F1 of the g-side resultant on
consecutive pairs of each orbit.  F1 annihilates both orbits at machine
precision; F0 (its u -> -u conjugate) does not come close.  This is an
*identification* step: it tells us which factor of the h-side resultant
must be proved to divide it, and which root the pinning lemma must pin.
The proof itself is exact (see check_divisibility.py and sturm_check.py).

Run:  python3 orbits.py
"""

import math

import sympy as sp

G, X = sp.symbols("G X")

F1 = (256 * G**2 * X**8 - (256 * G**2 - 128 * G) * X**6
      - (32 * G**2 + 64 * G - 16) * X**4 - (16 * G**2 + 24 * G + 8) * X**2
      + (G**2 - 1))
F0 = sp.expand(F1.subs(G, -G))  # only the odd-G terms flip sign


def g_orbit(n):
    """g_l = 1 / (w_{2l} w_{2l+1}),  w_{m+1} = 1/sqrt((1+w_m)/2),  w_0 = sqrt(2)."""
    w = math.sqrt(2.0)
    out = []
    for _ in range(n):
        w_next = 1.0 / math.sqrt((1.0 + w) / 2.0)
        out.append(1.0 / (w * w_next))
        w = 1.0 / math.sqrt((1.0 + w_next) / 2.0)  # w_{2l+2}
    return out


def h_orbit(n):
    """h_l = sqrt((1+c_l)(1+d_l))/2 with the arccn half-angle recurrences at k = i."""
    c, d = 0.0, math.sqrt(2.0)
    out = []
    for _ in range(n):
        out.append(0.5 * math.sqrt((1.0 + c) * (1.0 + d)))
        c, d = (math.sqrt((c + d) / (1.0 + d)),
                math.sqrt(1.0 + (1.0 - c) / (1.0 + d)))
    return out


def main():
    g, h = g_orbit(6), h_orbit(6)
    print("orbits agree:", all(abs(a - b) < 1e-12 for a, b in zip(g, h)))
    print(" l      g_l        h_l      |F1(g)|     |F0(g)|     |F1(h)|     |F0(h)|")
    for l in range(5):
        row = [l, g[l], h[l],
               abs(float(sp.N(F1.subs({G: g[l], X: g[l + 1]}), 15))),
               abs(float(sp.N(F0.subs({G: g[l], X: g[l + 1]}), 15))),
               abs(float(sp.N(F1.subs({G: h[l], X: h[l + 1]}), 15))),
               abs(float(sp.N(F0.subs({G: h[l], X: h[l + 1]}), 15)))]
        print(f"{row[0]:2d}  {row[1]:.6f}  {row[2]:.6f}  "
              + "  ".join(f"{v:.2e}" for v in row[3:]))


if __name__ == "__main__":
    main()
