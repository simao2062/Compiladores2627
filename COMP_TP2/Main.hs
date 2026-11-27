module Main where

import ASTPrinter (prettyPrintAST)
import INSTR (compileExpr, printMIPS, renderInstr)
import Lexer (alexScanTokens)
import Parser (parse)

main :: IO ()
main = do
    source <- getContents
    let expression = parse (alexScanTokens source)
        (instructions, resultTemp) = compileExpr expression
    putStrLn "AST:"
    putStr (prettyPrintAST expression)
    putStrLn "Instruções:"
    mapM_ (putStrLn . renderInstr) instructions
    putStrLn ("Resultado em: " ++ resultTemp)
    printMIPS "output.s" instructions
    putStrLn "Código MIPS escrito em output.s"
