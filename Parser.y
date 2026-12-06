{
module Parser where

import AST
import Lexer
}

%name parse Input
%tokentype { Token }
%error { parseError }

%token
    program    {KProgram}
    var        {KVar}
    begin      { KBegin }
    end        { KEnd }

    intNumber { IntNumber $$ }
    realNumber { RealNumber $$ }

    stringLiteral { StringLiteral $$ }
    identifier { Identifier $$ }
    integer    {KInteger}
    real       {KReal}
    boolean    {KBoolean}
    char       {KChar}
    string     {KString}
    read       { KRead }
    readln     {KReadln}
    write      { KWrite }
    writeln    {KWriteln}
    true       {KTrue}
    false      {KFalse}
    if         {KIf}
    then       {KThen}
    else       {KElse}
    while      {KWhile}
    do         {KDo}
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
    '.'        {Dot}

--preced e assoc dos operadores, declaraçao mais abaixo tem mais precedência
%nonassoc then
%nonassoc else
%left or
%left and
%right not
%nonassoc '=' '<>' '<' '<=' '>' '>='
%left '+' '-'
%left '*' '/'

%%

Program
    : program identifier ';' var VarDecls begin StmtList end '.'
        { PascalProgram $2 $5 $7 }

--lê as variáveis declaradas (uma só ou um conjunto delas), devolve uma lista
VarDecls
    : VarDecl
        { [$1] }
    | VarDecls VarDecl
        { $1 ++ [$2] }

--vê o grupo das variáveis declaradas e vê o type de cada uma
VarDecl
    : IdentList ':' Type ';'
        { VarDecl $1 $3 }

--cria os types para as variáveis declaradas
Type
    : integer  { IntegerType }
    | real     { RealType }
    | boolean  { BooleanType }
    | char     { CharType }
    | string   { StringType }

Input
    : Expr
        { ExpressionInput $1 }
    | Program
        { ProgramInput $1 }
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
    | if Expr then Stmt %prec then
        { IfStmt $2 [$4] Nothing }
    | if Expr then Stmt else Stmt
        { IfStmt $2 [$4] (Just [$6]) }
    | while Expr do Stmt
        { WhileStmt $2 [$4] }
    | begin StmtList end
        { BlockStmt $2 }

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
        {
          case $1 of
            StringExpr value -> WriteStringLiteral value
            expression -> WriteExpr expression
        }
    | Expr ':' intNumber ':' intNumber
        { WriteFormat $1 (fromInteger $3) (fromInteger $5) }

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
    | intNumber        
        { IntExpr $1 }
    | realNumber
        { RealExpr $1 }
    | stringLiteral
        { StringExpr $1 }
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
