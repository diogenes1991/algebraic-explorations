module Main where

import Prelude hiding ((<*>))
import Ring
import Localization
import Polynomial

-- sample rationals
f, g :: Localization Integer
f = MakeFraction 3 2
g = MakeFraction 331 7

-- polynomial over Q: 1/1 + (1/4)x + (1/5)x^2
q :: Polynomial (Localization Integer)
q = Coefficients (map (MakeFraction 1) [1, 4, 5])

-- polynomial over Q[x] (two-variable):
-- represents (1/1) + (1/1 + 1/1·x)·y
-- i.e. an element of (Q[x])[y]
qxy :: Polynomial (Polynomial (Localization Integer))
qxy = Coefficients
    [ Coefficients [MakeFraction 1 1]           -- constant term (in y): 1
    , Coefficients [MakeFraction 1 1, MakeFraction 1 1]  -- y coefficient: 1 + x
    ]

main :: IO ()
main = do
    putStrLn "--- rationals ---"
    print f
    print g
    print (f <+> g)
    print (f <*> g)
    putStrLn "\n--- polynomial over Q ---"
    print q
    print (q <+> q)
    print (q <*> q)
    putStrLn "\n--- polynomial over Q[x]  (two-variable) ---"
    print qxy
