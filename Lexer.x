{
-- Analisador lexical (recebe texto da expr e transforma numa seq de tokens, respeitando regras preced e associat de Pascal)

module Lexer where
import Data.Char (toLower)
}

%wrapper "basic" --indica Alex que vamos gerar analizador lexical básico(recebe texto e devolve tokens)

$digit = 0-9  --define algarismo
-- @number = $digit+(\.$digit+)?  --um nº pode ser inteiro ou decimal

@real = $digit+ \. $digit+
@integer = $digit+

$letter = [a-zA-Z]  -- define letras (maiusculas ou minusculas)
@identifier = $letter [$letter $digit _]*  --um identificador começa com letra e pode ter letras, nºs ou _ depois
@string = "'" [^'\n]* "'"  --trata de strings com aspas simples e que não podem ter aspas simples ou mud de linha no meio
tokens :-

$white+    ; --ignorar carateres "brancos"(espaços, tabulaçoes e mud de linha)


@real   { \s -> RealNumber (read s) }
@integer { \s -> IntNumber (read s) }
\{ [^\}]* \};                    --ignora os comentários {...}
@string { \s -> StringLiteral (init (tail s)) }
@identifier { identifierToken }

-- reconhece operadores aritméticos, parenteses
">="    { \_ -> GreaterEqual }  -- \_ ignora o texto recebido, enquanto que \s recebe o txt reconhecido
"<="    { \_ -> LessEqual }
"<>"    { \_ -> NotEqual }
"="     { \_ -> Equal }
"<"     { \_ -> Less }
">"     { \_ -> Greater }

":="   { \_ -> Assign }
";"    { \_ -> Semicolon }
","    { \_ -> Comma }
"."     { \_ -> Dot }
":"    { \_ -> Colon }
"+"    {\_ -> Plus}
"-"    {\_ -> Minus}
"*"    {\_ -> Times}
"/"    {\_ -> Division}
"("    {\_ -> LParen}
")"    {\_ -> RParen}

{
data Token
       = IntNumber Integer
        | RealNumber Double
        | StringLiteral String
        | Identifier String
        | KProgram
        | KVar
        | KBegin
        | KEnd
        | KInteger
        | KReal
        | KChar
        | KString
        | KRead
        | KReadln
        | KWrite
        | KWriteln
        | KTrue
        | KFalse
        | Plus
        | Minus
        | Times
        | Division
        | LParen
        | RParen
        | KBoolean
        | Equal
        | NotEqual
        | Less
        | LessEqual
        | Greater
        | GreaterEqual
        | KIf
        | KThen
        | KElse
        | KAnd
        | KOr
        | KNot
        | KWhile
        | KDo
        | Assign
        | Semicolon
        | Comma
        | Colon
        | Dot
        deriving (Show, Eq)

-- decide se a palavra é reservada ou um identificador
identifierToken :: String -> Token
identifierToken s =
    case map toLower s of
        "program" -> KProgram
        "var"     -> KVar
        "begin"   -> KBegin
        "end"     -> KEnd
        "integer" -> KInteger
        "real"    -> KReal
        "boolean" -> KBoolean
        "char"    -> KChar
        "string"  -> KString
        "read"    -> KRead
        "readln"  -> KReadln
        "write"   -> KWrite
        "writeln" -> KWriteln
        "true"    -> KTrue
        "false"   -> KFalse
        "if"      -> KIf
        "then"    -> KThen
        "else"    -> KElse
        "while"   -> KWhile
        "do"      -> KDo
        "and"     -> KAnd
        "or"      -> KOr
        "not"     -> KNot
        _         -> Identifier (map toLower s) --se nao for nenhuma das anteriores, devolve id com letras minusculas
}
