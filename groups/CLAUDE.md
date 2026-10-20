# groups

Group theory learned the slow way: **everything implemented by hand** —
no GAP, no algebra libraries, no `sympy.combinatorics`. The point of
this exploration is the implementing; an optimized answer in a
microsecond is exactly what is *not* wanted. (A system like GAP may
be admitted later purely as a cross-check oracle, the way FORM /
Haskell / Python already cross-check each other in this repo — after
the hand computation, never instead of it.)

## Layout

- `../src/hs/Group.hs` — the shared library module, in the house
  style of `src/hs` (own typeclass, base-only imports, derived
  operations written out). Holds the `Group` class, permutations,
  and the explicit `FiniteGroup` record with the enumeration tools
  (closure, Cayley table, element order, center).
- `TestGroup.hs` — assert-style driver, same pattern as
  `algebraic_extensions/TestPolynomial.hs`.

## Conventions

- Multiplicative notation throughout; identity is `e`, group inverse
  is `inverse` (names chosen so `Group` and `Ring` can be imported
  unqualified side by side — `Ring` already owns `unit`, `inv`).
- **Conjugation is inverse-first**: `conj a b = a^{-1} b a`, i.e.
  `conj_a(b)` means `a^{-1} b a`. Fixed once in the library because
  it is the easiest silent error in hand computation.
- Commutator: `[a, b] = a b a^{-1} b^{-1}`.
- A permutation of `{0, ..., n-1}` is its image list `p`, with
  `p !! i` = where `i` goes; composition is function composition
  (`p` after `q` applies `q` first).

## Running

```sh
cd groups
ghc -i../src/hs TestGroup.hs -o TestGroup && ./TestGroup
# or interpreted:
runghc -i../src/hs TestGroup.hs
```

## Roadmap (in the order the concepts force)

1. ✅ Permutations, generated subgroups, Cayley tables, center.
2. Conjugacy classes; cosets; normal subgroups; quotient groups
   built explicitly as cosets with an induced table.
3. Homomorphisms: kernel, image, first isomorphism theorem on
   concrete examples.
4. Group actions: orbits, stabilizers, Burnside by hand.
5. Free groups (word reduction) and presentations; abelianization
   via Smith normal form on the relation matrix — the H_1 of the
   (p,q) presentations from the group-cohomology study.
