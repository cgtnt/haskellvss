module Crypto.Types where

-- cryptographic types
newtype Secret = Secret Integer
newtype ShareID = ShareID Int 
data Share = Share {
    shareId :: ShareID, 
    shareValue :: Integer
}
newtype Commitment = Commitment Integer

-- math util types
data Point = Point {
    pointX :: Integer, 
    pointY :: Integer
}
