module Main where

import AST (Input(..), PascalProgram(..), VarDecl(..))
import ASTPrinter (prettyPrintInput)
import INSTR (compileExpr, compileStatements, printMIPSWithVariables, renderInstr)
import Lexer (alexScanTokens)
import Parser (parse)

main :: IO ()
main = do
    source <- getContents
    let input = parse (alexScanTokens source)
    putStrLn "AST:"
    putStr (prettyPrintInput input)
    (instructions, resultTemp, declaredVariables) <-
        case input of
            ExpressionInput expression ->
                let (generated, result) = compileExpr expression
                in pure (generated, Just result, [])
            StatementsInput statements ->
                case compileStatements statements of
                    Left message -> ioError (userError message)
                    Right generated -> pure (generated, Nothing, [])
            ProgramInput (PascalProgram _ declarations statements) ->
                case compileStatements statements of
                    Left message -> ioError (userError message)
                    Right generated ->
                        let variables = concatMap declaredNames declarations
                        in pure (generated, Nothing, variables)
    putStrLn "Instruções:"
    mapM_ (putStrLn . renderInstr) instructions
    maybe (pure ()) (putStrLn . ("Resultado em: " ++)) resultTemp
    printMIPSWithVariables declaredVariables "output.s" instructions
    putStrLn "Ver MIPS escrito em output.s"

declaredNames :: VarDecl -> [String]
declaredNames (VarDecl names _) = names
