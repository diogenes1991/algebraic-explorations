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
