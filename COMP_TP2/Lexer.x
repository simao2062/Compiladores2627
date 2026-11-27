{
-- Analisador lexical (recebe texto da expr e transforma numa seq de tokens, respeitando regras preced e associat de Pascal)

module Lexer where
import Data.Char (toLower)
}

%wrapper "basic" --indica Alex que vamos gerar analizador lexical básico(recebe texto e devolve tokens)

$digit = 0-9  --define algarismo
@number = $digit+(\.$digit+)?  --um nº pode ser inteiro ou decimal
$letter = [a-zA-Z]  -- define letras (maiusculas ou minusculas)
@identifier = $letter [$letter $digit _]*  --um identificador começa com letra e pode ter letras, nºs ou _ depois
@string = "'" [^'\n]* "'"  --trata de strings com aspas simples e que não podem ter aspas simples ou mud de linha no meio
tokens :-

$white+    ; --ignorar carateres "brancos"(espaços, tabulaçoes e mud de linha)

@number { \s -> Number (read s)} --reconhece nºs e converte para Double
\{ [^\}]* \};                    --ignora os comentários {...}
--@string     { \s -> StringLiteral (drop 1 (take (length s - 1) s) ) }
@identifier { \s -> Identifier s }  --envia todas as palavras que não são palavras reservadas para a função identifierToken

-- reconhece operadores aritméticos, parenteses
"+"    {\_ -> Plus}
"-"    {\_ -> Minus}
"*"    {\_ -> Times}
"/"    {\_ -> Division}
"("    {\_ -> LParen}
")"    {\_ -> RParen}

{
data Token
       = Number Double
       | Identifier String
        | Plus
        | Minus
        | Times
        | Division
        | LParen
        | RParen
        deriving (Show, Eq)
}
