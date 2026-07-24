# algebraic_extensions

Algebraic extensions and quotient rings, approached from two directions:

- **Haskell** (`src/hs/`) — abstract Ring hierarchy; multivariate polynomials
  fall out for free via the iterated construction
  `Polynomial (Polynomial (Localization Integer))` = Q[x][y].
- **Python** (`src/py/`) — concrete companion-matrix representation of
  Q[x]/(m(x)); fast for univariate exploration, breaks for multivariate.

The Feigenbaum bifurcation computation (see `../feigenbaum/`) is the motivating
application: its "ladder" reduction is iterated `inject` in Q[x,r]/(C(x,r)).

## Layout

```
(repo root)/src/hs/
  Ring.hs          Ring + Field typeclasses; Ring Integer
  Localization.hs  Formal fractions; Field (Localization a)
  Polynomial.hs    Univariate polys over any Ring; iterated → multivariate
  Quotient.hs      Euclidean + Mod stubs (next to implement)
(repo root)/src/py/
  algebraic_extension.py   Companion-matrix Q(α) = Q[x]/(m(x)) via numpy
drivers/
  Main.hs          Smoke-test and worked examples
```

Library code lives in the repo-wide `src/` so that other explorations
(e.g. `feigenbaum/`) can share it.  Run everything from the repo root.

## Running

```
# type-check all modules (from repo root)
ghc -fno-code -Wall -isrc/hs algebraic_extensions/drivers/Main.hs

# run driver
ghci -v0 -isrc/hs algebraic_extensions/drivers/Main.hs -e main

# python
python3 src/py/algebraic_extension.py
```

## What's next

1. **Negation** — add `neg :: a -> a` to `Ring` (needed for subtraction and
   hence for polynomial long division).
2. **`Euclidean (Polynomial a)` with `Field a`** — polynomial long division;
   leading coefficient inversion requires `a` to be a `Field`.
3. **`Mod (Polynomial a)`** — `inject p m = remainder of p ÷ m`; for the
   multivariate case `generator` becomes a list and `inject` is Gröbner
   basis reduction.

## Known warnings (pre-existing, from original Ring.hs)

- `Wtype-defaults`: the `off` counter in `Polynomial.show` needs `:: Int`.
- `Wname-shadowing`: `addRec` pattern vars `p`, `q` shadow outer bindings.
- `Wincomplete-patterns`: `mulRec` has no case for `Coefficients []`.
