module Day12 (solve_p1, solve_p2) where
import Data.List.Split (splitOn)
import Data.List (transpose)
import Data.Bits (Bits(shiftL), (.|.), (.&.))
import Data.Maybe (fromMaybe)
import Foreign (toBool)
import Control.Monad (forM, forM_)
import Data.IORef (newIORef, readIORef, modifyIORef)
import GHC.Float (int2Float)

parseShapes :: [String] -> [[Bool]]
parseShapes lines =
    let shape = tail lines
    in map (map (=='#')) shape

expandCounts :: [Int] -> [Int]
expandCounts counts =
    concatMap (\(i, c) -> replicate c i) (zip [0..] counts)

parseRegion :: [String] -> IO [((Int,Int), [Int])]
parseRegion lines = do
    let split = map (splitOn ": ") lines
        sizes = map (map read . splitOn "x" . head) split :: [[Int]]
        nums = map (map read . splitOn " " . last) split :: [[Int]]
        -- nums = map (expandCounts . map read . splitOn " " . last) split :: [[Int]]
        combined = zip sizes nums

        reorder :: ([Int], [Int]) -> ((Int,Int), [Int])
        reorder ([w,h], x) = ((w,h), x)
    return $ map reorder combined

-- 4 rotations each, flipped and not flipped -> 8 variants
-- reverse: toggles (^,v) and (L,R)
-- transpose: toggles (^,<) and (v,>) and (L,R)
shapeVariants :: [[Bool]] -> [[[Bool]]]
shapeVariants shape =                -- ^L x
    let rot180flip = reverse shape   -- vR x
        lflip = transpose shape      -- <R x
        l = reverse lflip            -- <L x
        r = transpose rot180flip     -- >L x
        rflip = reverse r            -- >R x
        flip = transpose l           -- ^R x
        rot180 = reverse flip        -- vL
    in [shape, l, rot180, r, flip, lflip, rot180flip, rflip]

-- Embed the shape in a region of the provided width. The return integer
-- assumes the shape is at the (0,0) position of the region. To move it around:
-- Move right: rShift by 1
-- Move down: rShift by region width
encodeShape :: Int -> [[Bool]] -> Int
encodeShape width shape =
    let indices = [[(i,j) | j <- [0..length $ head shape]] | i <- [0..length shape]]
        onidxs = concat $ zipWith (\rowIndices rowShape -> [idx | (idx, on) <- zip rowIndices rowShape, on]) indices shape
    in foldl doEncode 0 onidxs
    where
        doEncode :: Int -> (Int, Int) -> Int
        doEncode acc (y, x) =
            let idx = y * width + x
                flagBit = 1 `shiftL` idx
            in acc .|. flagBit

canPlaceShape :: Int -> Int -> Bool
canPlaceShape placed shape = placed .&. shape > 0

shiftShape :: Int -> Int -> (Int, Int) -> Int
shiftShape shape w (y, x) = shape `shiftL` (x + w * y)

mapUntilM :: (a -> IO b) -> (b -> Bool) -> [a] -> IO (Maybe (a, b))
mapUntilM _ _ [] = return Nothing
mapUntilM f p (x:xs) = do
    x' <- f x
    let done = p x'
    if done then return $ Just (x, x') else mapUntilM f p xs

decodeShape :: (Int, Int) -> Int -> [[Bool]]
decodeShape (w,h) shape = [ [shape .&. shiftShape 1 w (i, j) > 0 | j <- [0..w-1]] | i <- [0..h-1]]

printShape :: [[Bool]] -> IO()
printShape shape = do
    let h = length shape
        w = length $ head shape
        printRow i = do
            forM_ [0..w-1] (printElem i)
            putStrLn ""
        printElem i j = putStr $ if shape !! i !! j then "#" else "."
    forM_ [0..h-1] printRow

-- placeShapesImpl :: (Int, Int) -> [[Int]] -> Int -> [Int] -> IO Bool
-- placeShapesImpl :: (Int, Int) -> [[Int]] -> ((Int, Int) -> [[Int]] -> Int -> [Int] -> IO Bool) -> Int -> [Int] -> IO Bool
placeShapesImpl :: (Int, Int) -> [[Int]] -> (Int -> [Int] -> IO Bool) -> Int -> [Int] -> IO Bool
placeShapesImpl bounds _ self placed [] = do
    print $ "Found a placement for " ++ show bounds ++ " region!"
    -- printShape $ decodeShape bounds placed
    return True
placeShapesImpl bounds@(w, h) shapes self placed toPlace@(placeIdx: rest) = do
    putStrLn $ "Placing shapes onto " ++ show bounds ++ " region " ++ show placed ++ ", with " ++ show (length toPlace) ++ " placements left"
    let variants = shapes !! placeIdx
        xShift = w - 3 -- IMPORTANT: Assuming the width of each shape is 3. That's how it is in the input file.
        yShift = h - 3 -- IMPORTANT: Same assumption here.
        shiftIdxs = [(j, i) | i <- [0..xShift], j <- [0..yShift]]
    print shiftIdxs
    res <- mapUntilM (\shape -> do
            shapeRes <- mapUntilM (placeAt shape) id shiftIdxs
            print $ "Placed shape: " ++ show shape ++ ": " ++ show shapeRes
            return $ (snd . fromMaybe ((0,0), False)) shapeRes
        ) id variants
    case res of
        Nothing -> return False
        Just x -> return $ snd x
    where
        placeAt :: Int -> (Int, Int) -> IO Bool
        placeAt shape idxs@(y, x) = do
            putStrLn $ "Placing shape " ++ show shape ++ " at " ++ show idxs
            let shifted = shiftShape shape w idxs
            if shifted .&. placed > 0  -- shape overlaps a previous one
            then do
                print "Overlapping"
                -- print "Placed:"
                -- printShape $ decodeShape bounds placed
                -- print "Shape:"
                -- printShape $ decodeShape bounds shifted
                return False
            else do
                let newPlaced = shifted .|. placed
                print "Adding shape to board"
                -- print "Placed:"
                -- printShape $ decodeShape bounds placed
                -- print "Shape:"
                -- printShape $ decodeShape bounds shifted
                self newPlaced rest

-- | Memoizes a unary function
memoize :: Eq a => ((a -> IO b) -> a -> IO b) -> IO (a -> IO b)
memoize f = do
    cacheRef <- newIORef []  -- association list cache
    let fMemo x = do
            cache <- readIORef cacheRef
            case lookup x cache of
                Just y  -> return y
                Nothing -> do
                    y <- f fMemo x   -- <-- recursive calls go through fMemo
                    modifyIORef cacheRef ((x, y) :)
                    return y
    return fMemo

memoize2 :: (Eq a, Eq b) => ((a -> b -> IO c) -> a -> b -> IO c) -> IO (a -> b -> IO c)
memoize2 f = do
    let f' self (a,b) = f (curry self) a b
    f'' <- memoize f'
    return (curry f'')

placeShapes bounds shapes = placeShapesImpl bounds shapes (placeShapes bounds shapes)

findShape :: [[[[Bool]]]] -> ((Int, Int), [Int]) -> IO Bool
findShape shapes (bounds@(w, h), toPlace) = do
    putStrLn $ "Region: " ++ show (w, h)
    let encodedShapes = map (map (encodeShape w)) shapes
    print encodedShapes
    -- placeShapes bounds encodedShapes 0 toPlace
    placeShapesMemo <- memoize2 (placeShapesImpl bounds encodedShapes)
    placeShapesMemo 0 toPlace

solve_p1 :: String -> IO ()
solve_p1 input = do
    let raw = lines input
        separated = splitOn [""] raw
        shapes = map parseShapes (init separated)
        volumes = map (length . concatMap (filter id)) shapes
    regions <- parseRegion (last separated)
    print "Baseline region list:"
    print regions
    -- Step 1: Whittle out regions that don't have enough volume to hold all of the shapes themselves
    let minVolume = map ((\counts -> foldl (\acc (count, v) -> acc + count * v) 0 (zip counts volumes)) . snd) regions
        regionVolume = map (uncurry (*) . fst) regions
        bad = zipWith (>) minVolume regionVolume
        remaining = map fst $ filter (not . snd) (zip regions bad)
    print "After removing too-small-regions:"
    print remaining
    print $ length remaining
    -- Step 2: Short-circuit (pass) regions that can fit all the shapes without overlapping
    let totalShapes = map (sum . snd) remaining
        w = zipWith min totalShapes $ map (flip div 3 . fst . fst) remaining
    let h = zipWith (\ width total -> (total + width - 1) `div` width) w totalShapes
        maxDims = zip w h
        good = zipWith (\(sw, sh) (rw, rh) -> sw * 3 <= rw && sh * 3 <= rh) maxDims (map fst remaining)
        left = map fst $ filter (not . snd) (zip remaining good)
    print $ "After approving " ++ show (length remaining - length left) ++ " regions:"
    print totalShapes
    print maxDims
    print good
    print left
    print $ length left
    -- let variants = map shapeVariants shapes  -- from out to in: (shape, variant, y, x)
    -- res <- mapM (findShape variants) regions
    -- print res
    print "Day 12 Part 1"

-----------------------------------------------------

solve_p2 :: String -> IO ()
solve_p2 input = print "Day 12 Part 2"
