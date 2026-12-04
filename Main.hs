module Main where

import AST (Input(..), PascalProgram(..))
import ASTPrinter (prettyPrintInput)
import INSTR (compileExpr, compileStatements, printMIPS, renderInstr)
import Lexer (alexScanTokens)
import Parser (parse)

main :: IO ()
main = do
    source <- getContents
    let input = parse (alexScanTokens source)
    putStrLn "AST:"
    putStr (prettyPrintInput input)
    (instructions, resultTemp) <-
        case input of
            ExpressionInput expression ->
                let (generated, result) = compileExpr expression
                in pure (generated, Just result)
            StatementsInput statements ->
                case compileStatements statements of
                    Left message -> ioError (userError message)
                    Right generated -> pure (generated, Nothing)
            ProgramInput (PascalProgram _ _ statements) ->
                case compileStatements statements of
                    Left message -> ioError (userError message)
                    Right generated -> pure (generated, Nothing)
    putStrLn "Instruções:"
    mapM_ (putStrLn . renderInstr) instructions
    maybe (pure ()) (putStrLn . ("Resultado em: " ++)) resultTemp
    printMIPS "output.s" instructions
    putStrLn "Ver MIPS escrito em output.s"
