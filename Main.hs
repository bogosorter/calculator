import System.IO (hFlush, stdout)
import Calculator.Expression
import Calculator.Parser

main :: IO()
main = repl

repl :: IO()
repl = do
    putStr "> "
    hFlush stdout
    input <- getLine
    if input == "quit" || input == "q" then return ()
    else do
        print (simplify (parse input))
        repl
