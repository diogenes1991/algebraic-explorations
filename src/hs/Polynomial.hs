module Polynomial
    ( Variable
    , Polynomial
    , constant
    , variable
    , monomial
    , fromCoefficients
    , terms
    , degreeIn
    , coefficientIn
    , shiftVariable
    , divideByVariableMonic
    ) where

import Prelude hiding ((<*>))
import qualified Data.Map.Strict as M
import Data.Map.Strict (Map)
import Data.List (intercalate, sortBy)
import Data.Ord (comparing)
import Ring

type Variable = String

-- | A monomial is a finite map variable -> exponent.  Missing variables have
--   exponent zero.  Negative exponents are intentionally rejected: this module
--   is for polynomial rings, not Laurent polynomial rings.
newtype Monomial = Monomial (Map Variable Int)
    deriving (Eq, Ord)

-- | Sparse multivariate polynomial over a coefficient ring.
--   The variables are carried by the monomial keys, so x and y are distinct
--   mathematical variables, not just list offsets.
newtype Polynomial a = Polynomial (Map Monomial a)
    deriving (Eq)

terms :: Polynomial a -> [(Map Variable Int, a)]
terms (Polynomial ts) = [(m, c) | (Monomial m, c) <- M.toList ts]

mkMonomial :: [(Variable, Int)] -> Monomial
mkMonomial vars
    | any ((< 0) . snd) vars = error "negative exponent in polynomial monomial"
    | otherwise             = Monomial (M.filter (/= 0) (M.fromListWith (+) vars))

monomialMul :: Monomial -> Monomial -> Monomial
monomialMul (Monomial p) (Monomial q) = Monomial (M.filter (/= 0) (M.unionWith (+) p q))

monomialDegreeIn :: Variable -> Monomial -> Int
monomialDegreeIn v (Monomial m) = M.findWithDefault 0 v m

removeVariable :: Variable -> Monomial -> Monomial
removeVariable v (Monomial m) = Monomial (M.delete v m)

addVariablePower :: Variable -> Int -> Monomial -> Monomial
addVariablePower v n (Monomial m)
    | n < 0     = error "negative variable shift"
    | n == 0    = Monomial m
    | otherwise = Monomial (M.insertWith (+) v n m)

normalize :: Ring a => Map Monomial a -> Polynomial a
normalize = Polynomial . M.filter (/= zero)

constant :: Ring a => a -> Polynomial a
constant c
    | c == zero = Polynomial M.empty
    | otherwise = Polynomial (M.singleton (Monomial M.empty) c)

variable :: Ring a => Variable -> Polynomial a
variable v = monomial [(v, 1)] unit

monomial :: Ring a => [(Variable, Int)] -> a -> Polynomial a
monomial vars c
    | c == zero = Polynomial M.empty
    | otherwise = Polynomial (M.singleton (mkMonomial vars) c)

fromCoefficients :: Ring a => Variable -> [a] -> Polynomial a
fromCoefficients v cs = foldl (<+>) zero
    [ monomial [(v, i)] c | (i, c) <- zip [0..] cs ]

add :: Ring a => Polynomial a -> Polynomial a -> Polynomial a
add (Polynomial p) (Polynomial q) = normalize (M.unionWith (<+>) p q)

mul :: Ring a => Polynomial a -> Polynomial a -> Polynomial a
mul (Polynomial p) (Polynomial q) = normalize (M.fromListWith (<+>) products)
  where
    products =
        [ (monomialMul mp mq, cp <*> cq)
        | (mp, cp) <- M.toList p
        , (mq, cq) <- M.toList q
        ]

negateP :: Ring a => Polynomial a -> Polynomial a
negateP (Polynomial p) = normalize (M.map neg p)

instance Ring a => Ring (Polynomial a) where
    (<+>) = add
    (<*>) = mul
    neg   = negateP
    unit  = constant unit
    zero  = Polynomial M.empty

degreeIn :: Variable -> Polynomial a -> Int
degreeIn v (Polynomial p)
    | M.null p  = -1
    | otherwise = maximum [monomialDegreeIn v m | m <- M.keys p]

coefficientIn :: Ring a => Variable -> Int -> Polynomial a -> Polynomial a
coefficientIn v k (Polynomial p) = normalize (M.fromListWith (<+>) coeffs)
  where
    coeffs =
        [ (removeVariable v m, c)
        | (m, c) <- M.toList p
        , monomialDegreeIn v m == k
        ]

shiftVariable :: Ring a => Variable -> Int -> Polynomial a -> Polynomial a
shiftVariable v n (Polynomial p) = normalize (M.fromListWith (<+>) shifted)
  where
    shifted = [(addVariablePower v n m, c) | (m, c) <- M.toList p]

leadingCoefficientIn :: Ring a => Variable -> Polynomial a -> Polynomial a
leadingCoefficientIn v p = coefficientIn v (degreeIn v p) p

-- | Polynomial long division in a selected variable, for monic divisors.
--   Other variables are treated as coefficient data.  This is deliberately
--   explicit about the reduction variable: division in z over Q[c] is not the
--   same operation as division in c over Q[z].
--
--   Returns (remainder, quotient), matching Quotient.(//).
divideByVariableMonic
    :: Ring a
    => Variable
    -> Polynomial a
    -> Polynomial a
    -> Maybe (Polynomial a, Polynomial a)
divideByVariableMonic v dividend divisor
    | divisor == zero = Nothing
    | leadingCoefficientIn v divisor /= unit = Nothing
    | otherwise = Just (go dividend zero)
  where
    divisorDegree = degreeIn v divisor

    go remn quotn
        | remDegree < divisorDegree = (remn, quotn)
        | otherwise                 = go remn' quotn'
      where
        remDegree = degreeIn v remn
        leadCoeff = coefficientIn v remDegree remn
        term      = shiftVariable v (remDegree - divisorDegree) leadCoeff
        remn'     = remn <-> (term <*> divisor)
        quotn'    = quotn <+> term

monomialSortKey :: Monomial -> (Int, [(Variable, Int)])
monomialSortKey (Monomial m) = (sum (M.elems m), M.toDescList m)

showMonomial :: Monomial -> String
showMonomial (Monomial m)
    | M.null m  = ""
    | otherwise = intercalate "*" (map showVar (M.toAscList m))
  where
    showVar (v, 1) = v
    showVar (v, e) = v ++ "^" ++ show e

instance Show a => Show (Polynomial a) where
    show (Polynomial p)
        | M.null p  = "0"
        | otherwise = intercalate " + " (map showTerm ordered)
      where
        ordered = sortBy (flip (comparing (monomialSortKey . fst))) (M.toList p)
        showTerm (m, c)
            | null mono = show c
            | otherwise = show c ++ "*" ++ mono
          where
            mono = showMonomial m
