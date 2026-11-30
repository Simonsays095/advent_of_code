module Day01 (solve_p1, solve_p2) where

rotate :: Integral a => (Char, a) -> a -> a
rotate move pos =
    let (dir, dist) = move
    in
        case dir of
            'L' -> (pos - dist) `mod` 100
            'R' -> (pos + dist) `mod` 100

turn :: (Show a, Integral a) => [(Char, a)] -> a -> a -> IO (a, a)
turn [] pos count = return (pos, count)
turn moves pos count = do
    let (move : rest) = moves
    putStrLn $ "Turn: " ++ show move ++ " from " ++ show pos
    let newPos = rotate move pos
    let newCount = if newPos == 0 then count + 1 else count
    turn rest newPos newCount

solve_p1 :: String -> IO ()
solve_p1 input = do
    let ls = lines input
    let turns = map (\x -> (head x, read (drop 1 x) :: Int)) ls
    putStrLn $ "Input:\n" ++ unlines ls
    putStrLn $ "Turns:\n" ++ show turns

    let pos = 50
    -- for (dir, dist) in turns
    (final, count) <- turn turns pos 0
    putStrLn $ "Final:" ++ show final ++ ", count " ++ show count

--------------------------------------------------------------------------------



processRotate :: (Show b, Integral b) => b -> b -> IO (b, b)
processRotate oldPos newPos = do
    -- putStrLn $ show oldPos ++ "->" ++ show newPos
    -- small ...... big
    -- We want to count the "0s" between small and big
    -- If we shift up by a multiple of the period, the number of zeros does not change
    -- small + shift ........ big + shift
    -- Then the number of "0s" is just (big+shift) `mod` 100 (after a few edge cases)
    let small = min oldPos newPos
        big = max oldPos newPos
        shift = (small `mod` 100) - small
        newbig = big + shift
        num_rotations = newbig `div` 100
        lzero_add = if big == 0 then -1 else 0 -- start on zero + turn left? Don't count it
        additional = if newPos `mod` 100 == 0 && oldPos > newPos then 1 else 0 -- end on zero after left turn? Count it
    -- putStrLn $ show small ++ ", " ++ show big ++ ", " ++ show num_rotations ++ ", " ++ show lzero_add ++ ", " ++ show additional

    return (newPos `mod` 100, num_rotations + additional + lzero_add)

rotate_p2 :: (Show a, Integral a) => (Char, a) -> a -> IO (a, a)
rotate_p2 (dir, dist) pos = do
    case dir of
        'L' -> processRotate pos (pos - dist)
        'R' -> processRotate pos (pos + dist)

turn_p2 :: (Show t, Integral t) => [(Char, t)] -> t -> t -> IO (t, t)
turn_p2 [] pos count = return (pos, count)
turn_p2 (move : rest) pos count = do
    (newPos, rotations) <- rotate_p2 move pos
    let newCount = count + rotations
    putStrLn $ [fst move] ++ show (snd move) ++ ": " ++ show pos ++ " -> " ++ show newPos ++ " (" ++ show rotations ++ " rotations -> " ++ show newCount ++ " total)"
    turn_p2 rest newPos newCount

solve_p2 :: String -> IO ()
solve_p2 input = do
    let ls = lines input
    let turns = map (\x -> (head x, read (tail x) :: Int)) ls
    putStrLn $ "Input:\n" ++ unlines ls
    putStrLn $ "Turns:\n" ++ show turns

    (final, count) <- turn_p2 turns 50 0
    putStrLn $ "Final:" ++ show final ++ ", count " ++ show count
