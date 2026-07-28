# Handoff: Euler-Product → Zeta-Value Extraction Project

Status as of this session. Written for a fresh agent (or future me) to pick up
without re-deriving anything below from scratch.

## 1. What this project is

Diógenes is formalizing and implementing an algorithm that takes a
multiplicative arithmetic function $a(n)$, writes its Dirichlet series as an
Euler product $\zD(s) = \prod_p B_p(p^{-s})$, and tries to factor each local
Bell series $B_p(x)$ (a rational function of $x=p^{-s}$) into a product/ratio
of Riemann zeta values, order by order in $x$. Originally prototyped in
Mathematica (`Extractor`/`GetCharsTerm2`/`Handler`). Framed as a discretized
relative of Selberg–Delange (goes further: tries to represent $G(s)$ itself as
a product, not just its value/derivatives at $s=1$) and structurally similar
to the plethystic exponential/logarithm technique from physics.

Working style: graduate-level peer register, exact rational/integer
arithmetic throughout, Haskell preferred for real implementation, LaTeX for
writeup, push back on unverified claims rather than smoothing over them.

## 2. Prior art: Mathar, arXiv:1106.4038v2

Uploaded as a project file (`/mnt/project/1106_4038v2.pdf` — note: this file
is actually a zip archive of per-page `.jpeg`/`.txt` pairs, not a real PDF;
unzip it and concatenate the `.txt` files in numeric order to read it, `view`
chokes on it directly).

**Confirmed finding: Mathar's framework is the same construction as ours.**
His eqs. (1.5)–(1.7) are exactly our master factorization identity
$$B_p(x) = \prod_i (1-S_i p^{l_i-u_is})^{\gamma_i}, \quad S_i=\pm1,$$
ordered by increasing $u_i$ then decreasing $l_i$ — same ordering convention
we'd independently arrived at. His eq. (1.7) is our Euler identity mapping
each factor to a $\zeta$-ratio. He doesn't frame it via Selberg–Delange or
plethystics, and it's a table-of-results survey, not a reusable algorithm —
so citing as prior art, not treating as redundant.

**Key validation benchmark: §3.13.1, $\varphi^2(n)$ (Hadamard square of
Euler's totient).** Master eq. $a(p^e)=(p-1)^2p^{2e-2}$; Bell series
(his eq. 3.78) $B_p(x) = \dfrac{1-(2p-1)x}{1-p^2x}$. This does **not**
terminate in finitely many factors; his eq. (3.79) gives an explicit 16-term
infinite product with exponent sequence
$2,1,1,2,2,4,2,3,8,5,2,6,16,16,8,2,\dots$ using a mixed $S=\pm1$ sign
convention (both $(1-p^{l-us})$ and $(1+p^{l-us})$ type factors) to keep
exponents small. This is the reference case used to validate the PoC
extractors (see §4).

Full extracted text of the paper is not saved anywhere persistent — if needed
again, re-run: unzip `1106_4038v2.pdf`, `cat` the numbered `.txt` files in
order.

## 3. LaTeX writeup (current checked-in state)

**File: `tex/main.tex`** is now the authoritative writeup in this repo.
It contains:

- the master Euler-product identity and the two Euler moves
  $(1-q^a)$ / $(1+q^a)$;
- the greedy extraction algorithm and its termination criterion;
- the comparison with Selberg--Delange and plethystic/log-stream language;
- Mathar's framework as prior art, including the $\varphi^2(n)$ calibration
  example;
- the efficient log-stream variant and the integrality lemma explaining why
  the coefficient read at each step is integral even when the raw logarithm has
  rational coefficients;
- the current formulation of the target $1/\varphi(n)^2/n^s$.

Use the notation conventions from `CLAUDE.md`: write `q=p^{-1}`, keep `s`
visible in exponents, and present inputs as full Dirichlet summands such as
`1/\varphi(n)^2/n^s`.

## 4. Implementations in the repo

The proof-of-concept work has been folded into checked-in files under
`euler_products/`; do not rely on old sandbox paths from previous sessions.

### Algorithm implemented (identical in both languages)

Given $\mathrm{NUM}_p(x), \mathrm{DEN}_p(x) \in \mathbb{Z}[p][x]$:
1. Represent a "p-polynomial" as a sparse map `power-of-p -> integer`
   (exact, arbitrary precision: Haskell native `Integer`, C++ `mpz_class`
   via GMP).
2. Represent a series in $x$ as a list/vector of p-polynomials, one per
   order, truncated at working order $N$.
3. **Invert $\mathrm{DEN}$** via the standard recurrence assuming constant
   term is exactly the polynomial $1$: $\mathrm{Inv}_0=1$,
   $\mathrm{Inv}_n = -\sum_{i=1}^n \mathrm{DEN}_i \cdot \mathrm{Inv}_{n-i}$.
   **If $\mathrm{DEN}_0 \neq 1$ exactly (as a polynomial in $\mathbb{Z}[p]$),
   this step fails and the program reports it explicitly** — this is the
   real, sharp obstruction criterion (see §5).
4. $R = \mathrm{NUM}\cdot\mathrm{DEN}^{-1}$ (series multiplication).
5. **Extraction loop:** at each order $u=1,2,\dots$, the residual's
   coefficient (an integer polynomial in $p$) is decomposed into its
   monomials $c(p) = \sum_l c_l p^l$ — **importantly, this is always
   possible** (any integer polynomial trivially decomposes into monomials);
   an earlier version of the code wrongly required a *single* monomial and
   flagged "non-monomial" as a stop condition — that was a bug, fixed. For
   each nonzero $(l,c_l)$: extract factor $(1-p^lx^u)^{\gamma}$ with
   $\gamma=-c_l$ (fixed sign convention $S=+1$ throughout — see caveat
   below), divide it out via multiplying by
   $(1-p^lx^u)^{c_l}$ (computed via the exact integer generalized binomial
   series, no rationals needed since $\binom{\gamma}{k}\in\mathbb{Z}$ for
   integer $\gamma$), continue to next order.
6. Report the extracted $(u,l,\gamma)$ list.

**Sign-convention caveat (important, unresolved elegance issue, not a
correctness issue):** the PoC only ever extracts $S=+1$ ("$-$"-type) factors.
Mathar's published $\varphi^2(n)$ product mixes $S=+1$ and $S=-1$ factors to
keep exponents small (his max exponent is 32). Our $S=+1$-only convention is
**mathematically valid but combinatorially much worse** — see benchmark
numbers below. This is expected: the infinite-product representation is
non-uniform/non-unique, confirmed empirically. Getting the compact
alternating-sign version would need a lookahead/greedy sign-disambiguation
step, not yet implemented.

### Validated results

Both languages produce **identical output** (cross-check passed):

- **$\varphi^2(n)$ test case, order $N=60$:** 1833 factors extracted, largest
  $|\gamma|$ has 26 decimal digits, terminates cleanly (as expected — Mathar's
  case is the "infinite but always-monomial-decomposable" Mode 1, see §5).
  At $N=24$ the first several extracted exponents were spot-checked by hand
  against the Bell-series algebra and are self-consistent.
- **$1/\varphi(n)^2$ (our actual target), order $N=60$:** **fails immediately**
  at the DEN-inversion step: `DEN(0) != 1 in Z[p]: cannot invert termwise in
  the polynomial ring.` This is because
  $\mathrm{DEN}_0 = (p-1)^2p^2 = p^4-2p^3+p^2 \neq 1$. Confirms empirically
  (not just by hand-argument) that this function sits outside what the
  $\mathbb{Z}[p]$-based extraction algorithm can even start on — see §5 for
  what this does and doesn't mean.

### Timing/size benchmark ($N=60$, both cases run, wall clock via `bash -c "time ..."`)

| | Haskell | C++ (GMP) |
|---|---|---|
| Source lines | 124 | 168 |
| Wall time | ~1.57s | ~1.09s |
| CPU time (self-reported) | 1.49s | included above |
| Binary size | 14 MB (static GHC RTS) | 50 KB |
| Bignum | native `Integer` | explicit GMP `mpz_class` |

C++ modestly faster, Haskell modestly shorter/simpler to write (no manual
memory/type ceremony for the bignum polynomial maps); both "nothing crazily
optimized" — dense-ish `std::map`/`Data.Map.Strict` sparse polynomials,
no memoization, no parallelism.

## 5. Key conceptual finding this session (resolves/refines earlier over-claim)

Diógenes correctly pushed back on an earlier claim that isolated $(p-1)$-type
prefactors (e.g. in $1/\varphi(n)$, $1/\varphi(n)^2$) represent a hard
analytic obstruction. Corrected understanding, now confirmed both
analytically and empirically:

- **Not an obstruction:** a residual coefficient polynomial in $p$ having
  *multiple* monomial terms (e.g. $(p-1)^2 = p^2-2p+1$) is totally fine —
  each term just yields its own factor at that order. This is exactly
  Mathar's Mode 1 ($\varphi^2(n)$): infinite product, well-posed, just
  doesn't terminate. The PoC bug (§4) had this backwards initially.
- **The real, sharp obstruction:** when $\mathrm{DEN}_p(0) \neq 1$ as an
  element of $\mathbb{Z}[p]$ — i.e. the constant term of the denominator
  isn't the multiplicative identity — the series-inversion recurrence simply
  cannot run in the polynomial ring $\mathbb{Z}[p][[x]]$; you'd need to work
  in the field of fractions $\mathbb{Q}(p)[[x]]$ instead. This is exactly
  what happens for $1/\varphi(n)^2$ (and $1/\varphi(n)$, checked by hand,
  not yet in the PoC): $\mathrm{DEN}_0=(p-1)^2p^2$.
- **Connection to divergence (Diógenes's observation, correct):** the
  isolated $(p-1)^{-1}$ piece is literally $(1-p^{-1})^{-1}$ evaluated at the
  single frozen point "$s=1$" rather than as a function of $s$ — i.e. it's
  $\zeta(1)$ (divergent) trying to masquerade as a per-prime constant. This
  is *why* $u=0$ is structurally excluded from the building-block set, not
  an arbitrary restriction.
- **What "factoring it out" actually buys you:** the full $B_p(x)$ and
  $\zD(s)$ are perfectly convergent/well-defined for $\Re(s)$ large enough —
  nothing is analytically broken. What's genuinely open is *representability*:
  whether the residual, non-$(p-1)$ piece can be written as a zeta-ratio
  product. Classical results (e.g. Landau: $\sum_{n\le x} n/\varphi(n)\sim Ax$,
  $A=\zeta(2)\zeta(3)/\zeta(6)$) only pin down the Selberg–Delange constant
  $G(1)$, a *number* — not $G(s)$ as a function, which is what this project
  actually wants. So the open question stands, just correctly scoped now:
  not "does it diverge" but "is $G(s)$ representable in zeta-ratio vocabulary
  at all, given $\mathrm{DEN}_0 \neq 1$ blocks the direct algorithm."
- **Not yet done:** actually working the $1/\varphi(n)^2$ extraction over
  $\mathbb{Q}(p)$ (rational functions in $p$, not just polynomials) to see
  whether *that* version terminates/behaves well. This is the natural next
  computational step and would settle the representability question
  empirically rather than by further hand-argument.

## 6. FORM / Haskell / Python implementation status

The current implementation set is:

- `euler_product_extractor.frm` — FORM driver using the direct/dense
  extraction path. It is useful for validation and demonstrations, but it
  balloons in degree and hangs around order 50.
- `log_expand.frm` — FORM demonstration of the log-stream integrality
  mechanism.
- `extractor_fast.hs` — efficient truncated-stream extractor for the
  one-variable/log-stream version; this is the fast path for larger
  truncation orders.
- `extractor_monkey.hs` — deliberately naive Haskell reference.
- `extractor_backend.hs` — stdin backend used by the TeX reduction generator.
- `extract_validate.py` — Python reference/cross-validator.
- `tex_reduction.py` — generates the LaTeX reduction, with Python or Haskell
  backend selection.
- `extractor.hs` and `extractor.cpp` — earlier exact sparse
  $\mathbb{Z}[p][[x]]$ prototypes for the Mathar-style two-parameter
  extraction benchmark.
- `Euler_Phi_Product_Extractor.nb` — Mathematica prototype.

The important implementation lesson is now stable: the direct dense FORM path
is not the scaling path; the log-stream/truncated-stream implementation is.
An earlier FORM/Haskell discrepancy was caused by declaring `Zeta` as a
non-commuting `Function` instead of a `CFunction`.

## 7. Immediate next actions (in priority order)

1. For the actual target `1/\varphi(n)^2/n^s`, run the rational-function
   version far enough to get a credible exponent sequence. The obstruction is
   not "non-monomial coefficient" by itself; the real issue is that the
   normalized numerator coefficient
   $(2p-1)/((p-1)^2p^2)$ lives in $\mathbb{Q}(p)$ rather than
   $\mathbb{Z}[p]$.
2. If the resulting sequence looks structured, search OEIS and compare with
   Mathar-style tables before stating a theorem.
3. Update `tex/main.tex` only after the computation decides whether the target
   has a clean finite expression, a recognizable infinite expression, or just
   a computed truncated product.
4. Keep FORM as a validation/demonstration backend unless a specific FORM
   optimization is the point of the experiment; use the Haskell/Python stream
   tooling for productive exploration.

## 8. File index

| File | Status |
|---|---|
| `tex/main.tex` | Authoritative writeup; current notation and target statement |
| `euler_product_extractor.frm` | Direct FORM extractor; correct validation path, poor scaling |
| `log_expand.frm` | FORM demo for log-stream integrality |
| `extractor_fast.hs` | Fast truncated-stream Haskell extractor |
| `extractor_monkey.hs` | Naive Haskell reference |
| `extractor_backend.hs` | Haskell backend for generated TeX reductions |
| `extract_validate.py` | Python validator/cross-checker |
| `tex_reduction.py` | LaTeX reduction generator |
| `extractor.hs` / `extractor.cpp` | Earlier exact sparse $\mathbb{Z}[p]$ prototypes |
| `Euler_Phi_Product_Extractor.nb` | Mathematica prototype |
| `CLAUDE.md` | Current working conventions for this exploration |
