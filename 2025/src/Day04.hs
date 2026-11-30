module Day04 (solve_p1, solve_p2) where
import Control.Monad (forM, when)

-- 2D cartesian product with a monadic function
cartesianMap2D :: [a] -> [b] -> (a -> b -> c) -> [[c]]
cartesianMap2D xs ys f = [[f x y | y <- ys] | x <- xs]

-- Handle bounds, padding with '.'
getLocation :: [String] -> Int -> Int -> Char
getLocation warehouse x y
    | x < 0 || y < 0 = '.'
    | x >= length warehouse || y >= length (warehouse !! x) = '.'
    | otherwise = (warehouse !! x ) !! y

-- Returns true when the location is TP and accessible
analyzeTP :: [String] -> Int -> Int -> Bool
analyzeTP warehouse x y
  | (warehouse !! x) !! y == '.' = False
  | otherwise =
    let isTP x y = if getLocation warehouse x y == '@' then 1 else 0
        count
            = isTP (x-1) (y-1)
            + isTP (x-1) y
            + isTP (x-1) (y+1)
            + isTP x (y-1)
            + isTP x (y+1)
            + isTP (x+1) (y-1)
            + isTP (x+1) y
            + isTP (x+1) (y+1)
    in count < 4

solve_p1 :: String -> IO ()
solve_p1 input = do
    let warehouse = lines input
    let height = length warehouse
    let width = length . head $ warehouse
    print height
    print width
    let res = cartesianMap2D [0..height-1] [0..width-1] (analyzeTP warehouse)
    print res
    let count = sum $ map (length . filter id) res
    print count
    print "Day 4 Part 1"

-----------------------------------------------------

-- Returns the update map char after accessible TP are removed.
-- Can't just use `return if analyzeTP warehouse x y then '@' else '.' since
-- this would convert inaccessible TP to '.'
analyzeTP2 :: [String] -> Int -> Int -> Char
analyzeTP2 warehouse x y
    | (warehouse !! x) !! y == '.' = '.'
    | otherwise =
        let isAccessible = analyzeTP warehouse x y
        in if isAccessible then '.' else '@'

-- One round of updating the warehouse, removing accessible TP
updateWarehouse :: [String] -> IO [String]
updateWarehouse warehouse = do
    let height = length warehouse
    let width = length . head $ warehouse
    return (cartesianMap2D [0..height-1] [0..width-1] (analyzeTP2 warehouse))

countChar :: [String] -> Char -> Int
countChar xs c = length $ concatMap (filter (==c)) xs

-- Recursively remove all TP in waves until no more can be removed
removeAll :: [String] -> IO [String]
removeAll warehouse = do
    let orig = countChar warehouse '@'
    res <- updateWarehouse warehouse
    let final = countChar res '@'
    putStrLn $ "Removed " ++ show (orig - final) ++ " TP"
    if orig == final then return res else removeAll res

solve_p2 :: String -> IO ()
solve_p2 input = do
    let warehouse = lines input
    res <- removeAll warehouse
    let orig = countChar warehouse '@'
    let final = countChar res '@'
    print $ orig - final
    print "Day 4 Part 2"
