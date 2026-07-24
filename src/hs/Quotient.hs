module Quotient where

import Prelude hiding ((<*>), (/))
import Ring
import Polynomial

-- | Euclidean domain: supports division with remainder.
--   Returns (remainder, quotient) — the remainder is first so that
--   'mod' and 'div' analogues are the natural projections.
--
--   TODO: Euclidean instance for Polynomial a (requires Field a for
--         leading-coefficient inversion during long division).
class Ring a => Euclidean a where
    (//) :: a -> a -> (a, a)    -- (remainder, quotient)

instance Euclidean Integer where
    (//) p q = (mod p q, quot p q)

-- | Quotient ring a / (generator).
--   'generator' is the ideal generator (a single element for PIDs).
--   'inject' reduces an element into the canonical representative.
--
--   For Polynomial a: generator is the modulus polynomial m(x),
--   inject p m = p mod m  (polynomial long division remainder).
--
--   TODO: instances for Polynomial (Localization Integer) to realise
--         Q[x]/(m(x)) algebraic extensions, and for
--         Polynomial (Polynomial (Localization Integer)) to handle the
--         two-variable quotients that arise in the Feigenbaum reduction.
class Euclidean a => Mod a where
    generator :: a
    inject    :: a -> a -> a
