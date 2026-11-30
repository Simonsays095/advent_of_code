module Day03 (solve_p1, solve_p2) where
import Data.Foldable (foldlM)
import Data.Char (digitToInt)

removeUntil :: Eq a => a -> [a] -> [a]
removeUntil _ [] = []
removeUntil x (y:ys)
    | x == y    = ys
    | otherwise = removeUntil x ys

solve_p1 :: String -> IO ()
solve_p1 input = do
    print "Day 3 Part 1"
    let banks = map (map digitToInt) (lines input) :: [[Int]]
    print banks
    let initial = map init banks
    print initial
    let tens = map maximum initial
    let final = zipWith removeUntil tens banks
    print final

    let ones = map maximum final
    let jolts = zipWith (\ x y -> 10 * x + y) tens ones
    print jolts
    print $ sum jolts

-----------------------------------------------------

getDigit :: ([Int], Int) -> Int -> IO ([Int], Int)
getDigit (bank, score) shift = do
    -- For this iteration only: ignore last shift elements (we need to leave room for the rest of the number)
    let valid = take (length bank - shift) bank
    -- Get largest digit
    let max = maximum valid
    -- Accumulate score
    let newScore = score + max * 10 ^ shift
    let newBank = removeUntil max bank
    return (newBank, newScore)

solve_p2 :: String -> IO ()
solve_p2 input = do
    let banks = map (map digitToInt) (lines input) :: [[Int]]
    -- print banks
    let shift = [11,10..0] :: [Int]
    -- print shift
    -- full bank, shift=11
    -- tail of bank, shift=10
    -- tail' of bank, shift=9
    jolts <- mapM (\bank -> foldlM getDigit (bank,0) shift) banks
    print $ sum $ map snd jolts
    print "Day 3 Part 2"
