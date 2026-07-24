"""
algebraic_extension.py

Q(α) = Q[x]/(m(x)) as an n-dimensional vector space.

At construction the companion matrix C of m(x) is built and its powers
C^0, …, C^{n-1} are precomputed.  Multiplying a·b = M_a @ b where
M_a = Σ aᵢCⁱ.  Inverse via np.linalg.solve.

m -- coefficient list [c₀, …, c_{n-1}, 1]  (monic, low-degree first)
"""

import numpy as np


class Extension:

    def __init__(self, m):
        m = np.array(m, dtype=float)
        assert m[-1] == 1, "m must be monic"
        self.n = len(m) - 1
        self.m = m
        C = self._companion()
        self._B = [np.linalg.matrix_power(C, k) for k in range(self.n)]

    def _companion(self):
        n, m = self.n, self.m
        C = np.zeros((n, n))
        C[1:, :-1] = np.eye(n - 1)   # sub-diagonal
        C[:, -1]   = -m[:-1]          # last column
        return C

    def _mul_mat(self, a):
        return sum(a[k] * self._B[k] for k in range(self.n))

    # element constructors

    def zero(self):    return np.zeros(self.n)
    def one(self):     v = self.zero(); v[0] = 1.0;  return v
    def alpha(self):   v = self.zero(); v[1] = 1.0;  return v
    def scalar(self, q): v = self.zero(); v[0] = q;  return v

    def from_poly(self, poly):
        """Reduce poly (low-degree-first) mod m(x)."""
        p = np.array(poly, dtype=float)
        while len(p) > self.n:
            if p[-1] == 0:
                p = p[:-1]; continue
            lead = p[-1]
            p = p[:-1]
            shift = len(p) - self.n
            if shift >= 0:
                p[shift:shift + self.n] -= lead * self.m[:-1]
        p = np.pad(p, (0, self.n - len(p)))
        return p

    # arithmetic

    def add(self, a, b): return a + b
    def sub(self, a, b): return a - b
    def neg(self, a):    return -a
    def scale(self, q, a): return q * a
    def mul(self, a, b): return self._mul_mat(a) @ b
    def inv(self, a):    return np.linalg.solve(self._mul_mat(a), self.one())
    def div(self, a, b): return self.mul(a, self.inv(b))

    def pow(self, a, k):
        r, b = self.one(), a.copy()
        while k:
            if k & 1: r = self.mul(r, b)
            b = self.mul(b, b); k >>= 1
        return r

    # invariants

    def norm(self, a):  return np.linalg.det(self._mul_mat(a))
    def trace(self, a): return np.trace(self._mul_mat(a))


if __name__ == '__main__':
    K = Extension([-6, 0, 1])      # Q(√6): α² = 6
    a = K.alpha()
    b = K.from_poly([1, 1])        # 1 + α

    print(f"α²         = {K.pow(a, 2)}")   # [6, 0]
    print(f"(1+α)²     = {K.mul(b, b)}")   # [7, 2]
    print(f"(1+α)⁻¹    = {K.inv(b)}")      # [-1/5, 1/5]
    print(f"norm(1+α)  = {K.norm(b):.4f}") # -5
    print(f"trace(1+α) = {K.trace(b):.4f}")# 2
