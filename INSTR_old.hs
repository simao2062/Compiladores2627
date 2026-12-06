module INSTR where

import AST qualified
import Data.List (nub)
import SymbolTable (SymbolTable, SymbolInfo(..), Type(..), lookupSym, validateExpr, validateStatements)
import Numeric (showFFloat)

type Temp = String

data PrintKind = PrintInt | PrintReal | PrintString | PrintChar
  deriving (Show, Eq)

data Instr
  = Assign Temp Atom -- VAR := atom
  | AssignBinOp Temp Atom InstrBinOp Atom -- VAR := atom binop atom
  | AssignUnOp Temp InstrUnOp Atom
  | IntToReal Temp Temp
  | StoreVar Var Atom
  | ReadVar Var
  | ReadLine
  | WriteValue PrintKind Atom
  | WriteStringLiteral String
  | WriteNewline
  | Label String
  | Jump String
  | JumpIfFalse Atom String
  deriving (Show, Eq)

data Atom -- pode ser variável ou num
  = VarAtom Var
  | TempAtom Temp
  | Number Double
  | Boolean Bool
  deriving (Show, Eq)

type Var = String

data InstrBinOp
  = PLUS
  | MINUS
  | DIV
  | MULT
  | EQUAL
  | NOT_EQUAL
  | LESS_THAN
  | LESS_EQUAL
  | GREATER_THAN
  | GREATER_EQUAL
  | AND
  | OR
  deriving (Show, Eq)

data InstrUnOp = NOT
  deriving (Show, Eq)

data RegState = RegState
  { tempRegisters :: [(Temp, String)],
    freeRegisters :: [String]
  }
  deriving (Show, Eq)

-- Buffer Size Definition
stringBufferSize :: Int
stringBufferSize = 256

-- register allocation

initialRegState :: RegState
initialRegState =
  RegState
    { tempRegisters = [],
      freeRegisters = availableRegisters
    }

availableRegisters :: [String]
availableRegisters =
  [ "$t0","$t1","$t2","$t3","$t4","$t5","$t6","$t7","$t8","$t9",
    "$s0","$s1","$s2","$s3","$s4","$s5","$s6","$s7"]

-- obtém reg de um temp
lookupTempRegister :: RegState -> Temp -> Either String String
lookupTempRegister state temp =
  case lookup temp (tempRegisters state) of
    Just register -> Right register
    Nothing -> Left ("MIPS: temporary " ++ temp ++ " has no register") --caso nao haja reg para o temp

-- reserva reg livre dentro dos disponiveis
allocateRegister :: RegState -> Either String (String, RegState)
allocateRegister state =
  case freeRegisters state of
    [] -> Left "MIPS: ran out of available registers"
    register : remaining ->
      Right
        ( register,
          state {freeRegisters = remaining}
        )

-- liberta reg qnd não precisamos de temp
releaseTempRegister :: Temp -> RegState -> Either String (String, RegState)
releaseTempRegister temp state =
  case lookup temp (tempRegisters state) of
    Nothing ->
      Left ("MIPS: cannot release unknown temporary " ++ temp)
    Just register ->
      Right
        ( register,
          state
            { tempRegisters =
                filter ((/= temp) . fst) (tempRegisters state),
              freeRegisters =
                register : freeRegisters state
            }
        )

-- associa um temp a um reg
bindTempRegister :: Temp -> String -> RegState -> RegState
bindTempRegister temp register state =
  state
    { tempRegisters =
        (temp, register)
          : filter ((/= temp) . fst) (tempRegisters state)
    }

-- verifica se todos os temps foram libertados (não live)
ensureNoLiveTemps :: RegState -> Either String ()
ensureNoLiveTemps state =
  if null (tempRegisters state)
    then Right ()
    else Left "MIPS: temporary registers were not released"

-- inicia num e devolve instr e o temp final que guarda o res
compileExpr :: AST.Expr -> ([Instr], Temp)
compileExpr expression =
  let (instructions, result, _) = compileFrom 1 expression
   in (instructions, result)

-- verifica nomes com tabela de símbolos antes de compilar
compileExprChecked :: SymbolTable -> AST.Expr -> Either String ([Instr], Temp)
compileExprChecked symbols expression = do
  validateExpr symbols expression
  let (instructions, resultTemp) = compileExpr expression
  validateInstructions symbols instructions
  pure (instructions, resultTemp)

compileStatements :: SymbolTable -> [AST.Stmt] -> Either String [Instr]
compileStatements symbols statements = fst <$> compileStatementsFrom 1 symbols statements

compileStatementsChecked :: SymbolTable -> [AST.Stmt] -> Either String [Instr]
compileStatementsChecked symbols statements = do
  validateStatements symbols statements
  instructions <- compileStatements symbols statements
  validateInstructions symbols instructions
  pure instructions

-- valida instrucoes geradas, vê se variáveis existem na tabela de símbolos
validateInstructions :: SymbolTable -> [Instr] -> Either String ()
validateInstructions symbols = mapM_ validateInstruction
  where
    validateInstruction instruction =
      case instruction of
        Assign _ atom -> validateAtom atom
        AssignBinOp _ left _ right ->
          validateAtom left >> validateAtom right
        AssignUnOp _ _ atom -> validateAtom atom
        StoreVar name atom ->
          requireVariable name >> validateAtom atom
        ReadVar name -> requireVariable name
        ReadLine -> Right ()
        WriteValue printKind atom -> validateAtom atom
        WriteStringLiteral _ -> Right ()
        WriteNewline -> Right ()
        Label _ -> Right ()
        Jump _ -> Right ()
        JumpIfFalse atom _ -> validateAtom atom

    validateAtom atom =
      case atom of
        VarAtom name -> requireVariable name
        TempAtom _ -> Right ()
        Number _ -> Right ()
        Boolean _ -> Right ()

    requireVariable name =
      case lookupSym name symbols of
        Just _ -> Right ()
        Nothing -> Left ("Undeclared variable '" ++ name ++ "'.")

-- trata atribuições, reads e writes
compileStatement :: SymbolTable -> AST.Stmt -> Either String [Instr]
compileStatement symbols statement = fst <$> compileStatementFrom symbols 1 statement

compileStatementsFrom :: Int -> SymbolTable -> [AST.Stmt] -> Either String ([Instr], Int)
compileStatementsFrom nextLabel symbols statements =
  case statements of
    [] -> Right ([], nextLabel)
    statement : remaining -> do
      (current, afterCurrent) <- compileStatementFrom symbols nextLabel statement
      (rest, afterRest) <- compileStatementsFrom afterCurrent symbols remaining
      pure (current ++ rest, afterRest)

compileStatementFrom :: SymbolTable -> Int -> AST.Stmt -> Either String ([Instr], Int)
compileStatementFrom symbols nextLabel statement =
  case statement of
    AST.AssignStmt name expression ->
      let (instructions, resultTemp) = compileExpr expression
       in Right
            ( instructions ++ [StoreVar name (TempAtom resultTemp)],
              nextLabel
            )
    AST.ReadStmt names ->
      Right (map ReadVar names, nextLabel)
    AST.ReadLineStmt ->
      Right ([ReadLine], nextLabel)
    AST.WriteStmt arguments ->
      (\instructions -> (instructions, nextLabel)) <$> compileWriteArgs symbols arguments
    AST.WriteLineStmt arguments ->
      ( \instructions ->
          (instructions ++ [WriteNewline], nextLabel)
      )
        <$> compileWriteArgs symbols arguments
    AST.BlockStmt statements ->
      compileStatementsFrom nextLabel symbols statements
    AST.IfStmt condition thenStatements elseStatements ->
      compileIf nextLabel symbols condition thenStatements elseStatements
    AST.WhileStmt condition body ->
      compileWhile nextLabel symbols condition body

compileIf ::
  Int ->
  SymbolTable ->
  AST.Expr ->
  [AST.Stmt] ->
  Maybe [AST.Stmt] ->
  Either String ([Instr], Int)
compileIf nextLabel symbols condition thenStatements elseStatements =
  let (conditionInstructions, conditionTemp) = compileExpr condition
   in case elseStatements of
        Nothing -> do
          (thenInstructions, afterThen) <-
            compileStatementsFrom (nextLabel + 1) symbols thenStatements
          let endLabel = makeLabel nextLabel "if_end"
          pure
            ( conditionInstructions
                ++ [JumpIfFalse (TempAtom conditionTemp) endLabel]
                ++ thenInstructions
                ++ [Label endLabel],
              afterThen
            )
        Just elseBody -> do
          let elseLabel = makeLabel nextLabel "if_else"
              endLabel = makeLabel (nextLabel + 1) "if_end"
          (thenInstructions, afterThen) <-
            compileStatementsFrom (nextLabel + 2) symbols thenStatements
          (elseInstructions, afterElse) <-
            compileStatementsFrom afterThen symbols elseBody
          pure
            ( conditionInstructions
                ++ [JumpIfFalse (TempAtom conditionTemp) elseLabel]
                ++ thenInstructions
                ++ [Jump endLabel, Label elseLabel]
                ++ elseInstructions
                ++ [Label endLabel],
              afterElse
            )

-- gerador marca início do ciclo, avalia condição em cada iteração e salta para o fim quando é falsa
compileWhile :: Int -> SymbolTable -> AST.Expr -> [AST.Stmt] -> Either String ([Instr], Int)
compileWhile nextLabel symbols condition body = do
  let startLabel = makeLabel nextLabel "while_start"
      endLabel = makeLabel (nextLabel + 1) "while_end"
      (conditionInstructions, conditionTemp) = compileExpr condition
  (bodyInstructions, afterBody) <-
    compileStatementsFrom (nextLabel + 2) symbols body
  pure
    ( [Label startLabel]
        ++ conditionInstructions
        ++ [JumpIfFalse (TempAtom conditionTemp) endLabel]
        ++ bodyInstructions
        ++ [Jump startLabel, Label endLabel],
      afterBody
    )

makeLabel :: Int -> String -> String
makeLabel number category = "__" ++ category ++ "_" ++ show number

-- compila cada arg do write/writeln
compileWriteArgs :: SymbolTable -> [AST.WriteArg] -> Either String [Instr]
compileWriteArgs symbols = fmap concat . mapM (compileWriteArg symbols)

-- compileWriteArg :: AST.WriteArg -> Either String [Instr]
-- compileWriteArg argument =
--   case argument of
--     AST.WriteExpr expression ->
--       case compileExprChecked [] expression of
      
--         Left err -> Left err
--         Right (instructions, resultTemp) ->
--           Right (instructions ++ [WriteValue PrintInt (TempAtom resultTemp)])
--         Right (instructions, resultTemp) ->
--           Right (instructions ++ [WriteValue PrintReal (TempAtom resultTemp)])
--         Right (instructions, resultTemp) ->
--           Right (instructions ++ [WriteValue PrintString (TempAtom resultTemp)])
--       -- --let (instructions, resultTemp) = compileExpr expression
--       -- -- in Right (instructions ++ [WriteValue PrintInt (TempAtom resultTemp)])
--     AST.WriteStringLiteral value ->
--       Right [WriteStringLiteral value]
--     AST.WriteFormat _ _ _ ->
--       Left "Formatted write arguments are not supported by the integer MIPS backend."

compileWriteArg :: SymbolTable -> AST.WriteArg -> Either String [Instr]
compileWriteArg symbols argument =
  case argument of
    AST.WriteExpr (AST.VariableExpr name)
      | Just (SymbolInfo TyString _) <- lookupSym name symbols ->
          Right [WriteValue PrintString (VarAtom name)]
      | Just (SymbolInfo TyChar _) <- lookupSym name symbols ->
          let (instructions, resultTemp) = compileExpr (AST.VariableExpr name)
           in Right (instructions ++ [WriteValue PrintChar (TempAtom resultTemp)])

    AST.WriteExpr expression ->
      let (instructions, resultTemp) = compileExpr expression
       in Right (instructions ++ [WriteValue (exprPrintKind symbols expression) (TempAtom resultTemp)])
    AST.WriteStringLiteral value ->
      Right [WriteStringLiteral value]
    AST.WriteFormat _ _ _ ->
      Left "Formatted write arguments are not supported by the integer MIPS backend."

-- decide se a expressão é real ou inteira
exprPrintKind :: SymbolTable -> AST.Expr -> PrintKind
exprPrintKind symbols expression =
  case expression of
    AST.RealExpr value
      | value /= fromIntegral (round value :: Integer) -> PrintReal
    AST.VariableExpr name ->
      case lookupSym name symbols of
        Just (SymbolInfo TyReal _) -> PrintReal
        _ -> PrintInt
    AST.UnaryExpr _ operand -> exprPrintKind symbols operand
    AST.BinaryExpr operator left right
      | isComparison operator -> PrintInt
      | otherwise ->
          case (exprPrintKind symbols left, exprPrintKind symbols right) of
            (PrintInt, PrintInt) -> PrintInt
            _ -> PrintReal
    _ -> PrintInt
  where
    isComparison op = op `elem` [AST.EqualTo, AST.NotEqualTo, AST.LessThan, AST.LessEqualTo,
                                 AST.GreaterThan, AST.GreaterEqualTo, AST.And, AST.Or]

-- compila árvore recursivamente, recebe prox num do temp e devolve instr geradas, o temp com resultado e prox num
compileFrom :: Int -> AST.Expr -> ([Instr], Temp, Int)
compileFrom nextTemp expression =
  case expression of
    AST.IntExpr value ->
      let temp = makeTemp nextTemp
       in ([Assign temp (Number (fromIntegral value))], temp, nextTemp + 1)
    AST.RealExpr value ->
      let temp = makeTemp nextTemp
       in ([Assign temp (Number value)], temp, nextTemp + 1)
    AST.BooleanExpr value ->
      let temp = makeTemp nextTemp
       in ([Assign temp (Boolean value)], temp, nextTemp + 1)
    AST.VariableExpr name ->
      let temp = makeTemp nextTemp
       in ([Assign temp (VarAtom name)], temp, nextTemp + 1) -- cria instr para variavel como t2 := x
    AST.UnaryExpr operator operand ->
      let (operandInstructions, operandTemp, afterOperand) =
            compileFrom nextTemp operand
          resultTemp = makeTemp afterOperand
          instruction =
            AssignUnOp
              resultTemp
              (toInstrUnOp operator)
              (TempAtom operandTemp)
       in (operandInstructions ++ [instruction], resultTemp, afterOperand + 1)
    AST.BinaryExpr operator left right ->
      let (leftInstructions, leftTemp, afterLeft) =
            compileFrom nextTemp left
          (rightInstructions, rightTemp, afterRight) =
            compileFrom afterLeft right
          resultTemp = makeTemp afterRight
          instruction =
            AssignBinOp
              resultTemp
              (TempAtom leftTemp)
              (toInstrBinOp operator)
              (TempAtom rightTemp)
       in ( leftInstructions ++ rightInstructions ++ [instruction], -- compila operandos e cria a instr que combina left e right instr
            resultTemp,
            afterRight + 1
          )

-- o temp é só o t + um num (transforma 4 em t4)
makeTemp :: Int -> Temp
makeTemp number = "t" ++ show number

--------------------- Converter e imprimir instruções ---------------------

-- converte ops da AST para ops das Instr
toInstrBinOp :: AST.BinOp -> InstrBinOp
toInstrBinOp operator =
  case operator of
    AST.Add -> PLUS
    AST.Subtract -> MINUS
    AST.Divide -> DIV
    AST.Multiply -> MULT
    AST.EqualTo -> EQUAL
    AST.NotEqualTo -> NOT_EQUAL
    AST.LessThan -> LESS_THAN
    AST.LessEqualTo -> LESS_EQUAL
    AST.GreaterThan -> GREATER_THAN
    AST.GreaterEqualTo -> GREATER_EQUAL
    AST.And -> AND
    AST.Or -> OR

toInstrUnOp :: AST.UnOp -> InstrUnOp
toInstrUnOp operator =
  case operator of
    AST.Not -> NOT

-- formata as Instr para imprimir
renderInstr :: Instr -> String
renderInstr instruction =
  case instruction of
    Assign destination atom ->
      destination ++ " := " ++ renderAtom atom
    AssignBinOp destination left operator right ->
      destination
        ++ " := "
        ++ renderAtom left
        ++ " "
        ++ renderInstrBinOp operator
        ++ " "
        ++ renderAtom right
    AssignUnOp destination operator operand ->
      destination
        ++ " := "
        ++ renderInstrUnOp operator
        ++ " "
        ++ renderAtom operand
    StoreVar name atom ->
      name ++ " := " ++ renderAtom atom
    ReadVar name ->
      "read " ++ name
    ReadLine ->
      "readline"
    WriteValue printKind atom ->
      "write " ++ renderAtom atom
    WriteStringLiteral value ->
      "write " ++ show value
    WriteNewline ->
      "writeln"
    Label name ->
      name ++ ":"
    Jump name ->
      "goto " ++ name
    JumpIfFalse atom name ->
      "ifFalse " ++ renderAtom atom ++ " goto " ++ name

-- formata os Atoms para imprimir
renderAtom :: Atom -> String
renderAtom atom =
  case atom of
    VarAtom name -> name
    TempAtom temp -> temp
    Number value -> show value
    Boolean value -> if value then "true" else "false"

-- formata os ops das Instr para imprimir
renderInstrBinOp :: InstrBinOp -> String
renderInstrBinOp operator =
  case operator of
    PLUS -> "+"
    MINUS -> "-"
    DIV -> "/"
    MULT -> "*"
    EQUAL -> "="
    NOT_EQUAL -> "<>"
    LESS_THAN -> "<"
    LESS_EQUAL -> "<="
    GREATER_THAN -> ">"
    GREATER_EQUAL -> ">="
    AND -> "and"
    OR -> "or"

renderInstrUnOp :: InstrUnOp -> String
renderInstrUnOp operator =
  case operator of
    NOT -> "not"

--------------------- CRIAÇAO DO CODIGO EM MIPS (com alocaçao de registos) ---------------------

-- escreve assembly num ficheiro
printMIPS :: FilePath -> [Instr] -> IO ()
printMIPS = printMIPSWithVariables []

printMIPSWithVariables :: [(Var, AST.PascalType)] -> FilePath -> [Instr] -> IO ()
printMIPSWithVariables variables filePath instructions =
  case generateMIPSWithVariables variables instructions of
    Left message -> ioError (userError message)
    Right source -> writeFile filePath source

-- constrói texto MIPS completo(dados, temp e cód de saída)
generateMIPS :: [Instr] -> Either String String
generateMIPS = generateMIPSWithVariables []

generateMIPSWithVariables :: [(Var, AST.PascalType)] -> [Instr] -> Either String String
generateMIPSWithVariables declaredVariables instructions = do
  translated <- translateInstructions declaredVariables instructions --handles reg aloc. and translates entire instruction list
  let variables = nub (map fst declaredVariables ++ concatMap instructionVariables instructions)
      stringConstants =
        [ stringLabel index ++ ": .asciiz \"" ++ escapeMipsString value ++ "\""
        | (index, WriteStringLiteral value) <- zip [0 ..] instructions
        ]
      dataSection =
        [".data", ".align 2"]
          ++ map (variableStorage declaredVariables) variables
          ++ stringConstants
      textSection = [ "", ".text", ".globl main", "main:"]
      endSection =["    li $v0, 10", "    syscall"]
  pure (unlines (dataSection ++ textSection ++ translated ++ endSection))

variableStorage :: [(Var, AST.PascalType)] -> Var -> String
variableStorage declaredVariables name =
  name
    ++ ": .space "
    ++ show
      ( case lookup name declaredVariables of
          Just AST.StringType -> stringBufferSize
          _ -> 4
      )

-- traduz instr intermédia
translateInstructions :: [(Var, AST.PascalType)] -> [Instr] -> Either String [String]
translateInstructions declaredVariables instructions =
  go initialRegState (zip [0 ..] instructions)
  where
    go state [] = do
      ensureNoLiveTemps state
      pure []
    go state ((index, instruction) : remaining) = do
      (nextState, currentCode) <-
        translateSingleInstr declaredVariables state index instruction
      remainingCode <- go nextState remaining
      pure (currentCode ++ remainingCode)

translateSingleInstr :: [(Var, AST.PascalType)] -> RegState -> Int -> Instr -> Either String (RegState, [String])
translateSingleInstr declaredVariables state index instruction =
  case instruction of
    -- VAR := atom
    Assign destination atom -> do
      (register, state1) <- allocateRegister state
      load <- loadAtomIntoRegister register atom
      let state2 = bindTempRegister destination register state1
      pure (state2, load)

    -- VAR := atom binop atom
    AssignBinOp destination (TempAtom leftTemp) operator (TempAtom rightTemp) -> do
      -- vemos reg dos 2 operandos, fazemos operaçao(usando reg esq), eliminamos 2 temps antigos, pomos res no reg esq, libertamos reg dir
      leftRegister <- lookupTempRegister state leftTemp
      rightRegister <- lookupTempRegister state rightTemp
      if leftRegister == rightRegister
        then Left "MIPS: two live temporaries share a register"
        else do
          let remainingTemps =
                filter (\(temp, _) -> temp /= leftTemp && temp /= rightTemp) (tempRegisters state)
              state2 =
                RegState
                  { tempRegisters =
                      (destination, leftRegister) : remainingTemps,
                    freeRegisters =
                      rightRegister : freeRegisters state
                  }
          pure (state2, ["    " ++ mipsOperator operator ++ " " ++ leftRegister ++ ", " ++ leftRegister ++ ", " ++ rightRegister])
    AssignUnOp destination operator (TempAtom operandTemp) -> do
      operandRegister <- lookupTempRegister state operandTemp
      let remainingTemps =
            filter ((/= operandTemp) . fst) (tempRegisters state)

          state2 =
            state
              { tempRegisters = (destination, operandRegister) : remainingTemps
              }

      pure (state2, ["    " ++ mipsUnOperator operator ++ " " ++ operandRegister ++ ", " ++ operandRegister ++ ", $zero"])

    -- VAR := atom
    StoreVar name (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    sw " ++ register ++ ", " ++ name])

    -- READ VAR
    ReadVar name -> do
      ensureNoLiveTemps state
      case lookup name declaredVariables of
        Just AST.StringType ->
          let scanLabel = "_read_string_scan_" ++ show index
              terminateLabel = "_read_string_terminate_" ++ show index
              doneLabel = "_read_string_done_" ++ show index
           in pure
                ( state,
                  [ "    la $a0, " ++ name,
                    "    li $a1, " ++ show stringBufferSize,
                    "    li $v0, 8",
                    "    syscall",
                    "    la $t0, " ++ name,
                    scanLabel ++ ":",
                    "    lb $t1, 0($t0)",
                    "    beq $t1, $zero, " ++ doneLabel,
                    "    li $t2, 10",
                    "    beq $t1, $t2, " ++ terminateLabel,
                    "    addi $t0, $t0, 1",
                    "    j " ++ scanLabel,
                    terminateLabel ++ ":",
                    "    sb $zero, 0($t0)",
                    doneLabel ++ ":"
                  ]
                )
        -- Char type
        Just AST.CharType ->
          pure (state, ["    li $v0, 12", "    syscall", "    sw $v0, " ++ name])

        -- ReadVar, replace the `_ ->` fallback:
        _ ->
          pure (state, ["    li $v0, 5", "    syscall", "    sw $v0, " ++ name])

    -- READLINE
    ReadLine -> do
      ensureNoLiveTemps state
      let loopLabel = "_readline_" ++ show index
      pure (state, [loopLabel ++ ":", "    li $v0, 12", "    syscall", "    li $t0, 10", "    bne $v0, $t0, " ++ loopLabel])

    -- WRITE atom(passado a $a0 para executar syscall)
    -- Write Ints
    WriteValue PrintInt (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    move $a0, " ++ register, "    li $v0, 1", "    syscall"])

    -- Write Reals -------------------- NEEDS CHANGING POSSIBLY
    WriteValue PrintReal (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    move $f12, " ++ register, "    li $v0, 2", "    syscall"])

    -- Write String
    WriteValue PrintString (VarAtom name) -> do
      ensureNoLiveTemps state
      pure (state, ["    la $a0, " ++ name, "    li $v0, 4", "    syscall"])

    -- Write Char
    WriteValue PrintChar (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    move $a0, " ++ register, "    li $v0, 11", "    syscall"])

    -- WRITE STRING
    WriteStringLiteral _ -> do
      ensureNoLiveTemps state
      pure (state, ["    la $a0, " ++ stringLabel index, "    li $v0, 4", "    syscall"])

    -- WRITELN(faz \n para escrever uma linha em branco)
    WriteNewline -> do
      ensureNoLiveTemps state
      pure (state, ["    li $a0, 10", "    li $v0, 11", "    syscall"])

    -- LABEL
    Label name -> do
      ensureNoLiveTemps state
      pure (state, [name ++ ":"])

    -- GOTO
    Jump name -> do
      ensureNoLiveTemps state
      pure (state, ["    j " ++ name])

    -- IFFALSE atom GOTO label
    JumpIfFalse (TempAtom temp) name -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure
        ( state2,
          ["    beq " ++ register ++ ", $zero, " ++ name]
        )

-- carrega num, bool, var ou temp para um reg
loadAtomIntoRegister :: String -> Atom -> Either String [String]
loadAtomIntoRegister register (Number value) = do
  immediate <- mipsInteger value
  pure ["    li " ++ register ++ ", " ++ show immediate]
loadAtomIntoRegister register (Boolean value) =
  pure
    [ "    li "
        ++ register
        ++ ", "
        ++ if value then "1" else "0"
    ]
loadAtomIntoRegister register (VarAtom name) =
  pure ["    lw " ++ register ++ ", " ++ name]
loadAtomIntoRegister _ (TempAtom temp) =
  Left ("MIPS: unexpected temporary in Assign: " ++ temp)

instructionAtoms :: Instr -> [Atom]
instructionAtoms instruction =
  case instruction of
    Assign _ atom -> [atom]
    AssignBinOp _ left _ right -> [left, right]
    AssignUnOp _ _ operand -> [operand]
    StoreVar _ atom -> [atom]
    WriteValue printKind atom -> [atom]
    WriteStringLiteral _ -> []
    ReadVar _ -> []
    ReadLine -> []
    WriteNewline -> []
    Label _ -> []
    Jump _ -> []
    JumpIfFalse atom _ -> [atom]

instructionVariables :: Instr -> [Var]
instructionVariables instruction =
  [name | VarAtom name <- instructionAtoms instruction]
    ++ case instruction of
      StoreVar name _ -> [name]
      ReadVar name -> [name]
      _ -> []

stringLabel :: Int -> String
stringLabel index = "__string_" ++ show index

escapeMipsString :: String -> String
escapeMipsString = concatMap escape
  where
    escape '\\' = "\\\\"
    escape '"' = "\\\""
    escape '\n' = "\\n"
    escape '\r' = "\\r"
    escape '\t' = "\\t"
    escape character = [character]

-- escolhe instr MIPS
mipsOperator :: InstrBinOp -> String
mipsOperator operator =
  case operator of
    PLUS -> "add"
    MINUS -> "sub"
    DIV -> "div"
    MULT -> "mul"
    EQUAL -> "seq"
    NOT_EQUAL -> "sne"
    LESS_THAN -> "slt"
    LESS_EQUAL -> "sle"
    GREATER_THAN -> "sgt"
    GREATER_EQUAL -> "sge"
    AND -> "and"
    OR -> "or"

mipsUnOperator :: InstrUnOp -> String
mipsUnOperator operator =
  case operator of
    NOT -> "seq"

-- valida nums inteiros
mipsInteger :: Double -> Either String Integer
mipsInteger value
  | isNaN value || isInfinite value =
      Left "MIPS integer code generation cannot represent this number"
  | fromInteger integer /= value =
      Left "MIPS integer code generation only supports whole-number constants"
  | integer < -2147483648 || integer > 2147483647 =
      Left "MIPS integer constant is outside the 32-bit range"
  | otherwise = Right integer
  where
    integer = round value
