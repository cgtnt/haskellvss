module Crypto.Ops (
    splitSecret,
    --verifyShare,
    reconstructSecret
) where
import Crypto.Types
import Crypto.Math
import Crypto.Constants
import Crypto.Random
import Crypto.RNG (CryptoRNGState)

-- generates a polynomial for sharing a secret into specified number of shares 
generatePolynomial :: CryptoRNGState -> Secret -> Integer -> IO Polynomial 
generatePolynomial rngState (Secret s) k = do
    restCoeffs <- generateRandomKInField rngState (finiteFieldPrime) (k-1)
    return $ Polynomial (s:restCoeffs)

-- split secret into n shares out of which k are needed to reconstruct it
splitSecret :: CryptoRNGState -> Secret -> Integer -> Integer -> IO [Share]
splitSecret rngState secret total threshold = do
    polynomial <- generatePolynomial rngState secret threshold
    return [ Share { shareId = x, shareValue = evaluatePolynomial (finiteFieldPrime) polynomial x } | x <- [1..total] ]

-- attempts to reconstruct the secret from given shares
reconstructSecret :: [Share] -> Secret
reconstructSecret shares = 
    Secret $ interpolate (finiteFieldPrime) points 
    where points = [ Point { pointX = shareId share, pointY = shareValue share } | share <- shares ]
