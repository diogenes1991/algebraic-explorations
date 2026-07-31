# euler_products

Exploration: turning an Euler product into a ratio of Riemann ζ values. Start from a
multiplicative arithmetic function `a(n)`, factor `Σ a(n)/n^s = ∏_p B_p` over primes,
and greedily peel the local (Bell) factor `B_p` order by order into admissible
binomials `(1 ∓ q^{us-l})^γ`, each of which becomes a `ζ` via Euler's product. The
authoritative writeup is `tex/main.tex` (identity, greedy algorithm, termination
criterion, log-stream computation, targets); it is not auto-loaded, so read it when
working here.

## Notation conventions (for `tex/` and any math prose)

- Use `q = p^{-1}` everywhere (never `x = p^{-s}`), so `s` stays explicit in the
  exponents (`q^s`, `q^{s-1}`, `q^{us-l}`) — the exponent on `q` is the ζ-argument.
- Show the input as the full summand with `s` visible (`φ(n)/n^s ↦ ζ(s-1)/ζ(s)`),
  never hiding `s` (not `φ(n) ↦ …`).

## The two moves

Every factor introduced is read off through Euler's product (with `q^s = p^{-s}`):
`∏_p (1 - q^a)^γ = ζ(a)^{-γ}` and `∏_p (1 + q^a)^γ = (ζ(a)/ζ(2a))^γ`. So `1-` peels a
`ζ(a)`, and the `1+` branch doubles the argument. Numerator shift → upper bound of the
sum, denominator shift → lower bound (the two "bands").

## Layout

```
tex/main.tex              authoritative writeup (build: pdflatex, twice for TOC/refs)
euler_product_extractor.frm   FORM driver (naive dense; hangs ~order 50)
pointwise_bell.hrm            T[f](1) Bell-factor lookup/combinator table (id-rules)
pointwise_transformer.frm     FORM driver: dispatch a multiplicative f -> T[f](1) -> extract
pointwise_test.py             e2e tests for pointwise_transformer.frm (drives real FORM)
greedy_extract.hrm            shared zeta-peeling extraction loop (both FORM drivers above)
log_expand.frm                FORM demo of the log-stream integrality
extractor_logstream.hs        lazy log-stream extractor (Ring/PowerSeries from ../src/hs)
extractor_fast.hs             efficient truncated-stream extractor
extractor_monkey.hs           naive reference extractor
extractor_backend.hs          stdin backend for the TeX generator
extract_validate.py           Python reference / cross-validator
tex_reduction.py              LaTeX-reduction generator (python|haskell backends)
Euler_Phi_Product_Extractor.nb   Mathematica extractor
HANDOFF.md                    running narrative / prior context
quora_post.md                 blog draft (gitignored: quora_*.md)
```

FORM helpers used by the drivers (`LowestPower`, `HighestPower`, `CoeffAt`,
`LogExpand`) live in the shared library `../src/frm/algexp.hrm` (see the repo root
`CLAUDE.md` for the FORM include convention). `greedy_extract.hrm` is a second,
euler_products-local helper file (same include-guard pattern) — it isn't in the
repo-wide library because it hardcodes the `Zeta` CFunction and the ζ-peeling rule,
unlike the domain-agnostic algebra helpers in `algexp.hrm`.

Python test harnesses use `../src/py/form_io.py` (`run_form`, `parse_messages`,
`parse_form_poly`) for the generic run-FORM-and-scrape-`#message`-output plumbing;
parsing a specific driver's `#message` vocabulary (e.g. `pointwise_test.py`'s
`run_pointwise`) is local to that driver's test file, not the shared library.

`extractor_logstream.hs` uses the shared `../src/hs/Ring.hs` (`Ring`/`Field`
classes, plus the `Rational` instances and `embedNat`) and `../src/hs/PowerSeries.hs`
(`FormalPowerSeries` — a `Ring` instance in its own right, generic over any
coefficient ring: the type, its `Ring` instance, `derivative`, `integrate`,
`reciprocal`, `scale`, and the constructors — deliberately nothing log-specific).
Both the Mercator-series peeling formulas (`mercatorLogMinus`/`mercatorLogPlus`)
and the "log of a polynomial" functions (`logSeries`, and the O(d) closed form
`polyLog`, built on the library's generic pieces) stay local to the driver, same
reasoning as `greedy_extract.hrm`: they're specific techniques for this
exploration's Bell factors, not generic algebraic structure the way the library's
Ring instance is. Run from the **repo root** (not from `euler_products/`, unlike
the FORM drivers), so the shared library is on the search path:
`ghci -v0 -isrc/hs euler_products/extractor_logstream.hs -e main` (same
`-isrc/hs` convention `feigenbaum/PolynomialLadder.hs` uses).

## Non-obvious facts

- The extractor is cross-validated three ways (FORM / Haskell / Python) and they
  agree. An early FORM/Haskell "discrepancy" was a red herring: `Zeta` had been
  declared a non-commuting `Function` — use `CFunction`.
- Termination is a numerator property: it halts iff both `NUM_p` and `DEN_p` factor
  into admissible binomials (cyclotomics, in the `p`-free case). Denominators come
  from geometric sums and are automatically admissible; the numerator is where it
  breaks.
- The naive dense FORM driver balloons in degree and chokes around order 50; the
  log-stream method (multiply → add sparse logs) produces ~50 factors in a blink.
  `extractor_logstream.hs` is the real implementation of this: a genuinely lazy,
  unbounded Haskell spigot (no fixed truncation order), with the seed `log(NUM)`/
  `log(DEN)` computed in closed form via Newton's identities (`polyLog`,
  O(d) per coefficient, `d` = the polynomial's own degree) rather than a generic
  power-series division. It reached order 42 of the `1/φ(n)²` target in well under a
  second, where the dense FORM driver hadn't finished order 25 after two minutes.

## Targets

- Running example: `Σ 1/(nφ(n))` — non-terminating (numerator `1-q+q^3` has a zero
  off the unit circle), used only for the truncated approximation `≈ 2.2039`.
- Calibration: Mathar's `φ²(n)` (arXiv:1106.4038, §3.13.1), 16 published exponents —
  an independent check before trusting the code on anything new.
- Actual target: `1/φ(n)²/n^s` — the normalized numerator coefficient
  `(2p-1)/((p-1)²p²)` lives in `Q(p)`, so the direct `Z[p]` extraction cannot handle it
  as-is. Plan: run a rational-function version to enough orders, conjecture the exponent
  sequence if one stabilizes, cross-check against OEIS, then commit to a statement.

## Running (this exploration)

- FORM: `cd euler_products && form euler_product_extractor.frm`.
- Log-stream Haskell extractor (from the **repo root**):
  `ghci -v0 -isrc/hs euler_products/extractor_logstream.hs -e main`.
- Python validator: `python3 extract_validate.py`. TeX generator:
  `python3 tex_reduction.py --shifts 9 --backend python|haskell --compile`.
- Notes: `tex/main.tex` cites Mathar as prior art (same identity, same ordering
  convention); §"Mathar got here first" and the worked `φ²` check calibrate the code.
