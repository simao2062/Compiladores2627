module ASTPrinter (prettyPrintAST) where

import AST

prettyPrintAST :: Expr -> String
prettyPrintAST = unlines . render 0
  where
    render depth expression =
        case expression of
            NumberExpr value ->
                [indent depth ++ "NumberExpr " ++ show value]
            VariableExpr name ->
                [indent depth ++ "VariableExpr " ++ name]
            BinaryExpr operator left right ->
                (indent depth ++ "BinaryExpr " ++ show operator)
                    : render (depth + 1) left
                    ++ render (depth + 1) right

    indent depth = replicate (depth * 2) ' '
