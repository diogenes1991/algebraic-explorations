"""Exact sign certificates and real-root counts for univariate polynomials.

Two tools, both carried out in exact rational arithmetic (no floats anywhere):

``bernstein_sign(p, var, lo, hi)``
    Decide whether the polynomial ``p`` is strictly positive or strictly
    negative on the whole closed interval ``[lo, hi]``.  The polynomial is
    rewritten in the Bernstein basis of the interval; if every Bernstein
    coefficient has one strict sign, the polynomial has that sign on the
    interval (the Bernstein basis functions are positive inside the interval
    and sum to 1).  Mixed coefficients trigger a bisection and a recursive
    retry on each half.  Returns ``+1``, ``-1``, or ``None`` when no
    certificate is found (e.g. the polynomial genuinely changes sign, or
    touches zero inside the interval).

``sturm_count(p, var, a, b)``
    Number of distinct real roots of ``p`` in the interval ``(a, b]``,
    by Sturm's theorem.  Thin wrapper over SymPy's exact ``count_roots``,
    kept here so call sites read in the language of the proof.

Motivating use (see ``agm_elliptic_product/``): pinning a root of a
parametric polynomial ``F(x; u)`` to an interval for *every* value of the
parameter ``u`` in a range.  There the discriminant ``D(u)`` is certified
sign-constant by :func:`bernstein_sign`, so the root count can only change
through the interval endpoints; the endpoint values are certified the same
way; one :func:`sturm_count` at a single rational sample then fixes the
count for the entire parameter range.

Requires: sympy.
"""

from math import comb

import sympy as sp

__all__ = ["bernstein_sign", "sturm_count"]


def _bernstein_coeffs(p, var, lo, hi):
    """Coefficients of ``p`` in the Bernstein basis of ``[lo, hi]``."""
    t = sp.Dummy("t")
    q = sp.Poly(sp.expand(p.subs(var, lo + (hi - lo) * t)), t)
    n = q.degree()
    c = [sp.Rational(q.nth(j)) for j in range(n + 1)]
    return [
        sum(sp.Rational(comb(k, j), comb(n, j)) * c[j] for j in range(k + 1))
        for k in range(n + 1)
    ]


def bernstein_sign(p, var, lo, hi, _depth=0, max_depth=16):
    """Certify the sign of polynomial ``p`` on ``[lo, hi]`` exactly.

    ``lo`` and ``hi`` should be rational (``sp.Rational`` or ``int``).
    Returns ``+1`` if ``p > 0`` throughout, ``-1`` if ``p < 0``
    throughout, and ``None`` if no certificate is obtained.
    """
    lo, hi = sp.Rational(lo), sp.Rational(hi)
    coeffs = _bernstein_coeffs(sp.expand(p), var, lo, hi)
    if all(b > 0 for b in coeffs):
        return +1
    if all(b < 0 for b in coeffs):
        return -1
    if _depth >= max_depth:
        return None
    mid = (lo + hi) / 2
    left = bernstein_sign(p, var, lo, mid, _depth + 1, max_depth)
    if left is None:
        return None
    right = bernstein_sign(p, var, mid, hi, _depth + 1, max_depth)
    return left if left == right else None


def sturm_count(p, var, a, b):
    """Distinct real roots of ``p`` in ``(a, b]``, by Sturm's theorem."""
    return sp.count_roots(sp.Poly(p, var), sp.Rational(a), sp.Rational(b))
