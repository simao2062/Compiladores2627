{
module Parser where

import AST
import Lexer
}

%name parse Input
%tokentype { Token }
%error { parseError }

%token
    number     { Number $$ }
    identifier { Identifier $$ }
    read       { KRead }
    readln     {KReadln}
    write      { KWrite }
    writeln    {KWriteln}
    true       {KTrue}
    false      {KFalse}
    and        {KAnd}
    or         {KOr}
    not        {KNot}

    '+'        { Plus }
    '-'        { Minus }
    '*'        { Times }
    '/'        { Division }
    '('        { LParen }
    ')'        { RParen }
    '>='       {GreaterEqual}
    '<='       {LessEqual}
    '<>'       {NotEqual}
    '='        {Equal}
    '<'        {Less}
    '>'        {Greater}
    ':='       {Assign}
    ';'        {Semicolon}
    ','        {Comma}
    ':'        {Colon}

--A precedência aumenta de cima para baixo.
%left or
%left and
%right not
%nonassoc '=' '<>' '<' '<=' '>' '>='
%left '+' '-'
%left '*' '/'

%%

Input
    : Expr
        { ExpressionInput $1 }
    | StmtList
        { StatementsInput $1 }

StmtList
    : Stmt
        { [$1] }
    | StmtList ';' Stmt
        { $1 ++ [$3] }
    | StmtList ';'
        { $1 }

Stmt
    : identifier ':=' Expr
        { AssignStmt $1 $3 }
    | read '(' IdentList ')'
        { ReadStmt $3 }
    | readln '(' IdentList ')'
        { ReadStmt $3 }
    | readln
        { ReadLineStmt }
    | write '(' WriteArgs ')'
        { WriteStmt $3 }
    | writeln '(' WriteArgs ')'
        { WriteLineStmt $3 }
    | writeln '(' ')'
        { WriteLineStmt [] }

IdentList
    : identifier
        { [$1] }
    | IdentList ',' identifier
        { $1 ++ [$3] }

WriteArgs
    : WriteArg
        { [$1] }
    | WriteArgs ',' WriteArg
        { $1 ++ [$3] }

WriteArg
    : Expr
        { WriteExpr $1 }
    | Expr ':' number ':' number
        { WriteFormat $1 $3 $5 }

Expr
    : Expr '+' Expr 
        { BinaryExpr Add $1 $3 }
    | Expr '-' Expr 
        { BinaryExpr Subtract $1 $3 }
    | Expr '*' Expr 
        { BinaryExpr Multiply $1 $3 }
    | Expr '/' Expr 
        { BinaryExpr Divide $1 $3 }
    | '(' Expr ')'  
        { $2 }
    | identifier    
        { VariableExpr $1 }
    | number        
        { NumberExpr $1 }
    | true
        { BooleanExpr True }
    | false
        { BooleanExpr False }
    | not Expr
        { UnaryExpr Not $2 }
    | Expr '=' Expr
        { BinaryExpr EqualTo $1 $3 }
    | Expr '<>' Expr
        { BinaryExpr NotEqualTo $1 $3 }
    | Expr '<' Expr
        { BinaryExpr LessThan $1 $3 }
    | Expr '<=' Expr
        { BinaryExpr LessEqualTo $1 $3 }
    | Expr '>' Expr
        { BinaryExpr GreaterThan $1 $3 }
    | Expr '>=' Expr
        { BinaryExpr GreaterEqualTo $1 $3 }
    | Expr and Expr
        { BinaryExpr And $1 $3 }
    | Expr or Expr
        { BinaryExpr Or $1 $3 }

{
parseError :: [Token] -> a
parseError _ = error "parse error"
}
