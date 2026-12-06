module ASTPrinter (prettyPrintAST, prettyPrintInput) where

import AST

prettyPrintInput :: Input -> String
prettyPrintInput input =
    case input of
        ExpressionInput expression -> prettyPrintAST expression
        StatementsInput statements -> unlines (map show statements)
        ProgramInput (PascalProgram name varDecls statements) ->
            "Program: " ++ name ++ "\n" ++
            "Variable Declarations:\n" ++ unlines (map show varDecls) ++
            "Statements:\n" ++ unlines (map show statements)

prettyPrintAST :: Expr -> String
prettyPrintAST = unlines . render 0
  where
    render depth expression =
        case expression of
            IntExpr value ->
                [indent depth ++ "IntExpr " ++ show value]
            RealExpr value ->
                [indent depth ++ "RealExpr " ++ show value]
            StringExpr value ->
                [indent depth ++ "StringExpr " ++ show value]
            BooleanExpr value ->
                [indent depth ++ "BooleanExpr " ++ show value]
            VariableExpr name ->
                [indent depth ++ "VariableExpr " ++ name]
            UnaryExpr operator operand ->
                (indent depth ++ "UnaryExpr " ++ show operator)
                    : render (depth + 1) operand
            BinaryExpr operator left right ->
                (indent depth ++ "BinaryExpr " ++ show operator)
                    : render (depth + 1) left
                    ++ render (depth + 1) right

    indent depth = replicate (depth * 2) ' '
