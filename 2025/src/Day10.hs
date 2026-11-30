module Day10 (solve_p1, solve_p2) where
import Data.List.Split (splitOn)
import qualified Control.Monad
import Control.Monad (join, foldM, unless)
import Data.Foldable (find)
import Data.List (findIndex, transpose)
import GHC.Base (maxInt)
import Data.Ratio (denominator, numerator)

data Machine = Machine {
    indicator :: [Bool],
    schematics :: [[Int]],
    joltage :: [Int]
} deriving Show

defaultMachine = Machine {
    indicator = [],
    schematics = [],
    joltage = []
}

parseIndicator :: String -> [Bool]
parseIndicator = map (/= '.')

parseList :: String -> [Int]
parseList word = map read $ splitOn "," word

parse :: Machine -> [String] -> Machine
parse acc [] = acc
parse acc (word:rest) =
    case word of
        '[':end -> parse acc {indicator = parseIndicator $ init end} rest
        '(':end -> parse acc {schematics = parseList (init end) : schematics acc} rest
        '{':end -> parse acc {joltage = parseList (init end)} rest

combinations :: Int -> [[Bool]]
combinations n = Control.Monad.replicateM n [False, True]

simulate :: [[Int]] -> [Bool] -> Int -> [Bool]
simulate schematics acc idx =
    let button = schematics !! idx
    in foldl (\x n -> take n x ++ [not (x !! n)] ++ drop (n+1) x) acc button

getPresses :: Machine -> IO [[Int]]
getPresses machine = do
    -- print "----"
    let n = length $ indicator machine
        nButtons = length $ schematics machine
        pressOptions = combinations nButtons
        press = map (\x -> map snd . filter fst $ zip x [0..nButtons] ) pressOptions
        result = map (foldl (simulate (schematics machine)) (replicate n False)) press
        want = indicator machine
        final = [x | (x,b) <- zip press result, b == want]
    -- print pressOptions
    -- print press
    -- print result
    return final

solve_p1 :: String -> IO ()
solve_p1 input = do
    let xs = map (parse defaultMachine . splitOn " ") (lines input)
    -- print xs
    presses <- mapM getPresses xs
    let best = map (minimum . map length) presses
    print best
    print $ sum best
    print "Day 10 Part 1"

-----------------------------------------------------

-- Linear programming attempt (simplex method):
-- https://en.wikipedia.org/wiki/Simplex_algorithm
-- https://math.libretexts.org/Bookshelves/Applied_Mathematics/Applied_Finite_Mathematics_(Sekhon_and_Bloom)/04%3A_Linear_Programming_The_Simplex_Method/4.02%3A_Maximization_By_The_Simplex_Method

data Constraint = forall a. Fractional a => Constraint ([a],a)

simplifyRREF :: [[Rational]] -> IO [[Rational]]
simplifyRREF mat = do
    reduced <- foldM doReduce mat [0..length mat-1]
    return $ filter (any (/=0)) reduced
    where doReduce :: [[Rational]] -> Int -> IO [[Rational]]
          doReduce acc idx = do
            let row = acc !! idx
            case findIndex (/=0) row of
                Nothing -> return acc
                Just colIdx -> rowReduce acc idx colIdx

printMatrix :: [[Rational]] -> Bool -> IO()
printMatrix matrix doBar = do
    let rows = map (\row ->
            foldl (\str idx -> do
                let val = row !! idx
                    denom = denominator val
                    numer = numerator val
                    valStr = if denom > 1 then show numer ++ "/" ++ show denom else show numer
                (str ++ if idx == length row - 1 && doBar then "| "else " ") ++ valStr
                ) "" [0..(length row - 1)]
            ) matrix
    mapM_ putStrLn rows

-- swapping the objective row to the end for similarity to tableaus above
printTableau :: [[Rational]] -> IO ()
printTableau tableau@(z:conds) = printMatrix (conds ++ [z]) True

rowEliminate :: [Rational] -> [Rational] -> Int -> IO [Rational]
rowEliminate toEliminate fixedRow col
    | toEliminate !! col == 0 = return toEliminate
    | otherwise = do
    let multiple = (toEliminate !! col) / (fixedRow !! col)
    let res = zipWith (\ baseElem rowElem -> baseElem - rowElem * multiple) toEliminate fixedRow
    return res

rowReduce :: [[Rational]] -> Int -> Int -> IO [[Rational]]
rowReduce table rowIdx colIdx = do
    let row = table !! rowIdx
        -- 1. Make the row's leading value == 1
        pivotVal = row !! colIdx
    let newRow = map (/ pivotVal) row
        -- 2. Add/subtract multiples to remove other rows
    newTable <- mapM (\rowIdx -> if rowIdx == rowIdx then return row else rowEliminate (table !! rowIdx) row colIdx ) [0..length table-1]
    return $ take rowIdx newTable ++ [newRow] ++ drop (rowIdx+1) newTable

isBasic :: [Rational] -> [Rational] -> Bool
isBasic bs col = do
    let goodCoeffs = length (filter (/=0) col) == 1
        goodBs = case findIndex (/=0) col of
            Nothing -> True
            Just idx -> bs !! idx >= 0 && col !! idx == 1
    goodCoeffs && goodBs

doSimplexMethod :: [[Rational]] -> Int -> IO [[Rational]]
doSimplexMethod tableau@(z:conds) nArtificial = do
    print "Simplex on:"
    printTableau tableau
    -- Preprocess: normalize the objective (ie row eliminate all
    -- basic variables from objective).
    let numVars = length z - 1
        c = init $ transpose conds
        bs = last $ transpose conds
    normZ <- foldM (\obj idx -> do
        if not $ isBasic bs (c !! idx) then return obj else do
            case findIndex (/=0) (c !! idx) of
                Nothing -> error "Basic variable is entirely zero?"
                Just rowIdx -> rowEliminate obj (conds !! rowIdx) idx) z [0..numVars-1]
    let normTableau = normZ:conds
    simplexStep normTableau

simplexStep :: [[Rational]] -> IO [[Rational]]
simplexStep tableau@(z:conds) = do
    let out = extractSimplexResults tableau
    good <- checkResults out tableau
    unless good $ error "Simplex step breaks the system of equations!"
    case findIndex (<0) z of
        Nothing -> return tableau -- We're done!
        Just x | x == length z - 1 -> return tableau -- We're done!
        Just pivotCol -> do
            let b = map last conds
                col = transpose conds !! pivotCol
                quotients = zipWith (\cVal bVal -> if cVal <= 0 then 1e10 else bVal / cVal) col b
                pivotRow = snd $ foldl (\old@(lowest, lowIdx) new@(val, idx) -> if val < lowest then new else old) (1e10, 0) (zip quotients [0..])
            res <- rowReduce tableau (pivotRow+1) pivotCol -- +1 to pivotRow since we're including the head (objective) row
            simplexStep res

extractSimplexResults :: [[Rational]] -> SimplexResult
extractSimplexResults tableau@(z:conds) = do
    let objective = - last z
    if objective < 0 then Infeasible else do
        let bs = map last conds
            c = init $ transpose conds
            zeros :: [Rational]
            zeros = replicate (length c) 0
            basis = foldl (\acc colIdx -> do
                let col = c !! colIdx
                if not $ isBasic bs col then acc else
                    case findIndex (/=0) col of
                        Nothing -> error "Basic variable with all zeros"
                        Just rowIdx -> take colIdx acc ++ [bs !! rowIdx] ++ drop (colIdx+1) acc
                    ) zeros [0..length c-1]
        Solvable (objective, basis)

data SimplexResult = Solvable (Rational,[Rational]) | Infeasible deriving Show

checkResults :: SimplexResult -> [[Rational]] -> IO Bool
checkResults (Solvable res@(obj, basis)) tableau@(z:conds) = do
    let cs = map init conds
        bs = map last conds
    return $ foldl (\good (row, bVal) -> do
        let dot = foldl (\acc (rElem, basisElem) -> acc + rElem * basisElem) 0 (zip row basis)
            equal = dot == bVal
        good && equal
        ) True (zip cs bs)

doSimplexMethod2Phase :: [[Rational]] -> [Rational] -> IO SimplexResult
doSimplexMethod2Phase cTableau objective = do
    -- Step 0: Eliminate linearly-dependent rows of c and make b entries positive
    condsRREF <- simplifyRREF cTableau
    let conds = map (\row -> if last row >= 0 then row else map negate row) condsRREF
        vars = init $ transpose conds
        bs = last $ transpose conds
    -- Phase 1: Create artificial variables, Phase I objective, and initial tableau - then solve
    let numConds = length conds
    let artificial = foldl (\acc col -> if (not . isBasic bs) col then acc else
            case findIndex (/=0) col of
                Nothing -> error "basic variable with all zeros"
                Just idx -> replaceIdx acc idx False
            ) (replicate numConds True) ((init . transpose) conds) :: [Bool]
        numArtificials = length $ filter id artificial
        reducedAs = foldl (\acc idx -> if artificial !! idx then zipWith (:) (replaceIdx (replicate numConds 0) idx 1) acc else acc) [[] | _ <- [1..numConds]] [0..length artificial - 1]
        augmentedConds = zipWith (++) reducedAs conds
        phaseIObjective = [if idx <= numArtificials then 1 else 0 | idx <- [1..length $ head augmentedConds]]
        initialTableau = phaseIObjective : augmentedConds
    phaseIRes@(phaseIZ: phaseIConds) <- doSimplexMethod initialTableau numConds
    let phaseIBs = map last phaseIConds
        phaseICs = map init phaseIConds
    let anyArtificialBasic = foldl (\yes col -> yes || isBasic phaseIBs col) False (take numArtificials $ transpose phaseICs)
    if anyArtificialBasic then return Infeasible else do
        case extractSimplexResults phaseIRes of
            Infeasible -> return Infeasible -- No error here, tableaus can be infeasible
            Solvable (phaseIObj, phaseIBasis) -> do
                -- Phase 2: Remove artificial variables and reset the objective - then solve
                let phaseIITableau = objective : map (drop numArtificials) (drop 1 phaseIRes)
                phaseIIRes <- doSimplexMethod phaseIITableau 0
                case extractSimplexResults phaseIIRes of
                    Infeasible -> error "Tableau became infeasible during phase II simplex"
                    Solvable (obj, basis) -> return $ extractSimplexResults phaseIIRes

replaceIdx :: [a] -> Int -> a -> [a]
replaceIdx xs idx val = take idx xs ++ [val] ++ drop (idx+1) xs

best :: SimplexResult -> SimplexResult -> IO SimplexResult
best lhs rhs = do
    case (lhs, rhs) of
        (Infeasible, x) -> return x
        (x, Infeasible) -> return x
        (Solvable(lval, _), Solvable(rval, _)) -> if lval < rval then return lhs else return rhs

branchAndBound :: [[Rational]] -> [Rational] -> IO SimplexResult
branchAndBound cTableau objective = do
    result <- doSimplexMethod2Phase cTableau objective
    maybeBranch result
    where
        maybeBranch :: SimplexResult -> IO SimplexResult
        maybeBranch Infeasible = do
            return Infeasible
        maybeBranch res@(Solvable (obj, basis)) = do
            case findIndex (\coord -> denominator coord > 1) basis of
                Nothing -> return res -- no fractions. This is a good solution!
                Just fracIdx -> do
                    let nVariables = length (head cTableau)
                        lowSide = toRational $ floor (basis !! fracIdx)
                        lowVals = [(fracIdx, 1), (nVariables-1, 1), (nVariables, lowSide)]
                        lowCond = foldl (\acc (idx, val) -> replaceIdx acc idx val) (replicate nVariables 0) lowVals
                        highSide = toRational $ ceiling (basis !! fracIdx)
                        highVals = [(fracIdx, 1), (nVariables-1, -1), (nVariables, highSide)]
                        highCond = foldl (\acc (idx, val) -> replaceIdx acc idx val) (replicate nVariables 0) highVals
                        augmentedTableau = map (\row -> init row ++ [0, last row]) cTableau -- add one slack/excess variable
                        lowTableau = lowCond : augmentedTableau
                        highTableau = highCond : augmentedTableau
                        newObjective = init objective ++ [0, last objective]
                    lowRes <- branchAndBound lowTableau newObjective
                    highRes <- branchAndBound highTableau newObjective
                    best lowRes highRes

optimizeMachine :: Machine -> IO SimplexResult
optimizeMachine machine = do
    let bs = map toRational (joltage machine)
        nIndicators = length bs
        cs = map fillRow [0..nIndicators-1]
        conds = zipWith (\ c b -> c ++ [b]) cs bs
    print machine
    let objective = [1 | idx <- [1..length (head conds) - 1]] ++ [0]
    branchAndBound conds objective
    where
        buttons = reverse $ schematics machine -- unreverse after reading
        fillRow :: Int -> [Rational]
        fillRow idx = map (\button -> if idx `elem` button then 1 else 0) buttons

solve_p2 :: String -> IO ()
solve_p2 input = do
    let xs = map (parse defaultMachine . splitOn " ") (lines input)
    res <- mapM optimizeMachine xs
    let objs = map (\result -> case result of
            Infeasible -> error "Infeasible solution found"
            (Solvable (obj, _)) -> obj ) res
    print objs
    print $ sum objs
    print "Day 10 Part 2"
