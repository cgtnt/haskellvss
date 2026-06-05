module Crypto.Types where

-- cryptographic types
newtype Secret = Secret Integer deriving (Show)

data Share = Share {
    shareId :: Integer, 
    shareValue :: Integer
} deriving (Show)

newtype Commitment = Commitment Integer deriving (Show)

-- math util types
newtype Polynomial = Polynomial [Integer] deriving (Show)

data Point = Point {
    pointX :: Integer, 
    pointY :: Integer
} deriving (Show)
