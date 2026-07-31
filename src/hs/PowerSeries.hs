-- | Formal power series R[[q]] over a coefficient ring R, as a Ring
--   instance -- the crystallization of the fact that formal power series
--   over a ring are themselves a ring.
--
--   Represented as an infinite lazy list of coefficients (index i = the
--   coefficient of q^i), the same representation extractor_logstream.hs
--   worked out by hand; this module is that representation promoted to a
--   reusable library type, parallel in spirit to Polynomial.hs.
module PowerSeries
    ( FormalPowerSeries
    , fromCoefficients
    , fromInfiniteList
    , constant
    , indeterminate
    , coefficient
    , scale
    , showPrefix
    , derivative
    , integrate
    , reciprocal
    ) where

import Prelude hiding ((<*>))
import Data.List (intercalate)
import Ring

-- | A power series a_0 + a_1 q + a_2 q^2 + ..., index i holding a_i.
--
--   On Eq: deriving it here gives the standard, well-understood semantics
--   for infinite Haskell structures -- comparing two series correctly
--   returns False in finite time the moment a coefficient differs, but will
--   not terminate if the two series are genuinely, infinitely equal. This is
--   exactly the same caveat every infinite Haskell list already carries
--   (e.g. [1,2..] == [1,2..] also loops); it isn't a new problem introduced
--   here, and it's why the `Eq a => Ring a` superclass constraint (Ring.hs)
--   can still be honestly satisfied by a genuinely infinite type.
newtype FormalPowerSeries a = FPS [a]
    deriving (Eq)

-- | Coefficient of q^n.
coefficient :: Int -> FormalPowerSeries a -> a
coefficient n (FPS s) = s !! n

-- | Scalar multiplication: c * f, multiplying every coefficient by a fixed
--   ring element directly (map, O(1) per position -- not routed through
--   `coefficient`/(!!), which would re-walk the list from the front every
--   time). FormalPowerSeries a is naturally an a-module; this is that
--   module structure's scaling operation.
scale :: Ring a => a -> FormalPowerSeries a -> FormalPowerSeries a
scale c (FPS s) = FPS (map (c <*>) s)

-- | Show the first n coefficients (there is deliberately no Show instance:
--   a power series is infinite, and Show is conventionally expected to
--   describe the whole value, not a silently truncated prefix of it).
showPrefix :: Show a => Int -> FormalPowerSeries a -> String
showPrefix n (FPS s) = "[" ++ intercalate ", " (map show (take n s)) ++ ", ...]"

-- | Build a series from a finite prefix of coefficients (power 0, 1, 2, ...);
--   every coefficient beyond the list is implicitly `zero`. This is how an
--   actual polynomial (e.g. a Bell-factor NUM or DEN) becomes a series.
fromCoefficients :: Ring a => [a] -> FormalPowerSeries a
fromCoefficients cs = FPS (cs ++ repeat zero)

-- | Wrap an already-infinite lazy list as-is, no padding. For series that
--   are genuinely nonzero at infinitely many orders (e.g. the Mercator
--   series log(1-q^k), which extractor_logstream.hs builds directly).
fromInfiniteList :: [a] -> FormalPowerSeries a
fromInfiniteList = FPS

-- | The constant series c + 0q + 0q^2 + ...
constant :: Ring a => a -> FormalPowerSeries a
constant c = FPS (c : repeat zero)

-- | The series "q" itself: 0 + 1*q + 0*q^2 + ...
indeterminate :: Ring a => FormalPowerSeries a
indeterminate = FPS (zero : unit : repeat zero)

-- Cauchy product on raw coefficient lists, corecursive (McIlroy-style):
-- coefficient n of the product is sum_{i=0}^n a_i * b_{n-i}. See
-- extractor_logstream.hs for the worked-through reasoning of why this
-- (and sReciprocal below) are safe self-referential definitions.
cauchy :: Ring a => [a] -> [a] -> [a]
cauchy (f : fs) gg@(g : gs) =
    (f <*> g) : zipWith (<+>) (map (f <*>) gs) (cauchy fs gg)

instance Ring a => Ring (FormalPowerSeries a) where
    zero = FPS (repeat zero)
    unit = FPS (unit : repeat zero)
    neg (FPS s) = FPS (map neg s)
    (<+>) (FPS a) (FPS b) = FPS (zipWith (<+>) a b)
    (<*>) (FPS a) (FPS b) = FPS (cauchy a b)

-- | d/dq of a series: if f = a0 + a1 q + a2 q^2 + ..., then
--   f' = a1 + 2 a2 q + 3 a3 q^2 + ..., i.e. coefficient n of f' is
--   (n+1) * a_(n+1). Only needs Ring (multiplying by a small integer, via
--   embedNat), not Field.
derivative :: Ring a => FormalPowerSeries a -> FormalPowerSeries a
derivative (FPS s) = FPS (zipWith (<*>) (map embedNat [1 ..]) (tail s))

-- | Antiderivative with the constant of integration fixed to 0 -- the only
--   case this project needs, since log(1) = 0. Coefficient n (n>=1) is
--   coefficient (n-1) of the input, divided by n.
integrate :: Field a => FormalPowerSeries a -> FormalPowerSeries a
integrate (FPS s) = FPS (zero : zipWith (</>) s (map embedNat [1 ..]))

-- | Reciprocal of a series with an invertible (nonzero) constant term.
--   Returns Nothing otherwise, mirroring Polynomial.divideByVariableMonic's
--   Maybe convention: not every series has an inverse, just as not every
--   polynomial division succeeds, so we don't force a dishonest total
--   Field instance onto FormalPowerSeries.
reciprocal :: Field a => FormalPowerSeries a -> Maybe (FormalPowerSeries a)
reciprocal (FPS (f0 : fs))
    | f0 == zero = Nothing
    | otherwise  = Just (FPS r)
  where
    r = inv f0 : map (neg (inv f0) <*>) (cauchy fs r)
