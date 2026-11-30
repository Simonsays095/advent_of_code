module Utils (wordsWhen, splitOnDelim) where

wordsWhen :: (Char -> Bool) -> String -> [String]
wordsWhen p s = case dropWhile p s of
    "" -> []
    s' -> w : wordsWhen p s''
        where (w, s'') = break p s'

splitOnDelim :: Char -> String -> [String]
splitOnDelim delim = wordsWhen (==delim)