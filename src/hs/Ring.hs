module Ring where

import Prelude hiding ((<*>))

-- | A ring (without additive inverse for now; negation lives in a subclass
--   once we add it).  Minimal: unit, zero, (<+>), (<*>).
class Ring a where
    unit  :: a
    zero  :: a
    (<+>) :: a -> a -> a
    (<*>) :: a -> a -> a

instance Ring Integer where
    (<+>) = (+)
    (<*>) = (*)
    unit  = 1
    zero  = 0

-- | A field extends Ring with exact division and multiplicative inverse.
--   Default implementations are mutually recursive; supply at least one.
class Ring a => Field a where
    (</>) :: a -> a -> a
    inv   :: a -> a
    (</>) p q = p <*> inv q
    inv p     = unit </> p
