module Calculator.Expression where

data Expression
    = Atom Integer
    | Add Expression Expression
    | Subtract Expression Expression
    | Multiply Expression Expression
    | Divide Expression Expression

evaluate :: Expression -> Double
evaluate (Atom value) = fromInteger value
evaluate (Add left right) = evaluate left + evaluate right
evaluate (Subtract left right) = evaluate left - evaluate right
evaluate (Multiply left right) = evaluate left * evaluate right
evaluate (Divide left right) = evaluate left / evaluate right

simplify :: Expression -> Expression
simplify (Add left right) = case (simplify left, simplify right) of
    (Atom l, Atom r) -> Atom (l + r)
    (l, r) -> Add l r
simplify (Subtract left right) = case (simplify left, simplify right) of
    (Atom l, Atom r) -> Atom (l - r)
    (l, r) -> Subtract l r
simplify (Multiply left right) = case (simplify left, simplify right) of
    (Atom l, Atom r) -> Atom (l * r)
    (l, r) -> Multiply l r
simplify (Divide left right) = case (simplify left, simplify right) of
    (Atom l, Atom r) | l `mod` r == 0 -> Atom (l `div` r)
    (l, r) -> Divide l r
simplify expression = expression

instance Show Expression where
    show = showWithPrecedence 0

precedence :: Expression -> Int
precedence (Atom _) = 3
precedence (Add _ _) = 1
precedence (Subtract _ _) = 1
precedence (Multiply _ _) = 2
precedence (Divide _ _) = 2

showWithPrecedence :: Int -> Expression -> String
showWithPrecedence _ (Atom value) = show value
showWithPrecedence callerPrecedence expression@(Add left right) = showBinary '+' callerPrecedence (precedence expression) left right
showWithPrecedence callerPrecedence expression@(Subtract left right) = showBinary '-' callerPrecedence (precedence expression) left right
showWithPrecedence callerPrecedence expression@(Multiply left right) = showBinary '*' callerPrecedence (precedence expression) left right
showWithPrecedence callerPrecedence expression@(Divide left right) = showBinary '/' callerPrecedence (precedence expression) left right

-- parentheses are added to the expression if it has lower precedence than the callerPrecedence
showBinary :: Char -> Int -> Int -> Expression -> Expression -> String
showBinary operator callerPrecedence expressionPrecedence left right
    | callerPrecedence <= expressionPrecedence = showWithPrecedence expressionPrecedence left ++ ' ' : operator : ' ' : showWithPrecedence expressionPrecedence right
    | otherwise = '(' : showWithPrecedence expressionPrecedence left ++ ' ' : operator : ' ' : showWithPrecedence expressionPrecedence right ++ ")"
