module Main where

import Crypto.Ops
import Crypto.Types

import System.Environment 

import qualified Crypto.RNG (CryptoRNGState, newCryptoRNGState)

main :: IO ()
main = do
    args <- getArgs
    rngState <- Crypto.RNG.newCryptoRNGState
    case args of 
        ["split", secretFile, total, threshold] -> runSplit rngState secretFile (read total) (read threshold)
        ["verify", shareFile, commitmentsFile] -> runVerify shareFile commitmentsFile
        ("reconstruct":paths) -> runReconstruct paths
        ["help"] -> printUsage
        _ -> do 
            putStrLn "[Error] Invalid arguments. Usage:"
            printUsage

-- Handler for the split command - splits a secret into given number of shares
runSplit :: Crypto.RNG.CryptoRNGState -> FilePath -> Integer -> Integer -> IO ()
runSplit rngState secretFile total threshold = do
    if threshold > total then
        putStrLn "[Error] Threshold can't be greater than total number of shares."
    else if threshold < 2 then
        putStrLn "[Error] Threshold can't be lower than two."
    else do
        secretString <- readFile secretFile
        let secret = Secret (read secretString :: Integer)
        (shares, commitments) <- splitSecret rngState secret total threshold

        putStrLn "Secret has been split. Writing to files."
       
        writeCommitments secretFile commitments
        writeShares secretFile shares 

        putStrLn "[Sucess] Shares written to files."
    
-- Handler for the verify command - verifies if a share is valid against given commitments
runVerify :: FilePath -> FilePath -> IO ()
runVerify shareFile commitmentsFile = do
    share <- readShare shareFile
    commitments <- readCommitments commitmentsFile

    let valid = verifyShare share commitments
    if valid then
        putStrLn "[Sucess] Share is valid."
    else
        putStrLn "[Error] Share is invalid."

-- Handler for the reconstruct command - attempts to reconstruct the secret from given shares
runReconstruct :: [FilePath] -> IO ()
runReconstruct (commitmentsFile : secretFile : shareFiles) = do
    commitments <- readCommitments commitmentsFile
    shares <- readShares shareFiles 

    let res = reconstructSecret shares commitments
    case res of 
        Left errorMessage -> do
            putStrLn $ "[Error] " ++ errorMessage

        Right secret -> do
            putStrLn "[Sucess] Secret reconstructed. Writing to file."
            writeFile secretFile (show secret)
runReconstruct _ = putStrLn "[Error] Not enough arguments for reconstruct. See <help>."

-- Handler for help command - prints usage guide
printUsage :: IO () 
printUsage = do
    putStrLn ""
    putStrLn "split <secret_file> <total_shares> <threshold_shares> - Splits the content of the provided file into <total_shares> many shares, out of which <threshold> are needed to reconstruct the secret. The shares will be saved in files named <secret_file>_share_x and commitments to <secret_file>_commitments."
    putStrLn ""
    putStrLn "verify <share_file> <commitments_file> - Verifies whether the share at <share_file> is valid according to the commitments at <commitments_file>. This is also performed automatically by the reconstruct command."
    putStrLn ""
    putStrLn "reconstruct <commitments_file> <secret_file_out> <share_file_1> ... <share_file_k> - Processes the shares in <share_file_x>, verifies each one according to the commitments in <commitments_file> and writes the reconstructed secret (if successful) to <secret_file_out>. Otherwise prints an error message to standard output."
    putStrLn ""
    putStrLn "help - Prints these instructions again."

-- IO functions

writeCommitments :: FilePath -> [Commitment] -> IO ()
writeCommitments basePath commitments = do
    let commitmentsFile = basePath ++ "_commitments"
    writeFile commitmentsFile (show commitments)

writeShares :: FilePath -> [Share] -> IO ()
writeShares _ [] = return ()
writeShares basePath (share:rest) = do
        let shareFile = basePath ++ "_share_" ++ (show $ shareId share)
        writeFile shareFile (show share)
        writeShares basePath rest

readCommitments :: FilePath -> IO [Commitment]
readCommitments commitmentsFile = do
    commitmentsString <- readFile commitmentsFile
    return (read commitmentsString :: [Commitment])

readShare :: FilePath -> IO Share 
readShare shareFile = do
    shareString <- readFile shareFile
    return (read shareString :: Share)

readShares :: [FilePath] -> IO [Share]
readShares [] = return []
readShares (file:rest) = do
    share <- readShare file 
    restShares <- readShares rest
    return (share:restShares)
