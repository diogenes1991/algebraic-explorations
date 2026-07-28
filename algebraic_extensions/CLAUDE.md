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
  Polynomial.hs    Sparse multivariate polynomials with explicit variable names
  Quotient.hs      Euclidean + Mod class sketches
(repo root)/src/py/
  algebraic_extension.py   Companion-matrix Q(α) = Q[x]/(m(x)) via numpy
Main.hs            Smoke-test and worked examples
TestPolynomial.hs  Polynomial regression tests
```

Library code lives in the repo-wide `src/` so that other explorations
(e.g. `feigenbaum/`) can share it.  Run everything from the repo root.

## Running

```
# type-check all modules (from repo root)
ghc -fno-code -Wall -isrc/hs algebraic_extensions/Main.hs

# run driver
ghci -v0 -isrc/hs algebraic_extensions/Main.hs -e main

# polynomial regression tests
ghc -fno-code -Wall -isrc/hs algebraic_extensions/TestPolynomial.hs
ghci -v0 -isrc/hs algebraic_extensions/TestPolynomial.hs -e main

# python
python3 src/py/algebraic_extension.py
```

## Current polynomial model

`Polynomial a` is now a sparse multivariate polynomial: each term carries a monomial
map `variable -> exponent`.  This makes the mathematical variable visible in `Show`
and in arithmetic.  For example, `(x^2+22)(y^4-3)` is represented with mixed
monomials `x^2 y^4`, `x^2`, `y^4`, and `1`; it is not conflated with a univariate
list offset.

Division is intentionally explicit about the reduction variable.
`divideByVariableMonic "z" dividend divisor` performs polynomial long division in
`z`, treating all other variables as coefficient data, and currently requires the
divisor to be monic in the chosen variable.  This is the restricted operation needed
for the first Feigenbaum proof-of-concept.

## What's next

1. Decide how far to push non-monic division: either introduce rational-function
   coefficients such as `Q(r)`, or keep using primitive-part/content strategies to
   avoid coefficient-field blowup.
2. Add a proper quotient/reduction API around `divideByVariableMonic`, making the
   reduction variable explicit.
3. For genuinely multivariate ideals, add a separate Gröbner-basis layer with an
   explicit monomial order rather than pretending `Euclidean (Polynomial a)` exists
   in full generality.
