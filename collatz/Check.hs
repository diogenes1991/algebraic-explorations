module Main where
import Prelude hiding ((<*>))
import Control.Monad (forM_, unless)
import Weighted
import Ring
import Polynomial
import System.Environment (getArgs)

-- Small independent Laplace expansion. Skip zeros.
det :: [[Poly]] -> Poly
det [] = unit
det (r:rs) = foldr (<+>) zero
    [x <*> (if even k then d else neg d)
    | (k,x) <- zip [0..] r, x /= zero,
      let d = det [take k row ++ drop (k+1) row | row <- rs]]

check :: Int -> IO ()
check p = do
    let s = spectrum p
        matrix diag off =
            [[(if i == j then diag else zero) <->
              (if j == r then monomial (("z",q):off) 1 else zero)
             | j <- [1..p]]
             | i <- [1..p], let n = if odd i then 3*i+1 else i `div` 2,
               let r = 1 + (n-1) `mod` p, let q = (n-r) `div` p]
    unless (charPoly s == det (matrix (variable "L") []) &&
            detIminus s == det (matrix unit [("t",1)]))
           (error ("Mismatch for " ++ show p))

main :: IO ()
main = do
    args <- getArgs
    case args of
        [] -> mapM_ check [1..16] >> putStrLn "Both determinants passed for p=1..16"
        _ -> forM_ args $ \a -> do
            let s = spectrum (read a)
            print (a, transient s, [(length vs,w) | Cycle vs w <- cyclesOf s])
            print (charPoly s)
            print (detIminus s)
