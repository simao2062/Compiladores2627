module Main where

import AST (Input(..), PascalProgram(..), VarDecl(..))
import ASTPrinter (prettyPrintInput)
import INSTR
    ( compileExpr
    , compileStatements
    , compileStatementsChecked
    , printMIPSWithVariables
    , renderInstr
    )
import Lexer (alexScanTokens)
import Parser (parse)
import SymbolTable (buildSymbolTable)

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
            ProgramInput (PascalProgram _ declarations statements) -> do --constroi tabela de símbolos e chama compileStatementsChecked para validar variaveis
                symbols <- either (ioError . userError) pure
                    (buildSymbolTable declarations)
                generated <- either (ioError . userError) pure
                    (compileStatementsChecked symbols statements)
                let variables = concatMap declaredNames declarations
                pure (generated, Nothing, variables)
    putStrLn "Instruções:"
    mapM_ (putStrLn . renderInstr) instructions
    maybe (pure ()) (putStrLn . ("Resultado em: " ++)) resultTemp
    printMIPSWithVariables declaredVariables "output.s" instructions
    putStrLn "Ver MIPS escrito em output.s"

declaredNames :: VarDecl -> [String]
declaredNames (VarDecl names _) = names
