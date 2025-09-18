import Data.Char (isDigit)

-- Math Expressions

data Expression
    = Atom Integer
    | Add Expression Expression
    | Subtract Expression Expression
    | Multiply Expression Expression
    | Divide Expression Expression

instance Show Expression where
    show (Atom value) = show value
    show (Add left right) = "(" ++ show left ++ ") + (" ++ show right ++ ")"
    show (Subtract left right) = "(" ++ show left ++ ") - (" ++ show right ++ ")"
    show (Multiply left right) = "(" ++ show left ++ ") * (" ++ show right ++ ")"
    show (Divide left right) = "(" ++ show left ++ ") / (" ++ show right ++ ")"

evaluate :: Expression -> Double
evaluate (Atom value) = fromInteger value
evaluate (Add left right) = evaluate left + evaluate right
evaluate (Subtract left right) = evaluate left - evaluate right
evaluate (Multiply left right) = evaluate left * evaluate right
evaluate (Divide left right) = evaluate left / evaluate right

simplify :: Expression -> Expression
simplify (Add (Atom a) (Atom b)) = Atom (a + b)
simplify (Subtract (Atom a) (Atom b)) = Atom (a - b)
simplify (Multiply (Atom a) (Atom b)) = Atom (a * b)
simplify (Divide (Atom a) (Atom b)) | a `mod` b == 0 = Atom (a `div` b)
simplify expression = expression

-- Expression parsing

data Token
    = Literal Integer
    | LeftParenthesis
    | RightParenthesis
    | Plus
    | Minus
    | Star
    | Slash
    | EOL
    deriving (Show, Eq)

tokenize :: String -> [Token]
tokenize "" = [EOL]
tokenize ('(':rest) = LeftParenthesis : tokenize rest
tokenize (')':rest) = RightParenthesis : tokenize rest
tokenize ('+':rest) = Plus : tokenize rest
tokenize ('-':rest) = Minus : tokenize rest
tokenize ('*':rest) = Star : tokenize rest
tokenize ('/':rest) = Slash : tokenize rest
tokenize s@(c:rest) | isDigit c = Literal (read digits) : tokenize remaining
    where (digits, remaining) = span isDigit s
tokenize (_:rest) = tokenize rest -- ignore invalid characters

parse :: String -> Expression
parse input = expression
    where (_, expression) = parseExpression (tokenize input)

parseExpression :: [Token] -> ([Token], Expression)
parseExpression = parseTerm

parseTerm :: [Token] -> ([Token], Expression)
parseTerm tokens
    | middle == Plus = (remainingTokens, Add left right)
    | middle == Minus = (remainingTokens, Subtract left right)
    | otherwise = (middle:rightTokens, left)
    where (middle:rightTokens, left) = parseFactor tokens
          (remainingTokens, right) = parseTerm rightTokens

parseFactor :: [Token] -> ([Token], Expression)
parseFactor tokens
    | middle == Star = (remainingTokens, Multiply left right)
    | middle == Slash = (remainingTokens, Divide left right)
    | otherwise = (middle:rightTokens, left)
    where (middle:rightTokens, left) = parseUnary tokens
          (remainingTokens, right) = parseFactor rightTokens

parseUnary :: [Token] -> ([Token], Expression)
parseUnary (Minus:tokens) = (tokens', Subtract (Atom 0) expression)
    where (tokens', expression) = parsePrimary tokens
parseUnary tokens = parsePrimary tokens

parsePrimary :: [Token] -> ([Token], Expression)
parsePrimary ((Literal value):tokens) = (tokens, Atom value)
parsePrimary (LeftParenthesis:tokens) = (tokens', expression)
    where (RightParenthesis:tokens', expression) = parseExpression tokens
