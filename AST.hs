--representação da AST(Abstract Syntax Tree) do Pascal, com construtores de dados para cada tipo de nó
--ele constrói um valor usando os construtores de dados
module AST where

data PascalProgram = PascalProgram String [VarDecl] [Stmt]
    deriving (Show, Eq)

data VarDecl = VarDecl [String] PascalType
    deriving (Show, Eq)

data PascalType
    = IntegerType
    | RealType
    | BooleanType
    | CharType
    | StringType
    deriving (Show, Eq)

data Stmt
    = AssignStmt String Expr
    | ReadStmt [String]
    | WriteStmt [WriteArg]
    | ReadLineStmt
    | WriteLineStmt [WriteArg]
    | BlockStmt [Stmt]
    | IfStmt Expr [Stmt] (Maybe [Stmt])
    | WhileStmt Expr [Stmt]
    deriving (Show, Eq)

data Input
    = ExpressionInput Expr
    | StatementsInput [Stmt]
    | ProgramInput PascalProgram
    deriving (Show, Eq)

data WriteArg
    = WriteExpr Expr
    | WriteStringLiteral String
    | WriteFormat Expr Int Int
    deriving (Show, Eq)

data Expr
    = IntExpr Integer
    | RealExpr Double
    | StringExpr String
    | VariableExpr String
    | BinaryExpr BinOp Expr Expr
    | BooleanExpr Bool
    | UnaryExpr UnOp Expr
    deriving (Show, Eq)

data BinOp
    = Add | Subtract 
    | Multiply | Divide
    | EqualTo | NotEqualTo
    | LessThan | LessEqualTo
    | GreaterThan | GreaterEqualTo
    | And | Or
    deriving (Show, Eq)

data UnOp = Not
    deriving (Show, Eq)