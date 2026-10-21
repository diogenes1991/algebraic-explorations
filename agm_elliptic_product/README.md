# The dedicated reader's exercise: a direct proof that \(h_l = g_l\)

In a [Quora answer](https://www.quora.com/Let-a_1-0-a_2-1-and-a_n-sqrt-frac-a_-n-1-a_-n-2-2-cdot-a_-n-1-for-n-geqslant-3-Is-it-true-that-lim-limits_-n-to-infty-a_n-frac-1-pi-operatorname-B-left-frac-1-2-frac-3-4-right-where-operatorname-B-x_1-x_2-is-the/answer/Di%C3%B3genes-Figueroa)
I showed that the recursion

\[
a_1 = 0, \qquad a_2 = 1, \qquad
a_n = \sqrt{\frac{a_{n-1} + a_{n-2}}{2} \cdot a_{n-1}} \quad (n \geqslant 3)
\]

satisfies \(\displaystyle \lim_{n \to \infty} a_n = \frac{1}{\pi} B\!\left(\frac12, \frac34\right)\).
The proof there recast the problem twice. First, with \(w_n = a_{n+2}/a_{n+3}\) the
recursion becomes first order, \(w_{n+1} = 1/\sqrt{(1+w_n)/2}\) with \(w_0 = \sqrt 2\),
and the limit becomes the infinite product \(a_\infty = \prod_{l \geqslant 0} g_l\) with
\(g_l = 1/(w_{2l} w_{2l+1})\). Second, an infinite product expansion for the inverse
Jacobi elliptic function \(\operatorname{arccn}\), built by descending through its
half-angle formulas, evaluates at \((y, k) = (0, i)\) to
\(\operatorname{arccn}(0, i) = \pi / B(1/2, 3/4)\), and the factors of *that* product are

\[
h_l = \sqrt{\frac{1+c_l}{2} \cdot \frac{1+d_l}{2}},
\qquad
\begin{aligned}
c_{l+1} &= \sqrt{\tfrac{c_l + d_l}{1 + d_l}}, & c_0 &= 0,\\
d_{l+1} &= \sqrt{1 + \tfrac{1 - c_l}{1 + d_l}}, & d_0 &= \sqrt 2 .
\end{aligned}
\]

What the answer did **not** do was prove \(h_l = g_l\). It asserted the two sequences
have the same first term and the same recurrence, displayed the two recurrences as
monstrous nested radicals, and left their equality *"as an exercise for the dedicated
reader."* This document is the dedicated reader's reply: a direct, algebraic proof
that \(h_l = g_l\) for all \(l\), by exhibiting a polynomial that both sequences
satisfy, showing it has only one admissible root, and inducting. The plan:

1. **One tower, one polynomial.** Eliminating the \(w\)'s between \(g_l\) and
   \(g_{l+1}\) gives a single polynomial relation, which factors — and the factor
   that matters has only five terms.
2. **Two sequences, one circle.** The \(h\)-side carries the invariant
   \(c_l^2 + d_l^2 = 2\); its elimination is far larger (degree 128), yet the
   degree-8 polynomial of step 1 divides it *exactly*.
3. **Pinning the root.** For each fixed \(u\) in the range of the orbits, the
   degree-8 polynomial has exactly one root in that range — proved with a
   discriminant sign certificate and Sturm's theorem, in exact rational arithmetic.
4. **Staying in range.** Both orbits are confined to
   \([\tfrac12\sqrt{1+\sqrt2},\, 1)\) by elementary bounds, so the induction closes.

## 1. The g-side: one tower, one polynomial

Write \(G = g_l\) and \(w = w_{2l}\), \(v = w_{2l+1}\). Since \(v^2 = 2/(1+w)\) and
\(G = 1/(wv)\), squaring gives \(G^2 = \dfrac{1+w}{2w^2}\), that is,

\[
2G^2 w^2 - w - 1 = 0,
\qquad\text{so}\qquad
w = \frac{1 + \sqrt{8G^2 + 1}}{4G^2}.
\]

(The radicand \(8G^2 + 1\) is the one haunting the nested radicals of the original
post; now it has a name and a birthplace.) Two more iterates of
\(w \mapsto 1/\sqrt{(1+w)/2}\) produce \(w_{2l+2}\) and \(w_{2l+3}\), and
\(g_{l+1} = 1/(w_{2l+2} w_{2l+3})\) is therefore an algebraic function of \(G\)
built from three nested square roots, with no relations among them. Eliminating
the tower — each relation is linear in the previous variable, so the elimination
is a chain of substitutions closed by a single resultant — yields a polynomial
\(P_g(x; G)\) of degree \(32\) in \(x = g_{l+1}\). It factors over \(\mathbb{Q}\) as

\[
P_g \;=\; 2^{20}\, \bigl(F_0 \cdot F_1\bigr)^{2},
\]

where \(F_1\) is the five-term polynomial

\[
F_1(x; u) = 256u^2 x^8 - (256u^2 - 128u)\, x^6 - (32u^2 + 64u - 16)\, x^4
- (16u^2 + 24u + 8)\, x^2 + (u^2 - 1),
\]

a quartic in \(x^2\), and \(F_0(x; u) = F_1(x; -u)\): the two factors differ only
in the sign of the odd-\(u\) terms. They are the two sheets of the radical tower,
Galois conjugates of each other. Numerically, the \(g\)-orbit annihilates \(F_1\)
at every step (residuals \(\sim 10^{-13}\)) and never comes near \(F_0\)
(residuals \(\geqslant 50\)): our sequence lives on the \(F_1\) sheet. The identity
\(P_g = 2^{20} (F_0 F_1)^2\) has been verified independently in FORM
(`check_factorization.frm` prints `DIFF = 0`).

## 2. The h-side: two sequences, one circle

The \(h\)-side looks like a two-dimensional problem, but it is not. At \(l = 0\),
\(d_0^2 = 2 - c_0^2\), and the circle is preserved:

\[
c_{l+1}^2 + d_{l+1}^2
= \frac{(c_l + d_l) + (2 + d_l - c_l)}{1 + d_l}
= \frac{2 + 2d_l}{1 + d_l} = 2 .
\]

So \(c_l^2 + d_l^2 = 2\) for all \(l\): one effective parameter, not two. Squaring
the recurrences and adjoining the definition \(4h_l^2 = (1+c_l)(1+d_l)\) gives a
polynomial system in \((c_l, d_l, c_{l+1}, d_{l+1})\) over the parameter
\(H = h_l\), with \(x = h_{l+1}\) defined by \(4x^2 = (1+c_{l+1})(1+d_{l+1})\).
Eliminating the four unknowns (resultants again; the last equation is linear in
\(c_{l+1}\), which keeps the final step rational) produces a resultant
\(P_h(x; H)\) of degree \(128\) in \(x\) and \(64\) in \(H\). It factors as

\[
P_h \;=\; 2^{64}\, H^{32}\, f_1 f_2 f_3^{2}\, F_1(H, X)^{2}\, f_5^{2} f_6^{2},
\]

with \(f_1, f_2, f_3, f_5\) of degree \(8\) in \(x\) and \(f_6\) of degree \(32\) —
and the factor \(F_1\) appearing here is *exactly* the polynomial of §1:
dividing \(F_1\) into \(P_h\) leaves quotient a product of the remaining factors
and remainder zero. In particular

\[
F_1(h_{l+1};\, h_l) = 0 \qquad \text{for all } l,
\]

as an exact algebraic identity, not a numerical coincidence. The other factors
are not impostors so much as other sheets: each corresponds to a choice of signs
in the squared recurrences, and on the actual orbit every one of them misses by
\(\geqslant 0.39\), while \(F_1\)'s residuals are \(\leqslant 7.1 \times 10^{-14}\)
over the first six pairs. (An earlier version of this argument, in a notebook
since lost, found precisely this shape: one polynomial of much higher degree, and
the other one dividing it.)

## 3. Pinning the root

A shared polynomial is not yet a shared sequence: \(F_1(\cdot; u) = 0\) has up to
eight roots, and the induction needs to know that \(g_{l+1}\) and \(h_{l+1}\)
are the *same* one. Read \(F_1\) as a quartic \(P_u(Y)\) in \(Y = x^2\):

\[
P_u(Y) = 256u^2 Y^4 - (256u^2 - 128u) Y^3 - (32u^2 + 64u - 16) Y^2
- (16u^2 + 24u + 8) Y + (u^2 - 1).
\]

**Lemma.** *For every \(u \in [0.77, 1)\), the equation \(F_1(x; u) = 0\) has
exactly one solution \(x \in (0.77, 1)\).*

*Proof.* We count roots of \(P_u\) in \(Y \in (0.77^2, 1)\) and argue the count
cannot change with \(u\).

- *No collisions.* The discriminant \(D(u)\) of \(P_u\) is a polynomial of degree
  \(12\) in \(u\), and it is **strictly negative on the whole interval**
  \([0.77, 1]\) — certified exactly, by rewriting \(D\) in the Bernstein basis of
  the interval and checking that every coefficient is negative (exact rational
  arithmetic; see `sturm_check.py` and `src/py/interval_sign.py`). With
  \(D(u) \neq 0\) throughout, no root of \(P_u\) is ever born, dies, or collides
  as \(u\) moves, and the leading coefficient \(256u^2\) never vanishes; so the
  number of real roots in any fixed \(Y\)-interval can change only through the
  interval's endpoints.
- *Sealed endpoints.* At \(Y = 1\): \(P_u(1) = (1 - u)(47u + 7) > 0\) for
  \(u < 1\). At \(Y = 0.77^2\): every coefficient of \(P_u(0.77^2)\) as a
  polynomial in \(u\) is negative, so \(P_u(0.77^2) < 0\) for all \(u \geqslant 0\).
  Neither endpoint value ever vanishes, so no root crosses either boundary.
- *One sample count.* At \(u = 4/5\), Sturm's theorem (exact rational arithmetic)
  counts exactly **one** root of \(P_{4/5}\) in \((0.77^2, 1)\) — in fact exactly
  one root with \(Y > 0\) at all.

By the three bullets the count is one for every \(u \in [0.77, 1)\), and since
\(x \mapsto x^2\) is a bijection of \((0, \infty)\), the same holds for
\(F_1(x; u)\) on \((0.77, 1)\). \(\square\)

## 4. Both orbits stay in range

**The \(g\)-orbit.** If \(w_{2l} \in [1, \sqrt 2]\) — true at \(l = 0\) — then
\(w_{2l+1} = \sqrt{2/(1 + w_{2l})} \in [\sqrt{2/(1+\sqrt2)},\, 1]\) and applying
the map once more gives \(w_{2l+2} \in [1, \sqrt 2]\) again, so the claim holds
for all \(l\). The product is \(w_{2l} w_{2l+1} = \varphi(w_{2
...[truncated 4019 chars]