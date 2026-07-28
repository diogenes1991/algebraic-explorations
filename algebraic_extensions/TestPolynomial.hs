module Main where

import Prelude hiding ((<*>))
import Ring
import Polynomial

assert :: String -> Bool -> IO ()
assert label ok =
    if ok
        then putStrLn ("pass: " ++ label)
        else error ("FAIL: " ++ label)

pow :: Ring a => a -> Int -> a
pow _ 0 = unit
pow p n = p <*> pow p (n - 1)

x, y, z, c :: Polynomial Integer
x = variable "x"
y = variable "y"
z = variable "z"
c = variable "c"

polyX, polyY, expectedProduct :: Polynomial Integer
polyX = pow x 2 <+> constant 22
polyY = pow y 4 <-> constant 3
expectedProduct =
    monomial [("x", 2), ("y", 4)] 1
    <-> monomial [("x", 2)] 3
    <+> monomial [("y", 4)] 22
    <-> constant 66

-- FORM polydivide_test.frm Test 1 source equations for g_c(z)=z^2+c.
g :: Polynomial Integer -> Polynomial Integer
g p = (p <*> p) <+> c

fixedDivisor, secondIterateMinusZ, expectedQuotient :: Polynomial Integer
fixedDivisor       = g z <-> z
secondIterateMinusZ = g (g z) <-> z
expectedQuotient   = pow z 2 <+> z <+> c <+> constant 1

main :: IO ()
main = do
    assert "Show exposes variable names" (show polyX /= show polyY)
    assert "distinct variables multiply as multivariate terms" (polyX <*> polyY == expectedProduct)
    assert "degree in x" (degreeIn "x" expectedProduct == 2)
    assert "degree in y" (degreeIn "y" expectedProduct == 4)
    case divideByVariableMonic "z" secondIterateMinusZ fixedDivisor of
        Nothing -> error "FAIL: monic division in z returned Nothing"
        Just (remn, quotn) -> do
            assert "FORM Test 1 quotient: (g^2-z)/(g-z)" (quotn == expectedQuotient)
            assert "FORM Test 1 remainder is zero" (remn == zero)
