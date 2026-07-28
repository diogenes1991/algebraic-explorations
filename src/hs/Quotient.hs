module Quotient where

import Prelude hiding ((<*>), (/))
import Ring

-- | Euclidean domain: supports division with remainder.
--   Returns (remainder, quotient) — the remainder is first so that
--   'mod' and 'div' analogues are the natural projections.
class Ring a => Euclidean a where
    (//) :: a -> a -> (a, a)    -- (remainder, quotient)

instance Euclidean Integer where
    (//) p q = (mod p q, quot p q)

-- | Quotient ring a / (generator).
--   'generator' is the ideal generator (a single element for PIDs).
--   'inject' reduces an element into the canonical representative.
--
--   Multivariate polynomial quotients need more data than this class carries:
--   at minimum a chosen reduction variable for monic univariate-in-that-variable
--   reduction, or a monomial order plus a Gröbner basis for general ideals.
class Euclidean a => Mod a where
    generator :: a
    inject    :: a -> a -> a
