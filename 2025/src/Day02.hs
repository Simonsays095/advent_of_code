module Day02 (solve_p1, solve_p2) where
import Control.Monad (filterM, forM)
import Data.List (nub)

wordsWhen :: (Char -> Bool) -> String -> [String]
wordsWhen p s = case dropWhile p s of
    "" -> []
    s' -> w : wordsWhen p s''
        where (w, s'') = break p s'

splitOnDelim :: Char -> String -> [String]
splitOnDelim delim = wordsWhen (==delim)

expand :: String -> [Int]
expand range =
    case map read (splitOnDelim '-' range) of
        [a, b] -> [a .. b]
        _ -> error "Invalid number of arguments"

splitNum :: String -> (String, String)
splitNum num =
    let half = length num `div` 2
    in splitAt half num

isInvalid :: Int -> IO Bool
isInvalid num
    | odd $ length $ show num = do return False
    | otherwise = do
        let repr = show num
            (left, right) = splitNum repr
        -- print repr
        return (left == right)

solve_p1 :: String -> IO ()
solve_p1 input = do
    print "Day 2 Part 1"
    let ranges = splitOnDelim ',' input
    let full = map expand ranges
    -- print full
    dupes <- mapM (filterM isInvalid) full
    -- print dupes
    let totalEach = map sum dupes
    print totalEach
    let total = sum totalEach
    print total

-----------------------------------------------------


splitNumN :: Int -> String -> [String]
splitNumN n num =
    let len = length num `div` n
    in splitUntil num len n
        where
            -- recursively split until n digits consumed (similar to the chunk function)
            splitUntil :: String -> Int -> Int -> [String]
            splitUntil s _ 0 = []
            splitUntil s lenPieces left =
                let (head, rest) = splitAt lenPieces s
                in head : splitUntil rest lenPieces (left - 1)

-- First attempt, for loop over n and mapping over num
isInvalid_p2 :: Int -> Int -> IO Bool
isInvalid_p2 n num
    | length (show num) `mod` n > 0 = do return False
    | otherwise = do
        let repr = show num
            pieces = splitNumN n repr
            val = head pieces
        -- print repr
        return (all (== val) pieces)

-- Attempt to optimize, by selecting numRepeats bounds based on actual numDigits (instead of maximum)
isInvalid_p22 :: Int -> IO Bool
isInvalid_p22 num = do
    let numDigits = length $ show num
        numRepeats = [2..numDigits]
    invalid <- mapM (`isInvalid_p2` num) numRepeats
    return $ or invalid

solve_p2 :: String -> IO ()
solve_p2 input = do
    print "Day 2 Part 2"
    let ranges = splitOnDelim ',' input
    let full = concatMap expand ranges
    print $ length full
    dupes <- filterM isInvalid_p22 full
    print dupes
    let totalEach = sum dupes
    print totalEach
