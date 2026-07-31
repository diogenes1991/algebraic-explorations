{-# LANGUAGE ScopedTypeVariables #-}
-- extractor_logstream.hs
--
-- The "log-stream" extractor: peels the greedy zeta factorization of
-- NUM(q)/DEN(q) by working entirely in LOG SPACE, as an honestly lazy,
-- unbounded Haskell power series -- no fixed truncation order anywhere.
--
-- Run (from the REPO ROOT, so the shared src/hs libraries are on the
-- search path -- same convention feigenbaum/PolynomialLadder.hs uses):
--   ghci -v0 -isrc/hs euler_products/extractor_logstream.hs -e main
--
-- Written heavy-on-comments on purpose: this is meant to be readable coming
-- back to Haskell after a while, not a golfed one-liner.
--
-- ============================================================================
-- THE BIG IDEA, before any code
-- ============================================================================
--
-- Every other extractor in this directory (euler_product_extractor.frm,
-- extractor_monkey.hs, extractor_fast.hs) works in the ORIGINAL domain: they
-- keep NUM and DEN as literal polynomials in q, and at each step either
--   (a) multiply NUM by a whole new factor and re-expand it (dense/"monkey"
--       style -- correct, but the polynomial's degree balloons every step), or
--   (b) keep a coefficient ARRAY truncated at a fixed order N and patch it in
--       place with an O(N) shift-and-add ("fast" style -- much better, but
--       you must pick N up front, and every single patch costs O(N) work
--       even when the factor you're peeling only touches every k-th slot).
--
-- This file uses a THIRD idea, formalized in tex/main.tex's
-- "Computing it without blowing up: the logarithmic stream" section:
--
--   Work with  L = log(NUM) - log(DEN)  instead of NUM/DEN itself.
--
-- Why that helps: peeling the factor (1 - q^k)^c (that's what "shift c at
-- order k" means throughout this codebase) multiplies NUM by (1-q^k)^c,
-- which means it ADDS c * log(1 - q^k) to L. Logarithms turn "multiply a
-- factor in" into "add a sparse correction" -- and log(1 - q^k) is the
-- classic Mercator series, which is zero everywhere except at multiples of
-- k. So instead of touching every coefficient up to N (like extractor_fast's
-- array patch), we only ever add a handful of sparse corrections.
--
-- The other half of the trick (tex/main.tex's Lemma "Integrality at the
-- reading order") is that L's coefficient AT THE LOWEST ORDER NOT YET
-- CANCELLED is always exactly the integer c you need to peel -- you never
-- have to convert back out of log space to find it. So the whole "greedy
-- extraction" loop becomes: look at L's next coefficient, read off an
-- integer, add a sparse correction, repeat. No polynomial multiplication or
-- division ever happens inside that loop.
--
-- What used to be the remaining weak link -- computing the SEED log(NUM),
-- log(DEN) in the first place -- is also closed-form now: NUM and DEN are
-- always genuine finite polynomials (never arbitrary power series), and
-- tex/main.tex's Proposition "Seed logarithm via Newton's identities" gives
-- their logs via a linear recursion of order d = deg(NUM or DEN) -- a small
-- fixed constant, not growing with the order you ask for. That's `polyLog`
-- below, built on top of the shared src/hs/PowerSeries.hs library's generic
-- `derivative`/`integrate`/`reciprocal` (it stays local to this driver,
-- not in the library itself, because "log of a polynomial" is a technique
-- specific to this exploration's Bell factors, not a generic algebraic
-- structure the way the library's Ring instance is). The generic route
-- (`logSeries`, also below) is still there too, for comparison -- correct,
-- just O(k) per coefficient instead of O(d).
--
-- And because Haskell lists are lazy, we represent L as a genuinely
-- INFINITE stream and never commit to "how far to go" until the very end,
-- when we simply ask for as many terms as we want with `take`. That's the
-- "spigot" property: the code doesn't know or care whether the product
-- terminates after 2 factors or keeps going forever -- it produces the next
-- order the moment you ask for it, for as long as you keep asking.
--
-- ============================================================================
-- HASKELL REFRESHER, for the specific idioms used below
-- ============================================================================
--
--   * An infinite list like  ones = 1 : ones  is perfectly good Haskell: it's
--     never built all at once, only as far as something else demands.
--
--   * "Corecursion": PowerSeries.reciprocal (from the shared library; used
--     by the general fallback `logSeries` below, not by the `polyLog` fast
--     path this file actually uses) defines a lazy list IN TERMS OF ITSELF.
--     See src/hs/PowerSeries.hs for the full derivation of why that's safe
--     (each new element only ever needs strictly earlier elements, already
--     known).
--
--   * zipWith f a b -- combine two lists elementwise with f; stops at the
--     shorter list (irrelevant here, our lists are always infinite).
--
--   * (!!) -- list indexing, 0-based. `xs !! k` is O(k); fine at the orders
--     we care about here. `polyLog` below deliberately avoids this for its
--     own internal state, threading a small fixed-size window instead, so
--     its promised O(d)-per-coefficient cost is real (see its comments).
--
-- ============================================================================

module Main where

import Prelude hiding ((<*>))
import Data.Ratio (numerator, denominator)
import qualified Data.Map.Strict as Map
import Data.List (foldl', intercalate)

import Ring
import PowerSeries

------------------------------------------------------------------------------
-- Computing log(NUM) and log(DEN): the "seed" of the whole method.
--
-- These stay local to this driver rather than living in
-- src/hs/PowerSeries.hs: they're specifically about the log of a
-- polynomial's power series (with the Bell-factor convention that its
-- constant term is 1), not a generic algebraic structure the way the
-- library's Ring instance / derivative / integrate / reciprocal are.
-- PowerSeries.hs stays a minimal, general-purpose Ring instance; techniques
-- built on top of it for this exploration's specific need live here,
-- next to the code that actually uses them.
------------------------------------------------------------------------------

-- | log of a series with constant term `unit`, via the calculus identity
--   d/dq [log f] = f'/f, integrated from log(f(0)) = log(unit) = 0.
--   General-purpose (works for any series, not just a polynomial), but O(n)
--   work for the n-th coefficient, since it goes through the shared
--   library's corecursive `reciprocal`. `main` below doesn't call this --
--   it's kept as the general-purpose route `polyLog` was checked against
--   (both give identical answers; `polyLog` is just O(d) instead of O(k)
--   whenever the input is a genuine finite polynomial, which NUM/DEN always
--   are here).
logSeries :: Field a => FormalPowerSeries a -> Maybe (FormalPowerSeries a)
logSeries f
    | coefficient 0 f /= unit = Nothing
    | otherwise = do
        r <- reciprocal f
        pure (integrate (derivative f <*> r))

-- | log of a genuine polynomial P = 1 + a_1 q + ... + a_d q^d, in closed
--   form via Newton's identities (derived from L'*P = P' -- see
--   tex/main.tex, Proposition "Seed logarithm via Newton's identities" in
--   the log-stream section): O(d) work per coefficient instead of O(k),
--   because only the last d already-computed coefficients of the result
--   are ever needed.
--
--     b_k = k*a_k                       - sum_{j=1}^{k-1} a_(k-j) b_j   (1<=k<=d)
--     b_k =                             - sum_{i=1}^{d}   a_i  b_(k-i)  (k>d)
--     c_k = b_k / k         (c_k = [q^k] log P)
--
--   `coeffs` is [a_0, a_1, ..., a_d] and a_0 MUST be `unit` (P(0) = 1).
--
--   Implementation note: the sliding window `prevRev` below carries only
--   the most recent (at most d) b-values, most recent first, and is
--   threaded through the recursion explicitly rather than indexed out of a
--   growing list with (!!) -- indexing a list at position k costs O(k)
--   even when the *value* there is already memoized, which would silently
--   defeat the O(d) promise above.
polyLog :: forall a. Field a => [a] -> FormalPowerSeries a
polyLog coeffs
    | null coeffs || head coeffs /= unit =
        error "polyLog: coefficient list must start with the constant term `unit`"
    | otherwise = fromInfiniteList (zero : cs)
  where
    as = tail coeffs             -- [a_1, .., a_d]
    d  = length as

    aAt :: Int -> a
    aAt k
        | k >= 1 && k <= d = as !! (k - 1)
        | otherwise        = zero

    -- bs !! (k-1) = b_k
    bs :: [a]
    bs = go 1 []
      where
        go k prevRev =
            let corr = foldr (<+>) zero (zipWith (<*>) as prevRev)
                bk   = (embedNat k <*> aAt k) <+> neg corr
            in  bk : go (k + 1) (take d (bk : prevRev))

    cs = zipWith (</>) bs (map embedNat [1 ..])

------------------------------------------------------------------------------
-- The two "primitive" logs we peel factors with: log(1 - q^k) and
-- log(1 + q^k). These are the classic Mercator series:
--
--   log(1 - x) = -( x + x^2/2 + x^3/3 + ... )
--   log(1 + x) =  ( x - x^2/2 + x^3/3 - ... )
--
-- Substituting x = q^k, both are zero except at multiples of k -- the
-- "sparse correction" the big comment at the top promised.
--
-- Note these are NOT built with `PowerSeries.polyLog`, even though
-- (1 - q^k) is technically a polynomial: polyLog's cost is O(d) where d is
-- the polynomial's OWN degree, and here that degree is k itself (the
-- exponent grows every step) -- polyLog would cost O(k) per coefficient for
-- these, no better than the generic route. The direct Mercator formula
-- below is O(1) per coefficient regardless of k, because there's no
-- cross-term recursion needed for a two-term binomial's log -- so it stays
-- hand-written rather than routed through the shared library.
------------------------------------------------------------------------------

-- log(1 - q^k), as an infinite series.
mercatorLogMinus :: Int -> FormalPowerSeries Rational
mercatorLogMinus k = fromInfiniteList [ coeffAt n | n <- [0 ..] ]
  where
    coeffAt :: Int -> Rational
    coeffAt n
      | n == 0 || n `mod` k /= 0 = 0
      | otherwise                = neg (unit </> embedNat (n `div` k))

-- log(1 + q^k), as an infinite series.
mercatorLogPlus :: Int -> FormalPowerSeries Rational
mercatorLogPlus k = fromInfiniteList [ coeffAt n | n <- [0 ..] ]
  where
    coeffAt :: Int -> Rational
    coeffAt n
      | n == 0 || n `mod` k /= 0 = 0
      | otherwise =
          let j = n `div` k
              term = unit </> embedNat j
          in  if odd j then term else neg term

------------------------------------------------------------------------------
-- The extraction loop itself.
--
-- Compare this to euler_product_extractor.frm's #do loop, or
-- extractor_monkey.hs's `step`: same algorithm, same peeling rule
--   c > 0  =>  peel (1 - q^k)^c   =>  contributes  Zeta(k)^c
--   c < 0  =>  peel (1 + q^k)^|c| =>  contributes  (Zeta(2k)/Zeta(k))^|c|
-- but here "peeling" never touches NUM or DEN again once we've taken their
-- logs -- it's just "add a correction to L so that L's coefficient at k
-- becomes exactly 0", which cancels that order for good and lets us move on
-- (see tex/main.tex, "Choosing the factor, and the zeta it becomes").
------------------------------------------------------------------------------

-- The sparse update to add to L once we've read off c at order k.
-- (When c == 0 this scales a Mercator series by 0, i.e. adds the zero
-- series back to L -- harmless, so callers don't need a special case.)
correction :: Int -> Integer -> FormalPowerSeries Rational
correction k c
  | c > 0     = scale (fromInteger c)          (mercatorLogMinus k)
  | otherwise = scale (fromInteger (negate c)) (mercatorLogPlus  k)

-- Pull an exact integer out of a Rational, or blow up loudly if it isn't
-- one. This is tex/main.tex's Lemma "Integrality at the reading order": the
-- coefficient at the lowest not-yet-cancelled order is ALWAYS a whole
-- number once every lower order has already been corrected away. If this
-- ever fires, something upstream (NUM/DEN, or the correction formula) is
-- wrong -- it should never legitimately happen, so we fail loudly rather
-- than silently rounding.
readOffInteger :: Int -> Rational -> Integer
readOffInteger k r
  | denominator r == 1 = numerator r
  | otherwise = error $
      "extractor_logstream: integrality lemma failed at order " ++ show k ++
      ": coefficient is " ++ show r ++ ", not a whole number"

-- allSteps NUM DEN produces, for every order k = 1, 2, 3, ... (forever --
-- this is the spigot: nothing here is bounded in advance), the pair
-- (k, c) where c is the net exponent peeled at that order. c == 0 just
-- means "nothing to peel at this order", which is worth showing explicitly
-- so you can see the sparsity for yourself.
--
-- `numCoeffs`/`denCoeffs` are the plain coefficient lists [1, a_1, ..., a_d]
-- of NUM(q)/DEN(q) -- `polyLog` wants the polynomial directly, not a
-- padded-to-infinity FormalPowerSeries, precisely so it can see the true
-- (small) degree d and stay O(d) per coefficient.
--
-- Note: it's the CALLER's job to decide how far to look (`take n`,
-- typically). If a product genuinely terminates (all future c's are 0),
-- filtering for only the nonzero shifts and then asking for more than
-- actually exist will never come back -- exactly as honest laziness should
-- behave: it keeps looking rather than lying about being done. `allSteps`
-- itself, unfiltered, always produces its next element immediately.
allSteps :: [Rational] -> [Rational] -> [(Int, Integer)]
allSteps numCoeffs denCoeffs = go 1 initialLog
  where
    -- The one-time seed step: L = log(NUM) - log(DEN), each an O(d) closed
    -- form (Proposition "Seed logarithm via Newton's identities"), not a
    -- generic O(k)-per-coefficient power-series division.
    initialLog = polyLog numCoeffs <-> polyLog denCoeffs

    go :: Int -> FormalPowerSeries Rational -> [(Int, Integer)]
    go k l =
      let c  = readOffInteger k (coefficient k l)
          l' = l <+> correction k c     -- cancel order k for good
      in  (k, c) : go (k + 1) l'

------------------------------------------------------------------------------
-- Rendering the running product as Zeta(...) factors -- same representation
-- and rendering as extractor_fast.hs / extractor_monkey.hs, reused here
-- verbatim so the three outputs are directly comparable by eye.
------------------------------------------------------------------------------
type Zetas = Map.Map Int Integer

toZetas :: [(Int, Integer)] -> Zetas
toZetas = Map.filter (/= 0) . foldl' step Map.empty
  where
    step z (k, c)
      | c > 0     = bump z k c
      | otherwise = bump (bump z (2 * k) (negate c)) k c
    bump z arg e = Map.insertWith (+) arg e z

renderZetas :: Zetas -> String
renderZetas z = render numer ++ " / (" ++ render denom ++ ")"
  where
    numer = [ (a, e)        | (a, e) <- Map.toList z, e > 0 ]
    denom = [ (a, negate e) | (a, e) <- Map.toList z, e < 0 ]
    term (a, e) = "Zeta(" ++ show a ++ ")" ++ if e == 1 then "" else "^" ++ show e
    render xs = if null xs then "1" else intercalate "*" (map term xs)

------------------------------------------------------------------------------
-- Demo: the same running example as every other extractor here, 1/(n*phi(n)).
--   NUM(q) = 1 - q + q^3
--   DEN(q) = 1 - q - q^2 + q^3
-- This target is known to be non-terminating (see the root CLAUDE.md /
-- tex/main.tex), so asking for "the first 9 real shifts" below is safe --
-- there will always be another one to find.
------------------------------------------------------------------------------
num0, den0 :: [Rational]
num0 = [1, -1, 0, 1]
den0 = [1, -1, -1, 1]

main :: IO ()
main = do
  let steps = allSteps num0 den0

  putStrLn "-- first 50 orders (spigot-style: nothing below was precomputed to a fixed N) --"
  mapM_ describeStep (take 50 steps)

  putStrLn ""
  let realShifts = filter (\(_, c) -> c /= 0) steps
      firstTwentyFive  = take 25 realShifts
  putStrLn "-- first 25 real shifts (compare with pointwise_test.py's expected_shifts) --"
  print firstTwentyFive

  putStrLn ""
  putStrLn ("Accumulator so far: " ++ renderZetas (toZetas firstTwentyFive))
  where
    describeStep (k, 0) = putStrLn ("  order " ++ show k ++ ": nothing to peel")
    describeStep (k, c) = putStrLn ("  order " ++ show k ++ ": peel exponent " ++ show c)
