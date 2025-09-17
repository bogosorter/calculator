import Data.Char (isDigit)

-- Math Expressions

data Expression
    = Literal Integer
    | Add Expression Expression
    | Subtract Expression Expression
    | Multiply Expression Expression
    | Divide Expression Expression

instance Show Expression where
    show (Literal value) = show value
    show (Add left right) = "(" ++ show left ++ ") + (" ++ show right ++ ")"
    show (Subtract left right) = "(" ++ show left ++ ") - (" ++ show right ++ ")"
    show (Multiply left right) = "(" ++ show left ++ ") * (" ++ show right ++ ")"
    show (Divide left right) = "(" ++ show left ++ ") / (" ++ show right ++ ")"

evaluate :: Expression -> Double
evaluate (Literal value) = fromInteger value
evaluate (Add left right) = evaluate left + evaluate right
evaluate (Subtract left right) = evaluate left - evaluate right
evaluate (Multiply left right) = evaluate left * evaluate right
evaluate (Divide left right) = evaluate left / evaluate right

simplify :: Expression -> Expression
simplify (Add (Literal a) (Literal b)) = Literal (a + b)
simplify (Subtract (Literal a) (Literal b)) = Literal (a - b)
simplify (Multiply (Literal a) (Literal b)) = Literal (a * b)
simplify (Divide (Literal a) (Literal b)) | a `mod` b == 0 = Literal (a `div` b)
simplify expression = expression

-- Expression parsing

data Token
    = Value Integer
    | LeftParenthesis
    | RightParenthesis
    | Plus
    | Minus
    | Star
    | Slash
    deriving Show

tokenize :: String -> [Token]
tokenize "" = []
tokenize ('(':rest) = LeftParenthesis : tokenize rest
tokenize (')':rest) = RightParenthesis : tokenize rest
tokenize ('+':rest) = Plus : tokenize rest
tokenize ('-':rest) = Minus : tokenize rest
tokenize ('*':rest) = Star : tokenize rest
tokenize ('/':rest) = Slash : tokenize rest
tokenize s@(c:rest) | isDigit c = Value (read digits) : tokenize remaining
    where (digits, remaining) = span isDigit s
tokenize (_:rest) = tokenize rest -- ignore invalid characters
