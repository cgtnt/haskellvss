module Crypto.Math where
import Crypto.Types

-- Evaluates a polynomial in finite field arithmetic at value x 
-- Horner's scheme
evaluatePolynomial :: Integer -> Polynomial -> Integer -> Integer 
evaluatePolynomial prime (Polynomial coeffs) x = foldr (\c acc -> (c + x*acc) `mod` prime) 0 coeffs

-- Raises a number to a power in finite field arithmetic
-- fast binary exponentiation 
pow_mod :: Integer -> Integer -> Integer -> Integer 
pow_mod prime num pow = helper 1 (num `mod` prime) pow
    where 
        helper acc _ 0 = acc
        helper acc base rem_pow = 
            let 
                exp_bit = rem_pow `mod` 2
                next_base = (base * base) `mod` prime
                next_pow = rem_pow `div` 2
                next_acc = if exp_bit == 1 
                            then (acc * base) `mod` prime 
                            else acc
            in helper next_acc next_base next_pow

-- Calculates multiplicative inverse of a number in finite field arithmetic
-- fermats little theorem
mul_inv_mod :: Integer -> Integer -> Integer 
mul_inv_mod prime num = pow_mod prime num (prime - 2) 

-- Lagrange interpolation in finite field arithmetic
interpolate :: Integer -> [Point] -> Integer
interpolate prime pts = (sum [((pointY pt) * influence (pointX pt) xs) `mod` prime | pt <- pts]) `mod` prime
    where
        xs = [pointX pt | pt <- pts]
        influence_term x_k x_j 
            | x_k /= x_j = (x_k * mul_inv_mod prime (x_k - x_j)) `mod` prime
            | otherwise = 1
        influence x_j x_all = foldl (\acc x_k -> (acc * (influence_term x_k x_j) `mod` prime)) 1 x_all 
