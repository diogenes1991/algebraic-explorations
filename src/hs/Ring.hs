module Ring where

import Prelude hiding ((<*>))

-- | A ring with additive inverse.  Minimal: unit, zero, neg, (<+>), (<*>).
--   Subtraction is derived from addition and negation.
class Eq a => Ring a where
    unit  :: a
    zero  :: a
    neg   :: a -> a
    (<+>) :: a -> a -> a
    (<*>) :: a -> a -> a

(<->) :: Ring a => a -> a -> a
p <-> q = p <+> neg q

instance Ring Integer where
    (<+>) = (+)
    (<*>) = (*)
    neg   = negate
    unit  = 1
    zero  = 0

-- | A field extends Ring with exact division and multiplicative inverse.
--   Default implementations are mutually recursive; supply at least one.
class Ring a => Field a where
    (</>) :: a -> a -> a
    inv   :: a -> a
    (</>) p q = p <*> inv q
    inv p     = unit </> p

instance Ring Rational where
    (<+>) = (+)
    (<*>) = (*)
    neg   = negate
    unit  = 1
    zero  = 0

instance Field Rational where
    (</>) = (/)

-- | The canonical ring homomorphism from the natural numbers into any ring:
--   embed n as n copies of `unit` added together. This gives "multiply (or,
--   over a Field, divide) by a small integer" for free, generically over any
--   Ring, without needing a dedicated `fromInteger`-style method in the
--   class itself (unlike Haskell's own Num).
embedNat :: Ring a => Int -> a
embedNat n = foldr (<+>) zero (replicate n unit)
