module Calculator.Parser where

import Data.Char (isDigit)
import Calculator.Expression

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
