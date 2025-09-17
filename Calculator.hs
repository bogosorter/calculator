data Expression
    = Literal Integer
    | Add Expression Expression

instance Show Expression where
    show (Literal value) = show value
    show (Add left right) = "(" ++ show left ++ ") + (" ++ show right ++ ")"

evaluate :: Expression -> Double
evaluate (Literal value) = fromInteger value
evaluate (Add left right) = evaluate left + evaluate right

simplify :: Expression -> Expression
simplify (Add (Literal a) (Literal b)) = Literal (a + b)
simplify expression = expression
