module Day08 (solve_p1, solve_p2) where
import Data.List.Split (splitWhen)
import Data.List (sortOn, find, findIndex, sort, sortBy)
import Control.Monad (msum)
import Data.Maybe (fromMaybe)
import qualified Data.Ord
import Data.Ord (comparing)

data Vec3 = Vec3 {
    x :: Int,
    y :: Int,
    z :: Int
} deriving Show

parse :: String -> Vec3
parse str =
    let [x, y, z] = map read $ splitWhen (==',') str
    in Vec3 x  y z

distance :: Vec3 -> Vec3 -> Float
distance lhs rhs =
    let xdist = fromIntegral (x lhs - x rhs) ^ 2
        ydist = fromIntegral (y lhs - y rhs) ^ 2
        zdist = fromIntegral (z lhs - z rhs) ^ 2
    in sqrt (xdist + ydist + zdist)

distanceOf :: [Vec3] -> (Int, Int) -> Float
distanceOf population (idx1, idx2) = distance (population !! idx1) (population !! idx2)

type Connection = (Int, Int)
type Circuit = [Int]

contains :: Int -> Circuit -> Bool
contains box circuit =
    case find (==box) circuit of
        Just x -> True
        Nothing -> False

addTo :: Int -> Int -> [Circuit] -> [Circuit]
addTo idx val = zipWith (\i circuit -> if i == idx then val : circuit else circuit) [0..]

mergeAt :: [Circuit] -> Int -> Int -> [Circuit]
mergeAt circuits i j =
    let low = min i j
        high = max i j - low
        (start, restStart) = splitAt low circuits
        (mid, end) = splitAt high restStart
        merged = head restStart ++ head end
        rest = start ++ tail mid ++ tail end
    in merged : rest

-- If both ends are in the same circuit, return the same circuit tagged with False
-- Otherwise, return the updated circuit, tagged with True
makeConnection :: [Circuit] -> Connection -> Maybe [Circuit]
makeConnection [] conn = Just [[fst conn, snd conn]]
makeConnection circuits conn@(lhs, rhs) =
    let lhsCircuit = findIndex (contains lhs) circuits
        rhsCircuit = findIndex (contains rhs) circuits
    in case (lhsCircuit, rhsCircuit) of
        (Nothing, Nothing) -> Just $ [lhs, rhs] : circuits
        (Nothing, Just idx) -> Just $ addTo idx lhs circuits
        (Just idx, Nothing) -> Just $ addTo idx rhs circuits
        (Just idxL, Just idxR) | idxL == idxR -> Nothing
        (Just idxL, Just idxR) -> Just $ mergeAt circuits idxL idxR

-- makeConnection, but just return the existing circuit if nothing happened
makeConnectionStop :: [Circuit] -> Connection -> [Circuit]
makeConnectionStop [] conn = [[fst conn, snd conn]]
makeConnectionStop circuits conn@(lhs, rhs) = fromMaybe circuits $ makeConnection circuits conn

-- makeConnection with retries in case they're already connected
-- forceConnection :: [Circuit] -> [Connection] -> IO [Circuit]
-- forceConnection circuits connections = do
--     let pred (xs, success) = success :: ([Circuit], Bool) -> Bool
--         attempt (xs, _) = makeConnection xs
--         maybeRes = msum $ map (makeConnection circuits) connections
--     print maybeRes
--     return $ fromMaybe [] maybeRes

solve_p1 :: String -> IO ()
solve_p1 input = do
    let xs = map parse $ lines input
    print xs
    let pairs = [(i, j) | i <- [0..length xs-1], j <- [i+1..length xs-1]]
    let sorted = sortOn (distanceOf xs) pairs
    print sorted
    let res = foldl makeConnectionStop [] $ take 1000 sorted
    print res
    let lengths = sortBy (comparing Data.Ord.Down) $ map length res
    print lengths
    let res2 = product $ take 3 lengths
    print res2
    print "Day 8 Part 1"

-----------------------------------------------------

foldUntil :: (b -> a -> b) -> (b -> Bool) -> b -> [a] -> (a, b)
foldUntil f p acc (x:xs)
    | p acc' = (x, acc')
    | otherwise = foldUntil f p acc' xs
    where
        acc' = f acc x

-- makeConnection, but just return the existing circuit if nothing happened
makeConnectionStop' :: [Connection] -> Int -> IO Connection
makeConnectionStop' conns nBoxes = do
    let pred x = length x == 1 && (length . head $ x) == nBoxes
        (conn, circuits') = foldUntil makeConnectionStop pred [] conns
    return conn

solve_p2 :: String -> IO ()
solve_p2 input = do
    let xs = map parse $ lines input
    print xs
    let pairs = [(i, j) | i <- [0..length xs-1], j <- [i+1..length xs-1]]
    let sorted = sortOn (distanceOf xs) pairs
    -- print sorted
    res <- makeConnectionStop' sorted $ length xs
    -- print res
    let x1 = x $ xs !! fst res
    let x2 = x $ xs !! snd res
    putStrLn $ show x1 ++ ", " ++ show x2 ++ " -> " ++ show (x1 * x2)
    print "Day 8 Part 2"
