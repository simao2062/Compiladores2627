{
module Parser where

import AST
import Lexer
}

%name parse Expr
%tokentype { Token }
%error { parseError }

%token
    number     { Number $$ }
    identifier { Identifier $$ }
    '+'        { Plus }
    '-'        { Minus }
    '*'        { Times }
    '/'        { Division }
    '('        { LParen }
    ')'        { RParen }

%left '+' '-'
%left '*' '/'

%%

Expr
    : Expr '+' Expr { BinaryExpr Add $1 $3 }
    | Expr '-' Expr { BinaryExpr Subtract $1 $3 }
    | Expr '*' Expr { BinaryExpr Multiply $1 $3 }
    | Expr '/' Expr { BinaryExpr Divide $1 $3 }
    | '(' Expr ')'  { $2 }
    | identifier    { VariableExpr $1 }
    | number        { NumberExpr $1 }

{
parseError :: [Token] -> a
parseError _ = error "parse error"
}
