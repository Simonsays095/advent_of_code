module Common (runDay, readInput) where

import System.Environment (getArgs)
import System.CPUTime (getCPUTime)
import Control.Monad (replicateM)
import Text.Printf (printf)

-- Read input file for a given day.
readInput :: Int -> String -> IO String
readInput day suffix = readFile $ "inputs/day" ++ pad day ++ suffix ++ ".txt"
  where
    pad n =
        let s = show n
        in if length s == 1 then '0':s else s

-- Benchmarks the given IO function
benchmarkIO :: Int -> IO a -> IO a
benchmarkIO n action
    | n <= 0    = error "Number of iterations must be positive"
    | otherwise = do
        start <- getCPUTime
        results <- replicateM n action
        end <- getCPUTime
        let diff :: Double
            diff = fromIntegral (end - start) / 1e12  -- convert picoseconds to seconds
            avg  = diff / fromIntegral n
        printf "Total execution time: %0.6f sec\n" diff
        printf "Average per iteration: %0.6f sec\n" avg
        return (last results)
  
-- Runs a day, managing the input for you.
runDay :: Int -> Int -> String -> (String -> IO ()) -> IO ()
runDay day iters suffix solver = do
    input <- readInput day suffix
    benchmarkIO iters $ solver input