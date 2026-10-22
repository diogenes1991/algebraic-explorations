# A nested mean, an elliptic product, and the dedicated reader's exercise

*Diógenes Figueroa and Albert (Muse Spark)*

This is the whole journey in one place. It began as a
[Quora answer](https://www.quora.com/Let-a_1-0-a_2-1-and-a_n-sqrt-frac-a_-n-1-a_-n-2-2-cdot-a_-n-1-for-n-geqslant-3-Is-it-true-that-lim-limits_-n-to-infty-a_n-frac-1-pi-operatorname-B-left-frac-1-2-frac-3-4-right-where-operatorname-B-x_1-x_2-is-the/answer/Di%C3%B3genes-Figueroa)
to the question: for

\[
a_1 = 0, \qquad a_2 = 1, \qquad
a_n = \sqrt{\frac{a_{n-1} + a_{n-2}}{2} \cdot a_{n-1}} \quad (n \geqslant 3),
\]

is it true that \(\displaystyle \lim_{n \to \infty} a_n = \frac{1}{\pi} B\!\left(\frac12, \frac34\right)\),
where \(B\) is the Beta function? The answer is yes — but the original post
proved it by identifying the recursion, term by term, with an infinite product
coming from the Jacobi elliptic functions, and the identification itself was
left *"as an exercise for the dedicated reader."* What follows is the post
done over, reorganized but with the same journey: the recursion first, then
the elliptic product, then their evaluation — and this time the exercise is
done too, directly and algebraically, with the computation broken into
human-sized steps.

The route, in outline:

1. The two-term recursion collapses to a first-order recursion for the ratios
   \(w_n = a_{n+2}/a_{n+3}\), and the limit becomes an infinite product
   \(\prod_l g_l\).
2. Descending through the half-angle formulas of \(\operatorname{arccn}\)
   produces a second infinite product, \(\prod_l h_l\), and the integral
   representation of \(\operatorname{arccn}\) evaluates it at
   \((y, k) = (0, i)\): it equals \(B(1/2, 3/4)/\pi\) *provided* the factors
   agree with those of the first product.
3. The dedicated reader's exercise — \(h_l = g_l\) — is proved by elimination
   in stages. Each sequence satisfies a polynomial relation between
   consecutive terms; the relation for \(g\) has only five terms, the one for
   \(h\) is of degree \(128\), and the five-term one **divides** the big one.
   A root-pinning lemma then forces the two sequences to take the same root
   at every step.

## 1. The recursion, recast

Each term \(a_n\) is the geometric mean of \(a_{n-1}\) and the arithmetic mean
of \(a_{n-1}\) and \(a_{n-2}\). A geometric mean lies between its two entries,
so \(a_n\) lies between \(a_{n-1}\) and \(\frac{a_{n-1} + a_{n-2}}{2}\), hence
between \(a_{n-1}\) and \(a_{n-2}\): the sequence brackets its limit, and

\[
\bigl|a_n - a_{n-1}\bigr| \;\leqslant\; \Bigl|\frac{a_{n-1} + a_{n-2}}{2} - a_{n-1}\Bigr|
\;=\; \tfrac12 \bigl|a_{n-1} - a_{n-2}\bigr|,
\]

so the gaps contract by at least a factor of \(2\) at every step and
\(a_n \to a_\infty\) for some \(a_\infty\). (Numerically,
\(a_\infty \approx 0.7627\).)

Now recast the recursion as a first-order one. Set

\[
w_n = \frac{a_{n+2}}{a_{n+3}}, \qquad w_0 = \frac{a_2}{a_3} = \sqrt 2 .
\]

Dividing the recursion at step \(n+3\) by \(a_{n+2}\) gives
\(\dfrac{a_{n+3}}{a_{n+2}} = \sqrt{\dfrac{1 + w_n}{2}}\) with a shift of index,
i.e.

\[
w_{n+1} = \frac{1}{\sqrt{(1 + w_n)/2}}, \qquad w_0 = \sqrt 2 .
\]

Group the ratios in pairs and define

\[
g_l = \frac{1}{w_{2l}\, w_{2l+1}} .
\]

Since \(w_{2l} w_{2l+1} = \dfrac{a_{2l+2}}{a_{2l+3}} \cdot \dfrac{a_{2l+3}}{a_{2l+4}}
= \dfrac{a_{2l+2}}{a_{2l+4}}\), the partial products telescope:
\(\prod_{l=0}^{L-1} g_l = a_{2L+2}/a_2 = a_{2L+2}\), and therefore

\[
a_\infty = \prod_{l \geqslant 0} g_l, \qquad
g_0 = \frac{1}{w_0 w_1} = \frac{\sqrt{1 + \sqrt 2}}{2} \approx 0.7769 .
\]

(The value of \(g_0\): \(w_1 = \sqrt{2/(1+\sqrt 2)}\), so
\(g_0^2 = \frac{1}{2} \cdot \frac{1 + \sqrt 2}{2} = \frac{1+\sqrt2}{4}\).)
Everything now rests on recognising the product \(\prod_l g_l\) — and
products over sequences defined by square roots of rational functions are
exactly what the elliptic functions produce.

## 2. The elliptic side: a product for \(\operatorname{arccn}\)

The Jacobi elliptic functions \(\operatorname{sn}, \operatorname{cn},
\operatorname{dn}\) generalize the trigonometric functions: they depend on an
argument \(u\) and a modulus \(k\), and satisfy the "trigonometric" identities

\[
\operatorname{sn}^2 u + \operatorname{cn}^2 u = 1,
\qquad
\operatorname{dn}^2 u + k^2 \operatorname{sn}^2 u = 1,
\]

with \(\operatorname{sn} u \sim u\) as \(u \to 0\). The inverse of
\(\operatorname{cn}\) has the integral representation

\[
\operatorname{arccn}(y, k)
= \int_y^1 \frac{dt}{\sqrt{(1 - t^2)\,(1 - k^2 + k^2 t^2)}} ,
\]

as one sees by substituting \(t = \operatorname{cn} u\) and using the two
identities above.

**The idea.** For trigonometric functions one recovers an angle from its
repeated halvings: \(\theta = \lim_l 2^l \sin(\theta / 2^l)\), because
\(\sin t / t \to 1\). The same must work here: if
\(U = \operatorname{arccn}(y, k)\), then

\[
U = \lim_{l \to \infty} 2^l \, \operatorname{sn}\!\bigl(U / 2^l\bigr),
\]

and the half-angle formulas turn the right-hand side into a product. The one
half-angle formula we need is

\[
\operatorname{sn}^2 \frac{u}{2} = \frac{1 - \operatorname{cn} u}{1 + \operatorname{dn} u}
\]

(see e.g. DLMF §22.5); the other two follow from it through the identities:
\(\operatorname{cn}^2 \frac{u}{2} = 1 - \operatorname{sn}^2 \frac{u}{2}\) and
\(\operatorname{dn}^2 \frac{u}{2} = 1 - k^2 \operatorname{sn}^2 \frac{u}{2}\),
that is,

\[
\operatorname{cn}^2 \frac{u}{2} = \frac{\operatorname{cn} u + \operatorname{dn} u}{1 + \operatorname{dn} u},
\qquad
\operatorname{dn}^2 \frac{u}{2} = \frac{1 + \operatorname{dn} u - k^2 \bigl(1 - \operatorname{cn} u\bigr)}{1 + \operatorname{dn} u}.
\]

So define the descent sequences, for \(U = \operatorname{arccn}(y, k)\),

\[
c_l = \operatorname{cn}\!\bigl(U / 2^l\bigr), \qquad
d_l = \operatorname{dn}\!\bigl(U / 2^l\bigr), \qquad
e_l = \operatorname{sn}\!\bigl(U / 2^l\bigr),
\]

with \(c_0 = y\) and \(d_0 = \operatorname{dn}(U) = \sqrt{1 - k^2(1 - y^2)}\).
The half-angle formulas give the descent (all roots positive in the range
that will concern us):

\[
c_{l+1} = \sqrt{\frac{c_l + d_l}{1 + d_l}},
\qquad
d_{l+1} = \sqrt{\frac{1 + d_l - k^2 (1 - c_l)}{1 + d_l}},
\qquad
e_{l+1}^2 = \frac{1 - c_l}{1 + d_l}.
\]

Now compare one level with the next. Since \(e_l^2 = 1 - c_l^2 = (1 - c_l)(1 + c_l)\),

\[
\frac{e_l^2}{4\, e_{l+1}^2}
= \frac{(1 - c_l)(1 + c_l)}{4\, (1 - c_l)/(1 + d_l)}
= \frac{(1 + c_l)(1 + d_l)}{4},
\qquad\text{so}\qquad
2\, e_{l+1} = \frac{e_l}{H_l},
\quad\text{where}\quad
H_l(y, k) = \frac12 \sqrt{(1 + c_l)(1 + d_l)} .
\]

Telescoping, \(2^l e_l = e_0 \big/ \prod_{j < l} H_j(y, k)\). But
\(e_l = \operatorname{sn}(U/2^l) \sim U/2^l\), so \(2^l e_l \to U\), and with
\(e_0 = \operatorname{sn}(U) = \sqrt{1 - y^2}\) we get the product expansion,
valid for general \((y, k)\):

\[
\operatorname{arccn}(y, k) = \frac{\sqrt{1 - y^2}}{\prod_{l \geqslant 0} H_l(y, k)} .
\]

Rename \(a = c\), \(b = d\) if you like; this is the expansion the original
post wrote down. What remains is to feed it the right point.

## 3. Evaluation at \((y, k) = (0, i)\)

Take \(y = 0\) and \(k = i\) (so \(k^2 = -1\)). Then

\[
c_0 = 0, \qquad d_0 = \sqrt{1 - (-1)(1 - 0)} = \sqrt 2,
\]

and the descent becomes the concrete recursion

\[
c_{l+1} = \sqrt{\frac{c_l + d_l}{1 + d_l}}, \qquad
d_{l+1} = \sqrt{1 + \frac{1 - c_l}{1 + d_l}},
\qquad
h_l := H_l(0, i) = \sqrt{\frac{1 + c_l}{2} \cdot \frac{1 + d_l}{2}} .
\]

Since \(\sqrt{1 - y^2} = 1\), the product expansion says
\(\operatorname{arccn}(0, i) = 1 \big/ \prod_l h_l\). The integral
representation at this point is an ordinary one:

\[
\operatorname{arccn}(0, i) = \int_0^1 \frac{dt}{\sqrt{(1 - t^2)(2 - t^2)}} .
\]

Evaluate it in two substitutions. First \(s = 1 - t^2\), so
\(2 - t^2 = 1 + s\) and \(dt = -ds / (2\sqrt{1 - s})\); the two factors
\((1 - s)\) and \((1 + s)\) merge into \(1 - s^2\):

\[
\operatorname{arccn}(0, i)
= \frac12 \int_0^1 s^{-1/2} \bigl(1 - s^2\bigr)^{-1/2} \, ds .
\]

Then \(r = s^2\), \(ds = dr / (2\sqrt r)\):

\[
\operatorname{arccn}(0, i)
= \frac14 \int_0^1 r^{-3/4} (1 - r)^{-1/2} \, dr
= \frac14 B\!\left(\frac14, \frac12\right).
\]

One Gamma shift turns this into the advertised form:
\(\frac14 B(1/4, 1/2) = \dfrac{\sqrt\pi\, \Gamma(1/4)}{4\, \Gamma(3/4)}\) while
\(\dfrac{\pi}{B(1/2, 3/4)} = \dfrac{\pi\, \Gamma(5/4)}{\Gamma(1/2)\Gamma(3/4)}
= \dfrac{\pi \cdot \frac14 \Gamma(1/4)}{\sqrt\pi\, \Gamma(3/4)}\) — the same
number, \(\approx 1.3110\).

So: **if** \(h_l = g_l\) for every \(l\), then

\[
\prod_{l \geqslant 0} g_l = \prod_{l \geqslant 0} h_l
= \frac{1}{\operatorname{arccn}(0, i)} = \frac{1}{\pi} B\!\left(\frac12, \frac34\right),
\]

and §1 says the left side is \(a_\infty\). The first terms are encouraging:
\(h_0 = \frac12\sqrt{(1 + 0)(1 + \sqrt 2)} = \frac{\sqrt{1 + \sqrt 2}}{2} = g_0\).
In the original post the two recurrences were then displayed as nested
radicals in \(g_l\) and \(h_l\) — monsters of the shape
\(\sqrt{8 g_l^2 + 1}\) iterated three deep — declared to be the *same*
recurrence, and their equality was left as an exercise for the dedicated
reader. The rest of this document is that exercise, done directly.

## 4. The exercise: \(h_l = g_l\), by elimination in stages

The strategy is old-fashioned. Forget the radicals; ask instead for a
*polynomial* relation between consecutive terms. We compute such a relation
for the \(g\)-sequence (§4.1) and for the \(h\)-sequence (§4.2), with the
elimination broken into intermediate steps — rungs — so that no single step
asks you to swallow a resultant whole. The punchline is that the two
computations share a small polynomial \(F_1\) (§4.3), and a pinning lemma
(§4.4) plus range control (§4.5) turn "same polynomial" into "same sequence"
(§4.6).

### 4.1 The \(g\)-side in four rungs

Write \(G = g_l\), \(X = g_{l+1}\), and name the intermediate ratios
\(w = w_{2l}\), \(v = w_{2l+1}\), \(p = w_{2l+2}\), \(q = w_{2l+3}\). The
definitions of §1 are the polynomial system

\[
2G^2 w^2 - w - 1 = 0, \qquad
v^2 (1 + w) = 2, \qquad
p^2 (1 + v) = 2, \qquad
q^2 (1 + p) = 2, \qquad
X p q = 1,
\]

where the first equation is \(G = 1/(wv)\) squared, using \(v^2 = 2/(1+w)\).
Each of the middle equations is linear in the *previous* variable, so each
variable can be solved for in terms of the next:
\(w = (2 - v^2)/v^2\), \(v = (2 - p^2)/p^2\), \(p = (2 - q^2)/q^2\).
Elimination is substitution, one variable at a time.

**Rung 1: eliminate \(w\).** Substituting \(w = (2 - v^2)/v^2\) into
\(2G^2 w^2 - w - 1 = 0\) and clearing \(v^4\) gives a *three-term* polynomial,

\[
R_1(v; G) = 2G^2 v^4 - (8G^2 + 2)\, v^2 + 8G^2
= 2\,\bigl(G v^2 - 2G - v\bigr)\bigl(G v^2 - 2G + v\bigr).
\]

Already the pattern of the whole computation is visible: \(R_1\) is a product
of two factors differing only in a sign — two sheets of the radical tower,
Galois conjugates of each other.

**Rung 2: eliminate \(v\).** Substituting \(v = (2 - p^2)/p^2\) into \(R_1\)
and clearing \(p^8\) doubles the degree but not the complexity:

\[
R_2(p; G) = 2\, A_-(p; G)\, A_+(p; G),
\qquad
A_\sigma(p; G) = (G + \sigma)\, p^4 + (4G - 2\sigma)\, p^2 - 4G,
\quad \sigma = \pm 1 .
\]

Each \(A_\sigma\) is a three-term quartic in \(p\) (a quadratic in \(p^2\)),
and the two factors are again conjugates: \(A_\sigma\) at \(-G\) is
\(-A_{-\sigma}\) at \(G\).

**Rung 3: eliminate \(p\).** One more substitution, \(p = (2 - q^2)/q^2\),
cleared by \(q^{16}\):

\[
R_3(q; G) = 2\, B_-(q; G)\, B_+(q; G),
\]
\[
B_\sigma(q; G) = (G + \sigma)\, q^8 - 24G\, q^6 + (40G - 16\sigma)\, q^4
- 32(G - \sigma)\, q^2 + 16(G - \sigma),
\quad \sigma = \pm 1 .
\]

Each \(B_\sigma\) has five terms, is a quartic in \(q^2\), and
\(B_\sigma\) at \(-G\) is \(-B_{-\sigma}\) at \(G\). Three substitutions in,
the worst polynomial on the table has degree \(16\) in \(q\) and nine terms.

**Rung 4: the last resultant, one factor at a time.** The closing relation
\(X p q = 1\) with \(p = (2 - q^2)/q^2\) becomes
\(E(q; X) := X^2 (2 - q^2)^2 - q^2 = 0\), quadratic in \(X\) and quartic in
\(q\). The resultant \(\operatorname{Res}_q(R_3, E)\) is the elimination's
output \(P_g(X; G)\) — but compute it per factor. Resultants are
multiplicative in the first argument, and the exact answers are small:

\[
\operatorname{Res}_q\bigl(B_-(q; G),\, E(q; X)\bigr) = 256\, F_1(X; G)^2,
\qquad
\operatorname{Res}_q\bigl(B_+(q; G),\, E(q; X)\bigr) = 256\, F_0(X; G)^2,
\]

where \(F_1\) is the five-term polynomial

\[
F_1(x; u) = 256u^2 x^8 - (256u^2 - 128u)\, x^6 - (32u^2 + 64u - 16)\, x^4
- (16u^2 + 24u + 8)\, x^2 + (u^2 - 1),
\]

a quartic in \(x^2\), and \(F_0(x; u) = F_1(x; -u)\), its conjugate sheet.
The factor \(2\) in \(R_3 = 2 B_- B_+\) contributes
\(2^{\deg_q E} = 2^4 = 16\), and \(256^2 \cdot 16 = 2^{20}\), so altogether

\[
P_g \;=\; 2^{20}\, \bigl(F_0 \cdot F_1\bigr)^{2},
\qquad \deg_X P_g = 32 .
\]

The degree bookkeeping is transparent at this granularity:
\(\deg_v R_1 = 4\), \(\deg_p R_2 = 8\), \(\deg_q R_3 = 16\), and the final
resultant against a relation of \(X\)-degree \(2\) gives
\(\deg_X P_g = 16 \cdot 2 = 32 = (8 + 8) \cdot 2\), matching the two squared
degree-\(8\) factors. Numerically, the \(g\)-orbit annihilates \(F_1\) at
every step (residuals \(\sim 10^{-13}\)) and never comes near \(F_0\)
(residuals \(\geqslant 50\)): our sequence lives on the \(F_1\) sheet, and

\[
F_1(g_{l+1};\, g_l) = 0 \qquad \text{for all } l .
\]

The identity \(P_g = 2^{20} (F_0 F_1)^2\) has also been verified
independently in FORM (`check_factorization.frm` prints `DIFF = 0`), and
`g_side_elimination.py` prints each rung above as it computes it.

### 4.2 The \(h\)-side in three rungs

The \(h\)-side looks like a two-dimensional problem, but it is not. At
\(l = 0\), \(d_0^2 = 2 - c_0^2\), and the circle is preserved:

\[
c_{l+1}^2 + d_{l+1}^2
= \frac{(c_l + d_l) + (2 + d_l - c_l)}{1 + d_l}
= \frac{2 + 2d_l}{1 + d_l} = 2 .
\]

So \(c_l^2 + d_l^2 = 2\) for all \(l\): one effective parameter, not two.
Write \((c, d) = (c_l, d_l)\), \((A, B) = (c_{l+1}, d_{l+1})\),
\(H = h_l\), \(X = h_{l+1}\). Squaring the recurrences of §3 and adjoining
the definition of \(h\) gives the polynomial system

\[
c^2 + d^2 - 2 = 0, \qquad
(1 + c)(1 + d) - 4H^2 = 0,
\]
\[
A^2 (1 + d) - (c + d) = 0, \qquad
B^2 (1 + d) - (2 + d - c) = 0, \qquad
(1 + A)(1 + B) - 4X^2 = 0 .
\]

**Rung 1: eliminate \((c, d)\), one successor at a time.** From the third
equation, \(c = A^2 (1 + d) - d\); substituting this into the first two
equations makes both of them *quadratics in \(d\)*, and their resultant in
\(d\) is a single relation between \(A\) and \(H\). Doing the same with
\(c = 2 + d - B^2 (1 + d)\) from the fourth equation gives a relation
between \(B\) and \(H\). The two answers are the *same polynomial*:

\[
S(A; H) = 16 H^2 \, s(A; H), \qquad T(B; H) = 16 H^2 \, s(B; H),
\]
\[
s(Z; H) = H^2 Z^8 - 4H^2 Z^6 + \bigl(8H^2 + 1\bigr) Z^4
- \bigl(8H^2 + 2\bigr) Z^2 + 4H^2 .
\]

This is the \(h\)-side analogue of Rung 1 on the \(g\)-side, and it is just
as tame: \(s\) has five terms, is a quartic in \(Z^2\), of degree \(8\) in
\(Z\). At this stage \(c_{l+1}\) and \(d_{l+1}\) still satisfy *one and the
same* small equation over \(H\) — the explosion, such as it is, comes only
from coupling them.

**Rung 2: impose the definition of \(X\).** The last equation is linear in
\(A\): \(A = \dfrac{4X^2}{1 + B} - 1\). Substituting this into \(S\) and
taking the numerator gives \(U(B; X, H)\) with

\[
\deg_B U = 8, \qquad \deg_X U = 16, \qquad
U = 16 H^2 \, U_1,
\]

where \(U_1\), as a polynomial in \(B\), has nine terms (its coefficients are
polynomials in \(X\) and \(H\)). Note what did *not* happen: the degree in
the surviving variable \(B\) is still \(8\).

**Rung 3: the final resultant.** Now eliminate \(B\) between \(U\) and
\(T\): \(P_h(X; H) = \operatorname{Res}_B(U, T)\). The degree count can be
done before the computation: \(T\) has eight roots \(B\) (counted with
multiplicity), and \(U\) has degree \(16\) in \(X\), so the resultant —
essentially the product of \(U\) over those roots — has
\(\deg_X P_h = 8 \cdot 16 = 128\) (and \(\deg_H P_h = 64\)). The computed
\(P_h\) factors over \(\mathbb{Q}\) as

\[
P_h \;=\; 2^{64}\, H^{32}\, f_1\, f_2\, f_3^{2}\, F_1(H, X)^{2}\, f_5^{2}\, f_6^{2},
\]

where the factors are described by their degree in \(X\) and multiplicity:

- \(f_1, f_2\): degree \(8\), multiplicity \(1\) each;
- \(f_3, f_5\): degree \(8\), multiplicity \(2\) each;
- \(F_1\): degree \(8\), multiplicity \(2\) — **exactly the \(F_1\) of §4.1**,
  with \((u, x)\) read as \((H, X)\);
- \(f_6\): degree \(32\), multiplicity \(2\).

The degree audit closes: \(8 + 8 + 2(8 + 8 + 8) + 2 \cdot 32 = 128\).
Dividing \(F_1\) into \(P_h\) leaves quotient the product of the remaining
factors and remainder *zero*, so

\[
F_1(h_{l+1};\, h_l) = 0 \qquad \text{for all } l,
\]

as an exact algebraic identity, not a numerical coincidence. The other
factors are not impostors so much as other sheets: each corresponds to a
choice of signs in the squared recurrences, and on the actual orbit every
one of them misses by \(\geqslant 0.39\), while \(F_1\)'s residuals are
\(\leqslant 7.1 \times 10^{-14}\) over the first six pairs. `h_side_elimination.py`
prints the rungs (including the shared polynomial \(s\)), and
`check_divisibility.py` verifies the factorisation and the residuals.

That is the whole elimination, and it has the shape remembered from a lost
notebook version of this argument: one monstrous polynomial for \(h\)
(degree \(128\)), a much smaller one for \(g\) (degree \(8\), the
\(F_1\)-factor of a degree-\(32\) resultant), and *the smaller one divides
the bigger one*.

### 4.3 A shared polynomial is not yet a shared sequence

Both sequences satisfy \(F_1(\text{next};\ \text{current}) = 0\). But
\(F_1(\cdot\,; u) = 0\) has up to eight roots; the induction needs to know
that \(g_{l+1}\) and \(h_{l+1}\) are the *same* one. Read \(F_1\) as a
quartic \(P_u(Y)\) in \(Y = x^2\):

\[
P_u(Y) = 256u^2 Y^4 - (256u^2 - 128u) Y^3 - (32u^2 + 64u - 16) Y^2
- (16u^2 + 24u + 8) Y + (u^2 - 1).
\]

**Lemma (pinning).** *For every \(u \in [0.77, 1)\), the equation
\(F_1(x; u) = 0\) has exactly one solution \(x \in (0.77, 1)\).*

*Proof.* Count roots of \(P_u\) in \(Y \in (0.77^2, 1)\) and show the count
cannot change with \(u\).

- *No collisions.* The discriminant \(D(u)\) of \(P_u\) is a polynomial of
  degree \(12\) in \(u\), and it is **strictly negative on the whole
  interval** \([0.77, 1]\) — certified exactly, by rewriting \(D\) in the
  Bernstein basis of the interval and checking that every coefficient is
  negative (exact rational arithmetic; see `sturm_check.py` and
  `src/py/interval_sign.py`). With \(D(u) \neq 0\) throughout, no root of
  \(P_u\) is ever born, dies, or collides as \(u\) moves, and the leading
  coefficient \(256u^2\) never vanishes; so the number of real roots in any
  fixed \(Y\)-interval can change only through the interval's endpoints.
- *Sealed endpoints.* At \(Y = 1\): \(P_u(1) = (1 - u)(47u + 7) > 0\) for
  \(u < 1\). At \(Y = 0.77^2\): every coefficient of \(P_u(0.77^2)\) as a
  polynomial in \(u\) is negative, so \(P_u(0.77^2) < 0\) for all
  \(u \geqslant 0\). Neither endpoint value ever vanishes, so no root
  crosses either boundary.
- *One sample count.* At \(u = 4/5\), Sturm's theorem (exact rational
  arithmetic) counts exactly **one** root of \(P_{4/5}\) in \((0.77^2, 1)\) —
  in fact exactly one root with \(Y > 0\) at all.

By the three bullets the count is one for every \(u \in [0.77, 1)\), and
since \(x \mapsto x^2\) is a bijection of \((0, \infty)\), the same holds
for \(F_1(x; u)\) on \((0.77, 1)\). \(\square\)

### 4.4 Both orbits stay in range

**The \(g\)-orbit.** If \(w_{2l} \in [1, \sqrt 2]\) — true at \(l = 0\) —
then \(w_{2l+1} = \sqrt{2/(1 + w_{2l})} \in [\sqrt{2/(1+\sqrt2)},\, 1]\) and
applying the map once more gives \(w_{2l+2} \in [1, \sqrt 2]\) again, so the
claim holds for all \(l\). The product is
\(w_{2l} w_{2l+1} = \varphi(w_{2l})\) with
\(\varphi(w) = w\sqrt{2/(1+w)}\), which is increasing on \([1, \sqrt 2]\)
(its square is \(2w^2/(1+w)\), with positive derivative), with
\(\varphi(1) = 1\) and \(\varphi(\sqrt 2) = 1/g_0\). Therefore
\(g_l \in [g_0, 1)\) for all \(l\), with equality at the top only if
\(w_{2l} = 1\), a fixed point the orbit never reaches.

**The \(h\)-orbit.** The arc \(0 \leqslant c \leqslant 1 \leqslant d
\leqslant \sqrt 2\) of the circle \(c^2 + d^2 = 2\) is invariant: on it,
\(c_{l+1}^2 = \dfrac{c_l + d_l}{1 + d_l} \leqslant 1\) (since
\(c_l \leqslant 1\)) and \(1 \leqslant d_{l+1}^2 = \dfrac{2 + d_l - c_l}{1 + d_l} \leqslant 2\).
With \(s = c + d\) ranging over \([\sqrt 2, 2]\) on this arc and
\(cd = (s^2 - 2)/2\),

\[
(1 + c)(1 + d) = 1 + s + cd = \frac{s(s + 2)}{2},
\qquad\text{so}\qquad
h_l^2 = \frac{s(s + 2)}{8} \in \left[\frac{1 + \sqrt 2}{4},\, 1\right],
\]

increasing in \(s\); the top value \(1\) is attained only at
\((c, d) = (1, 1)\), the fixed point of the recurrences on the arc, which
the orbit — starting at \((0, \sqrt 2)\) — never reaches. Hence
\(h_l \in \bigl[\tfrac12\sqrt{1 + \sqrt 2},\, 1\bigr)\) for all \(l\).

Both orbits therefore live in
\(\bigl[\tfrac12\sqrt{1 + \sqrt 2},\, 1\bigr) \subset (0.77, 1)\), since
\(\tfrac12\sqrt{1 + \sqrt 2} \approx 0.7769 > 0.77\).

### 4.5 The induction

**Base.** \(h_0 = \tfrac12\sqrt{(1 + 0)(1 + \sqrt 2)} = \frac{\sqrt{1 + \sqrt 2}}{2} = g_0\),
by §3 and §1.

**Step.** Suppose \(h_l = g_l = u\), which lies in the interval of §4.4.
Then \(g_{l+1}\) is a root of \(F_1(\cdot\,; u)\) in \((0.77, 1)\) by §4.1,
and \(h_{l+1}\) is a root of \(F_1(\cdot\,; u)\) in \((0.77, 1)\) by §4.2.
By the pinning lemma of §4.3 there is only one such root. Hence
\(h_{l+1} = g_{l+1}\).

Therefore \(h_l = g_l\) for all \(l\), the two products of §1 and §3
coincide term by term, and

\[
\lim_{n \to \infty} a_n
= \prod_{l \geqslant 0} g_l = \prod_{l \geqslant 0} h_l
= \frac{1}{\operatorname{arccn}(0, i)}
= \frac{1}{\pi}\, B\!\left(\frac12, \frac34\right) \approx 0.7627 .
\]

The equality of the two nested-radical recurrences is no longer left as an
exercise. \(\square\)

## 5. A remark on non-real starts

There is a loose end from the original exploration: with a non-real start
the argument develops a snag. The snag is visible in §4.1 as the conjugate
factor \(F_0(x; u) = F_1(x; -u)\). Everything in §4.1–§4.2 is an identity
between polynomials and survives verbatim over \(\mathbb{C}\); what dies is
§4.3. The pinning argument is a statement about the real line — intervals,
signs, root counts — and over \(\mathbb{C}\) the polynomial identity cannot
see which sheet a given step of either iteration is on. This is the
classical sign-choice problem of the complex arithmetic-geometric mean,
already present in Gauss's work: the principal-root convention is a
genuinely real gift, and the proof above spends it.

## 6. Code companion

Every computation above is reproducible from this folder (Python + SymPy,
except the FORM cross-check):

- `orbits.py` — the two orbits numerically; identifies \(F_1\) as the
  annihilating factor (evidence, not proof).
- `g_side_elimination.py` — the four rungs of §4.1, printed as they are
  computed (\(R_1, R_2, R_3\) in factored form, then the per-factor
  resultants \(256 F_1^2\) and \(256 F_0^2\)); writes `Pg.txt`.
- `h_side_elimination.py` — the three rungs of §4.2: the shared polynomial
  \(s\) behind \(S\) and \(T\), the degrees of \(U\), then
  \(P_h = \operatorname{Res}_B(U, T)\); writes `Ph.txt` (\(\sim 10\) s).
- `check_divisibility.py` — factors `Ph.txt`, tests every factor against
  \(F_1\) and against the numerical \(h\)-orbit.
- `sturm_check.py` — the pinning certificates of §4.3; imports
  `bernstein_sign` / `sturm_count` from `../src/py/interval_sign.py`.
- `check_factorization.frm` — FORM cross-check of
  \(P_g = 2^{20} (F_0 F_1)^2\) (prints `DIFF = 0`).
- `Pg.txt`, `Ph.txt` — the generated resultants, committed so the checks
  run without redoing the eliminations.
- `agm_elliptic_product.tex` — a preprint-style version of this document,
  compilable to PDF with `pdflatex` for sharing.

Exact arithmetic only in proof-bearing steps; floats appear solely where
they *identify* which factor is ours — the proof never depends on them.
