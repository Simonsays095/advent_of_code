module Day06 (solve_p1, solve_p2) where
import Data.List.Split (splitOn, splitWhen)
import Data.List (transpose)

op :: Char -> (Int -> Int -> Int)
op '*' = (*)
op '+' = (+)
op x   = error $ "Invalid op char: " ++ [x]

doOp :: [Int] -> Char -> Int
doOp (h : nums) c = foldl (op c) h nums

solve_p1 :: String -> IO ()
solve_p1 input = do
    let xs = lines input
        prbs = transpose $ map (map read . filter (not . null) . splitOn " ") (init xs) :: [[Int]]
        ops = map head $ filter (not . null) $ splitOn " " (last xs)
        res = zipWith doOp prbs ops
    print $ sum res
    print "Day 6 Part 1"

-----------------------------------------------------

solve_p2 :: String -> IO ()
solve_p2 input = do
    let xs = lines input
        nums = map (filter (/= ' ')) $ reverse . transpose $ init xs
        prbs = map (map read) $ splitWhen (=="") nums :: [[Int]]
        ops = reverse . filter (/= ' ') $ last xs
        res = zipWith doOp prbs ops
    print $ sum res
    print "Day 6 Part 2"
