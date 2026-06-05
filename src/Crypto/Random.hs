module Crypto.Random where
import Crypto.RNG (CryptoRNGState, runCryptoRNGT, randomR)

-- randomly generates an element of a finite field
randomRange :: CryptoRNGState -> Integer -> IO Integer
randomRange rngState prime = runCryptoRNGT rngState (randomR (1, prime - 1))

-- generates list of k (not necessarily distinct) elements in given finite field
generateRandomKInField :: CryptoRNGState -> Integer -> Integer -> IO [Integer]
generateRandomKInField _ _ 0 = return []
generateRandomKInField rngState prime k = do
    cur <- randomRange rngState prime
    rest <- generateRandomKInField rngState prime (k-1)
    return $ cur:rest
