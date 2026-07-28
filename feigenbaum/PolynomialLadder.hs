module Main where

import Prelude hiding ((<*>))
import Ring
import Polynomial

-- Haskell proof-of-concept for feigenbaum/polydivide_test.frm Test 1.
-- Source of truth there: FORM divides g^2(z)-z by g(z)-z for g_c(z)=z^2+c.
-- Expected quotient: z^2 + z + c + 1; expected remainder: 0.

pow :: Ring a => a -> Int -> a
pow _ 0 = unit
pow p n = p <*> pow p (n - 1)

z, c :: Polynomial Integer
z = variable "z"
c = variable "c"

g :: Polynomial Integer -> Polynomial Integer
g p = (p <*> p) <+> c

assert :: String -> Bool -> IO ()
assert label ok =
    if ok
        then putStrLn ("pass: " ++ label)
        else error ("FAIL: " ++ label)

main :: IO ()
main = do
    let divisor  = g z <-> z
        dividend = g (g z) <-> z
        expected = pow z 2 <+> z <+> c <+> constant 1
    putStrLn "FORM SOT: polydivide_test.frm Test 1"
    putStrLn "Compute (g^2(z)-z)/(g(z)-z) for g_c(z)=z^2+c, reducing in z."
    case divideByVariableMonic "z" dividend divisor of
        Nothing -> error "division failed: divisor is not monic in z"
        Just (remn, quotn) -> do
            putStrLn ("divisor:   " ++ show divisor)
            putStrLn ("dividend:  " ++ show dividend)
            putStrLn ("quotient:  " ++ show quotn)
            putStrLn ("remainder: " ++ show remn)
            assert "quotient matches FORM Test 1" (quotn == expected)
            assert "remainder is zero" (remn == zero)
