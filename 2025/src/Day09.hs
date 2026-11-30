module Day09 (solve_p1, solve_p2) where
import Data.List.Split (splitOn)
import Control.Monad (foldM, when)
import Data.List (sortOn)
import qualified Data.Ord
import qualified Data.Bifunctor

type Point = (Int, Int)
type Rectangle = (Point, Point)

toPoint :: [Int] -> Point
toPoint [x, y] = (x, y)
toPoint _ = error "Invalid point"

area :: Rectangle -> Int
area (p1, p2) =
    let x = abs (fst p1 - fst p2) + 1
        y = abs (snd p1 - snd p2) + 1
    in  x * y

solve_p1 :: String -> IO ()
solve_p1 input = do
    let xs = lines input
        tiles = map (toPoint . map read . splitOn ",") xs :: [Point]
        n = length tiles
        rects = [(tiles !! idx1, tiles !! idx2) | idx1 <- [0..n-1], idx2 <- [idx1+1..n-1]]
    print tiles
    print rects
    let areas = map area rects
    print areas
    print $ maximum areas
    print "Day 9 Part 1"

-----------------------------------------------------

-- Idea:
--  - Order rectangles by size (decreasing)
--  - Check if a box is entirely within or without the region, using edge intersections
--  - If so, use raycasting to determine if it's inside or outside (odd intersections -> inside)
--  - Done!

normalize :: Rectangle -> Rectangle
normalize (pt1, pt2) =
    (
        Data.Bifunctor.bimap (min (fst pt1)) (min (snd pt1)) pt2,
        Data.Bifunctor.bimap (max (fst pt1)) (max (snd pt1)) pt2
    )

type Edge = (Point, Point)

mapUntil :: (a -> b) -> (b -> Bool) -> [a] -> Maybe (a, b)
mapUntil _ _ [] = Nothing
mapUntil f p (x:xs)
    | p x' = Just (x, x')
    | otherwise = mapUntil f p xs
    where
        x' = f x

mapUntilM :: (a -> IO b) -> (b -> Bool) -> [a] -> IO (Maybe (a, b))
mapUntilM _ _ [] = return Nothing
mapUntilM f p (x:xs) = do
    x' <- f x
    let done = p x'
    if done then return $ Just (x, x') else mapUntilM f p xs

between :: Int -> Int -> Int -> Bool
between lower x upper = lower < x && x < upper

intersectsRect :: Rectangle -> Edge -> Bool
intersectsRect (ll, ur) (a, b)
    | fst b == fst a = between (fst ll) ex (fst ur) && snd ll < max (snd a) (snd b) && snd ur > min (snd a) (snd b)
    | otherwise = between (snd ll) ey (snd ur) && fst ll < max (fst a) (fst b) && fst ur > min (fst a) (fst b)
    where
        ex = fst b
        ey = snd b

filterBy :: [Bool] -> [a] -> [a]
filterBy preds xs = map snd . filter fst $ zip preds xs

isInternal :: [Edge] -> Int -> Rectangle -> Bool
isInternal edges rightEdge r@(ll, ur) = do
    let x = (fst ur + fst ll) `div` 2
        y = (snd ur + snd ll) `div` 2
        ray = ((x,y), (rightEdge, y)) :: Edge
        hits = length $ filter (intersectsRect ray) edges  -- ray = 1xN rectangle, teehee
    odd hits

checkRect :: [Edge] -> [Edge] -> Int -> Rectangle -> Bool
checkRect edges vedges rightEdge r =
    let bad = any (intersectsRect r) edges
    in if bad then not bad else isInternal vedges rightEdge r

solve_p2 :: String -> IO ()
solve_p2 input = do
    let xs = lines input
        tiles = map (toPoint . map read . splitOn ",") xs :: [Point]
        n = length tiles
        rects = [normalize (tiles !! idx1, tiles !! idx2) | idx1 <- [0..n-1], idx2 <- [idx1+1..n-1], idx1 /= idx2]
        -- orderedRects = sortOn (Data.Ord.Down . area) rects
    -- print $ head orderedRects
    -- print "Done sorting"
    let right = maximum $ map fst tiles
        cycle0 = cycle tiles
        cycle1 = drop 1 $ cycle tiles
        edges = take (length xs) $ zip cycle0 cycle1 :: [Edge]
        verticalEdges = filter (\(p1, p2) -> fst p1 == fst p2) edges
    -- print "Start mapUntilM"
    -- let res = mapUntil (checkRect edges verticalEdges (right+1)) id orderedRects
    -- print res
    -- print "Done mapUntilM"
    -- case res of
    --     Just x -> print $ area $ fst x
    --     Nothing -> error "Waaahhh"
    print "Starting filter"
    let noInts = filter (\r -> not $ any (intersectsRect r) edges) rects
    print $ length noInts
    print "Starting sort"
    let sorted = sortOn (Data.Ord.Down . area) noInts
    print $ length sorted
    print "Starting filter"
    let inBoxes = filter (isInternal verticalEdges right) sorted
    print $ length inBoxes
    print $ area (head inBoxes)
    print "Day 9 Part 2"
