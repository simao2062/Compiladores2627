module Main where

import AST (Input (..), PascalProgram (..), VarDecl (..))
import ASTPrinter (prettyPrintInput)
import INSTR
  ( compileExpr,
    compileStatementsChecked,
    printMIPSWithVariables,
    renderInstr,
  )
import Lexer (alexScanTokens)
import Parser (parse)
import SymbolTable (buildSymbolTable, emptyTable)

main :: IO ()
main = do
  source <- getContents
  let input = parse (alexScanTokens source)
  putStrLn "AST:"
  putStr (prettyPrintInput input)
  (instructions, resultTemp, declaredVariables) <-
    case input of
      ExpressionInput expression ->
        case compileExpr emptyTable expression of
          Left message -> ioError (userError message)
          Right (generated, result, _) -> pure (generated, Just result, [])
      StatementsInput statements ->
        case compileStatementsChecked emptyTable statements of
          Left message -> ioError (userError message)
          Right generated -> pure (generated, Nothing, [])
      ProgramInput (PascalProgram _ declarations statements) -> do
        -- constroi tabela de símbolos e chama compileStatementsChecked para validar variaveis
        symbols <-
          either
            (ioError . userError)
            pure
            (buildSymbolTable declarations)
        generated <-
          either
            (ioError . userError)
            pure
            (compileStatementsChecked symbols statements)
        let variables =
              [ (name, ty)
              | VarDecl names ty <- declarations,
                name <- names
              ]
        pure (generated, Nothing, variables)

  putStrLn ""
  putStrLn "Instruções:"
  mapM_ (putStrLn . renderInstr) instructions
  maybe (pure ()) (putStrLn . ("Resultado em: " ++)) resultTemp
  printMIPSWithVariables declaredVariables "output.s" instructions
  putStrLn ""
  putStrLn "Ver MIPS escrito em output.s"
