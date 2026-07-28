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
q = fromCoefficients "x" (map (MakeFraction 1) [1, 4, 5])

-- polynomial over Q[x,y]: 1 + (1 + x)y
qxy :: Polynomial (Localization Integer)
qxy = constant (MakeFraction 1 1)
      <+> variable "y"
      <+> (variable "x" <*> variable "y")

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
    putStrLn "\n--- polynomial over Q[x,y] ---"
    print qxy
