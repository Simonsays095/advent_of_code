module Main where

import System.Environment (getArgs)
import Data.Maybe (fromMaybe)

import Common (runDay)

import qualified Day01
import qualified Day02
import qualified Day03
import qualified Day04
import qualified Day05
import qualified Day06
import qualified Day07
import qualified Day08
import qualified Day09
import qualified Day10
import qualified Day11
import qualified Day12

data Options = Options {
    day :: Int,
    part :: Int,
    suffix :: Maybe String,
    iters :: Int
} deriving Show

defaultOptions :: Options
defaultOptions = Options {
    day = 1,
    part = 1,
    suffix = Nothing,
    iters = 1
}

parseArgs :: [String] -> Options -> IO Options
parseArgs [] opts = do return opts
parseArgs ("--part" : n : rest) opts = do parseArgs rest opts {part = read n}
parseArgs ("--suffix" : suffix : rest) opts = do parseArgs rest opts {suffix = Just suffix}
parseArgs ("-n" : iters : rest) opts = do parseArgs rest opts {iters = read iters}
parseArgs (day : rest) opts = do parseArgs rest opts {day = read day}

getSolveFunc :: Int -> Int -> (String -> IO())
getSolveFunc day part = do
    case (day, part) of
        (1, 1)  -> Day01.solve_p1
        (1, 2)  -> Day01.solve_p2
        (2, 1)  -> Day02.solve_p1
        (2, 2)  -> Day02.solve_p2
        (3, 1)  -> Day03.solve_p1
        (3, 2)  -> Day03.solve_p2
        (4, 1)  -> Day04.solve_p1
        (4, 2)  -> Day04.solve_p2
        (5, 1)  -> Day05.solve_p1
        (5, 2)  -> Day05.solve_p2
        (6, 1)  -> Day06.solve_p1
        (6, 2)  -> Day06.solve_p2
        (7, 1)  -> Day07.solve_p1
        (7, 2)  -> Day07.solve_p2
        (8, 1)  -> Day08.solve_p1
        (8, 2)  -> Day08.solve_p2
        (9, 1)  -> Day09.solve_p1
        (9, 2)  -> Day09.solve_p2
        (10, 1) -> Day10.solve_p1
        (10, 2) -> Day10.solve_p2
        (11, 1) -> Day11.solve_p1
        (11, 2) -> Day11.solve_p2
        (12, 1) -> Day12.solve_p1
        (12, 2) -> Day12.solve_p2
        _       -> error $ "Invalid day/part: " ++ show day ++ "/" ++ show part

main :: IO ()
main = do
    args <- getArgs
    options <- parseArgs args defaultOptions
    let Options {
        day = dayVal,
        part = partVal,
        iters = itersVal,
        suffix = suffixVal
    } = options
    let actualSuffix = fromMaybe "" suffixVal
        func = getSolveFunc dayVal partVal
    runDay dayVal itersVal actualSuffix func
