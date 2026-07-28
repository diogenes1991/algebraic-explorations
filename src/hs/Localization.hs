module Localization where

import Prelude hiding ((<*>))
import Ring

-- | Formal fractions over a ring.  No GCD normalisation is performed;
--   equality is checked by cross multiplication.
data Localization a = MakeFraction a a

num :: Localization a -> a
num (MakeFraction n _) = n

den :: Localization a -> a
den (MakeFraction _ d) = d

instance Show a => Show (Localization a) where
    show (MakeFraction n d) = show n ++ "/" ++ show d

instance Ring a => Eq (Localization a) where
    p == q = (num p <*> den q) == (num q <*> den p)

instance Ring a => Ring (Localization a) where
    (<+>) p q = MakeFraction
                    (num p <*> den q <+> num q <*> den p)
                    (den p <*> den q)
    (<*>) p q = MakeFraction (num p <*> num q) (den p <*> den q)
    neg p     = MakeFraction (neg (num p)) (den p)
    unit      = MakeFraction unit unit
    zero      = MakeFraction zero unit

instance Ring a => Field (Localization a) where
    (</>) p q = p <*> MakeFraction (den q) (num q)
