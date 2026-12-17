"""Exact weighted Collatz spectrum. Positive representatives 1..p, including p for zero."""
from collections import Counter


def cycles(p):
    """Yield (vertices, total quotient) for each cycle in O(p) total time."""
    if p < 1:
        raise ValueError("expected a positive modulus")
    seen = bytearray(p + 1)
    for i in range(1, p + 1):
        if seen[i]:
            continue
        path, weights = [], []
        while not seen[i]:
            seen[i] = 1
            path.append(i)
            n = 3*i + 1 if i % 2 else i//2
            q, r = divmod(n - 1, p)
            weights.append(q)
            i = r + 1
        if seen[i] == 1:
            k = path.index(i)
            yield tuple(path[k:]), sum(weights[k:])
        for v in path:
            seen[v] = 2


def factors(p):
    """Return multiplicities of (length, weight). Transient count = p - sum of lengths."""
    return Counter((len(c), w) for c, w in cycles(p))


def det(p):
    """det(I-tA(z)) as {(t exponent, z exponent): integer coefficient}."""
    terms = {(0, 0): 1}
    for c, w in cycles(p):
        old = terms.copy()
        for (a, b), coeff in old.items():
            key = a + len(c), b + w
            terms[key] = terms.get(key, 0) - coeff
            if not terms[key]:
                del terms[key]
    return terms


def charpoly(p):
    """det(LI-A(z)) as {(L exponent, z exponent): integer coefficient}."""
    return {(p-a, b): v for (a, b), v in det(p).items()}


def evaluate(p, L, z):
    """Factored characteristic polynomial with caller-provided symbols or numbers."""
    result, m = 1, p
    for c, w in cycles(p):
        result *= L**len(c) - z**w
        m -= len(c)
    return result * L**m
