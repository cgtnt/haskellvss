module Crypto.Ops (
    splitSecret,
    verifyShare,
    reconstructSecret
) where
import Crypto.Types
import Crypto.Math
import Crypto.Constants
import Crypto.Random
import Crypto.RNG (CryptoRNGState)

-- Generates a polynomial for sharing a secret into specified number of shares 
generatePolynomial :: CryptoRNGState -> Secret -> Integer -> IO Polynomial 
generatePolynomial rngState (Secret s) k = do
    restCoeffs <- generateRandomKInField rngState shamirPrime (k-1)
    return $ Polynomial (s:restCoeffs)

-- Splits secret into n shares out of which k are needed to reconstruct it
splitSecret :: CryptoRNGState -> Secret -> Integer -> Integer -> IO ([Share], [Commitment])
splitSecret rngState secret total threshold = do
    polynomial <- generatePolynomial rngState secret threshold
    let shares = calculateShares polynomial total
    let commitments = calculateCommitments polynomial
    return (shares, commitments)

-- Evaluates polynomial for secret sharing at n points to obtain n shares
calculateShares :: Polynomial -> Integer -> [Share]
calculateShares polynomial total = 
    [ Share { shareId = x, shareValue = evaluatePolynomial shamirPrime polynomial x } | x <- [1..total] ]

-- Calculates commitments for verification of shares
calculateCommitments :: Polynomial -> [Commitment]
calculateCommitments (Polynomial coeffs) = 
    [ Commitment { commitmentId = c_id, commitmentValue = pow_mod vssPrime vssGenerator coeff} | (c_id, coeff) <- zip [0..] coeffs ]

-- Attempts to verify the share against the given commitments
verifyShare :: Share -> [Commitment] -> Bool
verifyShare share commitments = 
    left == right 
    where 
        left = pow_mod vssPrime vssGenerator (shareValue share)
        right_terms = [ pow_mod vssPrime (commitmentValue com) ((shareId share) ^ (commitmentId com)) | com <- commitments ] 
        right = foldl (\acc x -> (acc * x) `mod` vssPrime) 1 right_terms

-- Attempts to reconstruct the secret from given shares
-- Returns either the reconstructed share or error message if there are not enough valid shares to reconstruct the secret
reconstructSecret :: [Share] -> [Commitment] -> Either String Secret 
reconstructSecret shares commitments = 
    if (length verified_shares >= threshold) then
        let points = take threshold [ Point { pointX = shareId share, pointY = shareValue share } | share <- verified_shares] in
        Right . Secret $ interpolate shamirPrime points 
    else 
        Left "Not enough valid shares to reconstruct secret!"
    where 
        threshold = length commitments
        verified_shares = filter (\share -> verifyShare share commitments) shares
