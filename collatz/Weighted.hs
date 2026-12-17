{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE FlexibleContexts #-}
-- From repo root: ghci -XFlexibleInstances -isrc/hs collatz/Weighted.hs
module Weighted where

import Prelude hiding ((<*>))
import Control.Monad.ST (ST, runST)
import Data.Array.ST (STUArray, newArray, readArray, writeArray)
import Data.List (foldl')
import Polynomial
import Ring

data Cycle = Cycle { vertices :: [Int], weight :: !Int } deriving (Eq, Show)
data Spectrum = Spectrum { transient :: !Int, cyclesOf :: [Cycle] } deriving (Eq, Show)

-- Positive representatives: T(i) = p*q + j, 1 <= j <= p.
edge :: Int -> Int -> (Int, Int)
edge p i
    | even i = (i `quot` 2, 0)
    | otherwise = let (q,r) = (3*i) `quotRem` p in (r+1,q)

marks :: Int -> ST s (STUArray s Int Int)
marks p = newArray (1,p) 0

-- Each walk has its own positive tag. A repeat of that tag closes
-- a new cycle; hitting any older tag terminates the walk.
spectrum :: Int -> Spectrum
spectrum p
    | p < 1 || p > maxBound `div` 3 = error "modulus outside safe Int range"
    | otherwise = runST $ do
        tags <- marks p
        let collect start i acc !w =
                let (j,q) = edge p i
                in if j == start then Cycle (reverse (i:acc)) (w+q)
                   else collect start j (i:acc) (w+q)
            walk tag i cs = do
                seen <- readArray tags i
                if seen == 0
                    then writeArray tags i tag >> walk tag (fst (edge p i)) cs
                    else if seen == tag
                         then let !c = collect i i [] 0 in pure (c:cs)
                         else pure cs
            scanTags i cs
                | i > p = pure (Spectrum (p - sum (map (length . vertices) cs)) (reverse cs))
                | otherwise = walk i i cs >>= scanTags (i+1)
        scanTags 1 []

type Poly = Polynomial Integer

charPoly, detIminus :: Spectrum -> Poly
charPoly (Spectrum m cs) = foldl' (<*>) (monomial [("L",m)] 1)
    [monomial [("L",length vs)] 1 <-> monomial [("z",w)] 1 | Cycle vs w <- cs]
detIminus (Spectrum _ cs) = foldl' (<*>) unit
    [unit <-> monomial [("t",length vs),("z",w)] 1 | Cycle vs w <- cs]
