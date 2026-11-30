module Day05 (solve_p1, solve_p2) where
import Data.List.Split (splitOn)
import Control.Monad (foldM)

data Interval = Interval {
    start :: Int,
    end :: Int
} deriving Show

parseRange :: String -> Interval
parseRange x =
    let (start : end) = splitOn "-" x
    in Interval {
        start = read start,
        end = read $ head end
        }

parse :: [String] -> Bool -> ([Interval], [Int]) -> IO ([Interval], [Int])
parse [] _ res = return res
parse ("" : xs) _ res = parse xs True res -- Switch modes
parse (line : xs) False (ranges, ingredients) = do
    let newRanges = parseRange line : ranges
    parse xs False (newRanges, ingredients)
parse (line : xs) True (ranges, ingredients) = do
    let newIngredients = read line : ingredients
    parse xs True (ranges, newIngredients)

contains :: Int -> Interval -> Bool
contains x range
    | x < start range = False
    | x > end range = False
    | otherwise = True

isFresh :: [Interval] -> Int -> Bool
isFresh ranges x = any (contains x) ranges

solve_p1 :: String -> IO ()
solve_p1 input = do
    (ranges, ingredients) <- parse (lines input) False ([], [])
    print ranges
    print ingredients
    let fresh = map (isFresh ranges) ingredients
    print $ length . filter id $ fresh
    print "Day 5 Part 1"

-----------------------------------------------------

union :: Interval -> Interval -> [Interval]
union lhs rhs
    -- No overlap
    | end lhs < start rhs - 1 = [lhs, rhs]
    | end rhs < start lhs - 1 = [rhs, lhs]
    -- Overlap
    | otherwise =
        let l = min (start lhs) (start rhs)
            r = max (end lhs) (end rhs)
        in [Interval {start = l, end = r}]

combine :: [Interval] -> Interval -> [Interval]
combine [] x = [x]
combine (h : xs) x =
    let both = union x h
    in if length both == 2 then h : combine xs x else both ++ xs

merge :: [Interval] -> Interval -> IO [Interval]
merge [] x = do return [x]
merge input x = do
    let out = foldl combine [x] input
    putStrLn $ "merge: " ++ show x ++ " " ++ show (length input) ++ " -> " ++ show (length out)
    -- print out
    return out

intervalLength :: Interval -> Int
intervalLength x = end x - start x + 1 -- inclusive

-- too low: 272880073786443
-- too low: 47191378894459
-- correct: 354226555270043
solve_p2 :: String -> IO ()
solve_p2 input = do
    (ranges, _) <- parse (lines input) False ([], [])
    -- print ranges
    print $ head ranges
    putStrLn $ "Maximum ranges: " ++ show (length ranges)
    res <- foldM merge [] ranges
    -- print res
    let size = sum $ map intervalLength res
    print size
    print "Day 5 Part 2"
