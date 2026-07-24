module Localization where

import Prelude hiding ((<*>))
import Ring

-- | Formal fractions over a ring.  No GCD normalisation is performed;
--   Eq would need to account for that (a/b = c/d iff a*d = b*c).
data Localization a = MakeFraction a a

num :: Localization a -> a
num (MakeFraction n _) = n

den :: Localization a -> a
den (MakeFraction _ d) = d

instance Show a => Show (Localization a) where
    show (MakeFraction n d) = show n ++ "/" ++ show d

instance Ring a => Ring (Localization a) where
    (<+>) p q = MakeFraction
                    (num p <*> den q <+> num q <*> den p)
                    (den p <*> den q)
    (<*>) p q = MakeFraction (num p <*> num q) (den p <*> den q)
    unit      = MakeFraction unit unit
    zero      = MakeFraction zero unit

instance Ring a => Field (Localization a) where
    (</>) p q = p <*> MakeFraction (den q) (num q)
