module Polynomial where

import Prelude hiding ((<*>))
import Ring

-- | Univariate polynomials over a ring, stored as a coefficient list
--   [a0, a1, a2, ...] representing a0 + a1*x + a2*x^2 + ...
newtype Polynomial a = Coefficients [a]

unwrap :: Polynomial a -> [a]
unwrap (Coefficients cs) = cs

instance Show a => Show (Polynomial a) where
    show p = showRec (unwrap p) "(" 0 ++ ")" where
        showRec (a:as) acc off
            | null as   = newacc
            | otherwise = showRec as newacc (off + 1)
            where newacc = acc ++ " + " ++ show a ++ " x^" ++ show off
        showRec [] acc _ = acc

add :: Ring a => Polynomial a -> Polynomial a -> Polynomial a
add p q = Coefficients (addRec (unwrap p) (unwrap q) []) where
    addRec [] qs acc     = acc ++ qs
    addRec ps [] acc     = acc ++ ps
    addRec (p:ps) (q:qs) acc
        | null ps && null qs = acc ++ [p <+> q]
        | null ps            = acc ++ [p <+> q] ++ qs
        | null qs            = acc ++ [p <+> q] ++ ps
        | otherwise          = addRec ps qs (acc ++ [p <+> q])

mul :: Ring a => Polynomial a -> Polynomial a -> Polynomial a
mul p q = mulRec p q (Coefficients [zero]) where
    mulRec (Coefficients (p:ps)) (Coefficients qs) acc
        | null ps   = newacc
        | otherwise = mulRec (Coefficients ps) (Coefficients (zero:qs)) newacc
        where newacc = add (Coefficients (map (<*> p) qs)) acc

instance Ring a => Ring (Polynomial a) where
    (<+>) = add
    (<*>) = mul
    unit  = Coefficients [unit]
    zero  = Coefficients [zero]
