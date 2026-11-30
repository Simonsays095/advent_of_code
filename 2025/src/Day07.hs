module Day07 (solve_p1, solve_p2) where
import Data.Maybe (fromMaybe)
import Data.List (elemIndex)

type TachSplit = ([Int], Int)

-- Sorted insert (without duplication)
insert :: Int -> [Int] -> [Int]
insert x [] = [x]
insert x prev@(h : xs)
    | x == h = prev
    | x < h = x : prev
    | otherwise = h : insert x xs

stepSingle :: [Char] -> TachSplit -> Int -> TachSplit
stepSingle [] acc x = acc
stepSingle row (xs, num) x =
    let next = row !! x
    in if next == '^' then (insert (x+1) . insert (x-1) $ xs, num + 1) else (insert x xs, num)

stepRow :: TachSplit -> [Char] -> TachSplit
stepRow (xs, num) row = foldl (stepSingle row) ([], num) xs

solve_p1 :: String -> IO ()
solve_p1 input = do
    let (top : xs) = lines input
        x = fromMaybe (-1) $ elemIndex 'S' top
    print top
    print x
    print xs
    let res = foldl stepRow ([x], 0) xs
    print res
    print "Day 7 Part 1"

-----------------------------------------------------

-- Idea: Each tachyon beam has a "weight" showing how many timelines get there.
-- No more counting individual splits.
type TachCount = (Int, Int)

-- Sorted insert (without duplication)
insert' :: TachCount -> [TachCount] -> [TachCount]
insert' x [] = [x]
insert' new@(x, newNum) prev@(h@(val, num) : xs)
    | x == val = (val, num+newNum) : xs
    | x < val = new : prev
    | otherwise = h : insert' new xs

stepSingle' :: [Char] -> [TachCount] -> TachCount -> [TachCount]
stepSingle' [] acc x = acc
stepSingle' row acc x@(val, num) =
    let next = row !! val
    in if next == '^' then insert' (val+1, num) . insert' (val-1, num) $ acc else insert' x acc

stepRow' :: [TachCount] -> [Char] -> [TachCount]
stepRow' acc row = foldl (stepSingle' row) [] acc

solve_p2 :: String -> IO ()
solve_p2 input = do
    let (top : xs) = lines input
        x = fromMaybe (-1) $ elemIndex 'S' top
    print top
    print x
    print xs

    let res = foldl stepRow' [(x, 1)] xs
    print res
    let final = sum $ map snd res
    print final
    print "Day 7 Part 2"
