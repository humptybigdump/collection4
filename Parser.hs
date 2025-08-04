module Parser where

import Control.Applicative hiding (Const)
import Data.Char
import Data.List

data Expr
  = Var String
  | Const Integer
  | Add Expr Expr
  | Sub Expr Expr
  | Mult Expr Expr
  | Div Expr Expr
  | And Expr Expr
  | Or Expr Expr
  | Not Expr
  | Eq Expr Expr
  | Less Expr Expr
  deriving (Eq, Ord, Show)

data Statement
  = Declare String
  | Assign String Expr
  | Block [Statement]
  | While Expr Statement
  deriving (Eq, Ord, Show)

type Program = [Statement]

-- Public API

parseExpression :: String -> Expr
parseExpression input = expr
  where
    expr = case runParser parseExpr $ initialState tokens of
      Left Eoi -> error "Parsing failed: Expected token but end of input reached."
      Left (UnexpectedToken token pos) -> error $ "Parsing failed: Unexpected token: " ++ show token ++ "at position " ++ show pos
      Right expr -> fst expr
    tokens = parseTokens input

parseProgram :: String -> Program
parseProgram input = program
  where
    program = case runParser programParser $ initialState tokens of
      Left Eoi -> error "Parsing failed: Expected token but end of input reached."
      Left (UnexpectedToken token pos) -> error $ "Parsing failed: Unexpected token: " ++ show token ++ "at position " ++ show pos
      Right expr -> fst expr
    tokens = parseTokens input

-- Parsing Internals - Not relevant for exercise (but you can take a look if you like!) --

-- Lexer

parseTokens :: String -> [Token]
parseTokens input = case runParser lexer $ initialState input of
  Left Eoi -> error "Parsing failed: Expected token but end of input reached."
  Left (UnexpectedToken token pos) -> error $ "Parsing failed: Unexpected token: " ++ show token ++ " at position " ++ show pos
  Right tkns -> fst tkns

data Token
  = T_PLUS
  | T_MINUS
  | T_TIMES
  | T_SLASH
  | T_OR
  | T_AND
  | T_NOT
  | T_ROUND_OPEN
  | T_ROUND_CLOSE
  | T_CURLY_OPEN
  | T_CURLY_CLOSE
  | T_EQUAL
  | T_LESS
  | T_SEMICOLON
  | T_INT_DECL
  | T_INT Integer
  | T_WHILE
  | T_IDENT String
  deriving (Eq, Show)

lexer :: Parser Char [Token]
lexer = do
  _ <- many whiteSpace
  tkns <- many tokens
  eoi
  return tkns
  where
    with symbol token = lexeme $ token <$ char symbol
    tokens =
      oneOf
        [ '+' `with` T_PLUS,
          '-' `with` T_MINUS,
          '*' `with` T_TIMES,
          '/' `with` T_SLASH,
          '!' `with` T_NOT,
          '{' `with` T_CURLY_OPEN,
          '}' `with` T_CURLY_CLOSE,
          '(' `with` T_ROUND_OPEN,
          ')' `with` T_ROUND_CLOSE,
          '=' `with` T_EQUAL,
          '<' `with` T_LESS,
          ';' `with` T_SEMICOLON,
          or,
          and,
          int,
          identifier
        ]

    or = lexeme $ T_OR <$ Parser.sequence "||"
    and = lexeme $ T_AND <$ Parser.sequence "&&"
    int = lexeme $ T_INT <$> integer
    identifier =
      lexeme $
        ( \i -> case i of
            "while" -> T_WHILE
            "int" -> T_INT_DECL
            _ -> T_IDENT i
        )
          <$> ident

-- Parser

programParser :: Parser Token Program
programParser = do
  program <- manyTill parseStatement eoi
  return program

parseStatement :: Parser Token Statement
parseStatement = parseDeclare <|> parseAssignment <|> parseBlock <|> parseWhile

parseDeclare :: Parser Token Statement
parseDeclare = do
  satisfy (== T_INT_DECL)
  var <- parseIdent
  satisfy (== T_SEMICOLON)
  return $ Declare (extract var)
  where
    extract (Var var) = var

parseBlock :: Parser Token Statement
parseBlock = Block <$> delimitedBy curlyOpen curlyClose (many parseStatement)
  where
    curlyOpen = satisfy (== T_CURLY_OPEN)
    curlyClose = satisfy (== T_CURLY_CLOSE)

parseWhile :: Parser Token Statement
parseWhile = do
  satisfy (== T_WHILE)
  satisfy (== T_ROUND_OPEN)
  expr <- parseExpr
  satisfy (== T_ROUND_CLOSE)
  stmt <- parseStatement
  return $ While expr stmt

parseAssignment :: Parser Token Statement
parseAssignment = do
  var <- parseIdent
  satisfy (== T_EQUAL)
  expr <- parseExpr
  satisfy (== T_SEMICOLON)
  return $ Assign (extract var) expr
  where
    extract (Var var) = var

-- Expressions

parseExpr :: Parser Token Expr
parseExpr = parseOr

-- parseBool

parseOr :: Parser Token Expr
parseOr = chainl1 parseAnd orOp
  where
    orOp = Or <$ satisfy (== T_OR)

parseAnd :: Parser Token Expr
parseAnd = chainl1 parseCompare andOp
  where
    andOp = And <$ satisfy (== T_AND)

parseCompare :: Parser Token Expr
parseCompare = chainl1 parseSum (lessOp <|> eqOp)
  where
    lessOp = Less <$ satisfy (== T_LESS)
    eqOp = Eq <$ satisfy (== T_EQUAL)

parseSum :: Parser Token Expr
parseSum = chainl1 parseFactor (addOp <|> subOp)
  where
    addOp = Add <$ satisfy (== T_PLUS)
    subOp = Sub <$ satisfy (== T_MINUS)

parseFactor :: Parser Token Expr
parseFactor = chainl1 parseNot (mulOp <|> divOp)
  where
    mulOp = Mult <$ satisfy (== T_TIMES)
    divOp = Div <$ satisfy (== T_SLASH)

parseNot :: Parser Token Expr
parseNot = do
  neg <- Parser.maybe $ satisfy (== T_NOT)
  atom <- parseAtom
  case neg of
    Nothing -> return atom
    Just _ -> return $ Not atom

parseAtom :: Parser Token Expr
parseAtom = parseParens <|> parseNumber <|> parseIdent

parseParens :: Parser Token Expr
parseParens = do
  satisfy (== T_ROUND_OPEN)
  e <- parseExpr
  satisfy (== T_ROUND_CLOSE)
  return e

parseNumber :: Parser Token Expr
parseNumber = Parser.Const . extract <$> satisfy isInteger
  where
    isInteger (T_INT _) = True
    isInteger _ = False
    extract (T_INT x) = x

parseIdent :: Parser Token Expr
parseIdent = Parser.Var . extract <$> satisfy isIdentifier
  where
    isIdentifier (T_IDENT _) = True
    isIdentifier _ = False
    extract (T_IDENT x) = x

-- Simple Parser Combinator Lib

data State s
  = State
      { input :: [s],
        pos :: Integer
      }
  | EoiState
  deriving (Show)

initialState :: [s] -> State s
initialState input = State input 1

data ParserError s = UnexpectedToken s Integer | Eoi
  deriving (Show)

newtype Parser s a = Parser {runParser :: State s -> Either (ParserError s) (a, State s)}

instance Functor (Parser s) where
  fmap f p = Parser $ \state -> do
    (a, nextState) <- runParser p state
    return (f a, nextState)

instance Applicative (Parser s) where
  pure a = Parser $ \state -> do return (a, state)
  fp <*> p = Parser $ \state -> do
    (f, s1) <- runParser fp state
    (a, s2) <- runParser p s1
    return (f a, s2)

instance Monad (Parser s) where
  p1 >>= f = Parser $ \state -> do
    (a, s1) <- runParser p1 state
    runParser (f a) s1

instance Alternative (Parser s) where
  empty = error "Unexpected token"
  p1 <|> p2 = Parser $ \i ->
    case runParser p1 i of
      Left _ -> runParser p2 i
      Right x -> return x

-- Basic Combinators

satisfy :: (s -> Bool) -> Parser s s
satisfy pred = Parser $ \s -> case s of
  EoiState -> Left Eoi
  State input pos -> do
    case input of
      [] -> Left Eoi
      (i : is) -> if pred i then return (i, State is (pos + 1)) else Left $ UnexpectedToken i pos

many1 :: Parser s s -> Parser s [s]
many1 p = do
  a1 <- p
  a2 <- many p
  return $ a1 : a2

eoi :: (Show s) => Parser s ()
eoi = Parser $ \s -> case s of
  EoiState -> Left Eoi
  State input pos -> if null input then return ((), EoiState) else Left $ UnexpectedToken (head input) pos

lexeme :: Parser Char a -> Parser Char a
lexeme p = do
  a <- p
  many whiteSpace
  return a

err :: Parser s a
err = Parser $ \state ->
  case state of
    EoiState -> Left Eoi
    State input pos -> Left $ UnexpectedToken (head input) pos

oneOf :: [Parser s a] -> Parser s a
oneOf = foldl (<|>) err

delimitedBy :: Parser s a -> Parser s b -> Parser s c -> Parser s c
delimitedBy a b c = do
  a
  x <- c
  b
  return x

whiteSpace :: Parser Char Char
whiteSpace = satisfy isSpace

symbol :: (Eq a) => a -> Parser a a
symbol c = satisfy (== c)

char :: Char -> Parser Char Char
char = symbol

sequence :: (Eq a) => [a] -> Parser a [a]
sequence = traverse symbol

string :: String -> Parser Char String
string = Parser.sequence

ident :: Parser Char String
ident = do
  a1 <- satisfy isAlpha
  a2 <- many (satisfy isAlphaNum)
  return $ a1 : a2

integer :: Parser Char Integer
integer = read <$> many1 (satisfy isDigit)

chainl1 :: Parser s a -> Parser s (a -> a -> a) -> Parser s a
chainl1 p op = do
  x <- p
  rest x
  where
    rest x =
      do
        f <- op
        y <- p
        rest $ f x y
        <|> return x

maybe :: Parser s a -> Parser s (Maybe a)
maybe p = return <$> p <|> return Nothing

manyTill p end = scan
  where
    scan =
      do _ <- end; return []
        <|> do x <- p; xs <- scan; return (x : xs)