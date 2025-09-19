module Calculator.Expression where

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
