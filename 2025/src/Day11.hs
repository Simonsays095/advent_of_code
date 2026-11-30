module Day11 (solve_p1, solve_p2) where
import Data.List.Split (splitOn)
import Data.Maybe (fromMaybe)
import Data.IORef (newIORef, readIORef, modifyIORef)
import Control.Monad (join, when)

parse :: String -> (String, [String])
parse line =
    case splitOn ": " line of
        [base, rest] -> (base, splitOn " " rest)
        _ -> error "Invalid parse"

traversePaths :: [(String, [String])] -> [String] -> String -> String -> [[String]]
traversePaths paths prevPath start end
  | start == end = [end : prevPath]
  | start `elem` prevPath = [] -- abandon, we've hit a loop
  | otherwise = case lookup start paths of
        Just x -> concatMap (\next -> traversePaths paths (start : prevPath) next end) x
        Nothing -> [] -- dead end

solve_p1 :: String -> IO ()
solve_p1 input = do
    let parsed = map parse $ lines input
    let paths = traversePaths parsed [] "you" "out"
    print paths
    print $ length paths
    print "Day 11 Part 1"

-----------------------------------------------------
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

countPathsImpl :: [(String, [String])] -> (String -> String -> IO Int) -> String -> String -> IO Int
countPathsImpl paths self start end
  | start == end = return 1
  | otherwise = case lookup start paths of
        Just x -> do
            vals <- mapM (`self` end) x
            return $ sum vals
        Nothing -> return 0 -- dead end

countPaths :: [(String, [String])] -> String -> String -> IO Int
countPaths paths = countPathsImpl paths (countPaths paths)

solve_p2 :: String -> IO ()
solve_p2 input = do
    let parsed = map parse $ lines input
    countPathsMemo <- memoize2 (countPathsImpl parsed)
    -- two sets of paths:
    -- 1. svr -> dac -> fft -> out
    -- 2. svr -> fft -> dac -> out
    svrTOdac <- countPathsMemo "svr" "dac"
    dacTOfft <- countPathsMemo "dac" "fft"
    fftTOout <- countPathsMemo "fft" "out"

    svrTOfft <- countPathsMemo "svr" "fft"
    fftTOdac <- countPathsMemo "fft" "dac"
    dacTOout <- countPathsMemo "dac" "out"

    let svrTOfftTOdacTOout = svrTOfft * fftTOdac * dacTOout
    let svrTOdacTOfftTOout = svrTOdac * dacTOfft * fftTOout
    putStrLn $ show svrTOdac ++ "*" ++ show dacTOfft ++ "*" ++ show fftTOout
    putStrLn $ show svrTOfft ++ "*" ++ show fftTOdac ++ "*" ++ show dacTOout
    print $ svrTOfftTOdacTOout + svrTOdacTOfftTOout

    print "Day 11 Part 2"
