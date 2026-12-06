module INSTR where

import AST qualified
import Data.Char (ord)
import Data.List (nub)
import Numeric (showFFloat)
import SymbolTable (SymbolInfo (..), SymbolTable, Type (..), lookupSym, validateExpr, validateStatements)

type Temp = String

data PrintKind = PrintInt | PrintReal | PrintString | PrintChar
  deriving (Show, Eq)

data Instr
  = Assign Temp Atom -- VAR := atom
  | IntToReal Temp Temp
  | AssignBinOp Temp Atom InstrBinOp Atom -- VAR := atom binop atom
  | AssignUnOp Temp InstrUnOp Atom
  | StoreVar Var Atom
  | StoreStringLiteral Var String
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
    freeRegisters :: [String],
    freeFloatRegisters :: [String]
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
      freeRegisters = availableRegisters,
      freeFloatRegisters = availableFloatRegisters
    }

availableRegisters :: [String]
availableRegisters =
  [ "$t0",
    "$t1",
    "$t2",
    "$t3",
    "$t4",
    "$t5",
    "$t6",
    "$t7",
    "$t8",
    "$t9",
    "$s0",
    "$s1",
    "$s2",
    "$s3",
    "$s4",
    "$s5",
    "$s6",
    "$s7"
  ]

-- $f0 e $f12 ficam reservados para os syscalls (read/print real)

availableFloatRegisters :: [String]
availableFloatRegisters =
  ["$f1", "$f2", "$f3", "$f4", "$f5", "$f6", "$f7", "$f8", "$f9", "$f10", "$f11"]

isFloatReg :: String -> Bool
isFloatReg register = take 2 register == "$f"

-- temps reais chamam-se f1, f2, ...; os restantes t1, t2, ...
isRealTemp :: Temp -> Bool
isRealTemp temp = take 1 temp == "f"

-- obtém reg de um temp
lookupTempRegister :: RegState -> Temp -> Either String String
lookupTempRegister state temp =
  case lookup temp (tempRegisters state) of
    Just register -> Right register
    Nothing -> Left ("MIPS: temporary " ++ temp ++ " has no register") -- caso nao haja reg para o temp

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

-- reserva reg do tipo certo (float para temps reais, inteiro para os outros)
allocateRegisterFor :: Temp -> RegState -> Either String (String, RegState)
allocateRegisterFor temp state
  | isRealTemp temp =
      case freeFloatRegisters state of
        [] -> Left "MIPS: ran out of float registers"
        register : remaining ->
          Right (register, state {freeFloatRegisters = remaining})
  | otherwise = allocateRegister state

-- devolve um reg à lista certa
giveBack :: String -> RegState -> RegState
giveBack register state
  | isFloatReg register =
      state {freeFloatRegisters = register : freeFloatRegisters state}
  | otherwise =
      state {freeRegisters = register : freeRegisters state}

-- liberta reg qnd não precisamos de temp
releaseTempRegister :: Temp -> RegState -> Either String (String, RegState)
releaseTempRegister temp state =
  case lookup temp (tempRegisters state) of
    Nothing ->
      Left ("MIPS: cannot release unknown temporary " ++ temp)
    Just register ->
      Right
        ( register,
          giveBack
            register
            state {tempRegisters = filter ((/= temp) . fst) (tempRegisters state)}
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

-- compila uma expressão: devolve instr, o temp com o resultado e o tipo
compileExpr :: SymbolTable -> AST.Expr -> Either String ([Instr], Temp, Type)
compileExpr symbols expression = do
  (instructions, result, resultType, _) <- compileFrom symbols 1 expression
  pure (instructions, result, resultType)

-- verifica nomes com tabela de símbolos antes de compilar
compileExprChecked :: SymbolTable -> AST.Expr -> Either String ([Instr], Temp)
compileExprChecked symbols expression = do
  validateExpr symbols expression
  (instructions, resultTemp, _) <- compileExpr symbols expression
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
        IntToReal _ source -> validateAtom (TempAtom source)
        AssignBinOp _ left _ right ->
          validateAtom left >> validateAtom right
        AssignUnOp _ _ atom -> validateAtom atom
        StoreVar name atom ->
          requireVariable name >> validateAtom atom
        StoreStringLiteral name _ -> requireVariable name
        ReadVar name -> requireVariable name
        ReadLine -> Right ()
        WriteValue _ atom -> validateAtom atom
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

compileStatementsFrom :: Int -> SymbolTable -> [AST.Stmt] -> Either String ([Instr], Int)
compileStatementsFrom nextLabel symbols statements =
  case statements of
    [] -> Right ([], nextLabel)
    statement : remaining -> do
      (current, afterCurrent) <- compileStatementFrom symbols nextLabel statement
      (rest, afterRest) <- compileStatementsFrom afterCurrent symbols remaining
      pure (current ++ rest, afterRest)

-- trata atribuições, reads, writes, if e while
compileStatementFrom :: SymbolTable -> Int -> AST.Stmt -> Either String ([Instr], Int)
compileStatementFrom symbols nextLabel statement =
  case statement of
    AST.AssignStmt name (AST.StringExpr value) -> do
      target <-
        maybe
          (Left ("Undeclared variable '" ++ name ++ "'."))
          (Right . symType)
          (lookupSym name symbols)
      case target of
        TyString -> Right ([StoreStringLiteral name value], nextLabel)
        TyChar ->
          case value of
            [character] ->
              let temp = makeTemp TyChar 1
               in Right
                    ( [ Assign temp (Number (fromIntegral (ord character))),
                        StoreVar name (TempAtom temp)
                      ],
                      nextLabel
                    )
            _ -> Left ("Character variable '" ++ name ++ "' needs a one-character literal.")
        _ ->
          Left
            ( "Cannot assign a string literal to variable '"
                ++ name
                ++ "' of type "
                ++ typeName target
                ++ "."
            )
    AST.AssignStmt name expression -> do
      target <-
        maybe
          (Left ("Undeclared variable '" ++ name ++ "'."))
          (Right . symType)
          (lookupSym name symbols)
      (instructions, resultTemp, resultType, _) <- compileFrom symbols 1 expression
      if target == resultType
        then Right (instructions ++ [StoreVar name (TempAtom resultTemp)], nextLabel)
        else
          Left
            ( "Cannot assign a value of type "
                ++ typeName resultType
                ++ " to variable '"
                ++ name
                ++ "' of type "
                ++ typeName target
                ++ "."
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

typeName :: Type -> String
typeName ty =
  case ty of
    TyInt -> "integer"
    TyReal -> "real"
    TyBool -> "boolean"
    TyChar -> "char"
    TyString -> "string"
    _ -> show ty

-- a condição de if/while tem de ser booleana
compileCondition :: SymbolTable -> AST.Expr -> Either String ([Instr], Temp)
compileCondition symbols condition = do
  (instructions, resultTemp, resultType) <- compileExpr symbols condition
  if resultType == TyBool
    then Right (instructions, resultTemp)
    else Left ("Condition must be boolean, but it has type " ++ typeName resultType ++ ".")

compileIf ::
  Int ->
  SymbolTable ->
  AST.Expr ->
  [AST.Stmt] ->
  Maybe [AST.Stmt] ->
  Either String ([Instr], Int)
compileIf nextLabel symbols condition thenStatements elseStatements = do
  (conditionInstructions, conditionTemp) <- compileCondition symbols condition
  case elseStatements of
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
  (conditionInstructions, conditionTemp) <- compileCondition symbols condition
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

compileWriteArg :: SymbolTable -> AST.WriteArg -> Either String [Instr]
compileWriteArg symbols argument =
  case argument of
    AST.WriteExpr (AST.VariableExpr name)
      | Just (SymbolInfo TyString _) <- lookupSym name symbols ->
          Right [WriteValue PrintString (VarAtom name)]
    AST.WriteExpr (AST.StringExpr value) ->
      Right [WriteStringLiteral value]
    AST.WriteExpr expression -> do
      (instructions, resultTemp, resultType) <- compileExpr symbols expression
      pure (instructions ++ [WriteValue (printKindFor resultType) (TempAtom resultTemp)])
    AST.WriteStringLiteral value ->
      Right [WriteStringLiteral value]
    -- x:larg:dec -> a formatação é ignorada, escreve o valor normalmente
    AST.WriteFormat expression _ _ ->
      compileWriteArg symbols (AST.WriteExpr expression)

printKindFor :: Type -> PrintKind
printKindFor ty =
  case ty of
    TyReal -> PrintReal
    TyChar -> PrintChar
    _ -> PrintInt

-- temps reais chamam-se f<n>, os outros t<n>
makeTemp :: Type -> Int -> Temp
makeTemp TyReal number = "f" ++ show number
makeTemp _ number = "t" ++ show number

-- compila árvore recursivamente, recebe prox num do temp e devolve instr geradas,
-- o temp com resultado, o tipo do resultado e o prox num
compileFrom :: SymbolTable -> Int -> AST.Expr -> Either String ([Instr], Temp, Type, Int)
compileFrom symbols nextTemp expression =
  case expression of
    AST.IntExpr value ->
      let temp = makeTemp TyInt nextTemp
       in Right ([Assign temp (Number (fromInteger value))], temp, TyInt, nextTemp + 1)
    AST.RealExpr value ->
      let temp = makeTemp TyReal nextTemp
       in Right ([Assign temp (Number value)], temp, TyReal, nextTemp + 1)
    AST.StringExpr _ ->
      Left "String literals can only be assigned to string/char variables or written."
    AST.BooleanExpr value ->
      let temp = makeTemp TyBool nextTemp
       in Right ([Assign temp (Boolean value)], temp, TyBool, nextTemp + 1)
    AST.VariableExpr name ->
      case lookupSym name symbols of
        Nothing -> Left ("Undeclared variable '" ++ name ++ "'.")
        Just (SymbolInfo TyString _) ->
          Left ("String variable '" ++ name ++ "' cannot be used in an expression.")
        Just info ->
          let temp = makeTemp (symType info) nextTemp
           in Right ([Assign temp (VarAtom name)], temp, symType info, nextTemp + 1)
    AST.UnaryExpr operator operand -> do
      (operandInstructions, operandTemp, operandType, afterOperand) <-
        compileFrom symbols nextTemp operand
      if operandType /= TyBool
        then Left "'not' needs a boolean operand."
        else
          let resultTemp = makeTemp TyBool afterOperand
              instruction =
                AssignUnOp resultTemp (toInstrUnOp operator) (TempAtom operandTemp)
           in Right (operandInstructions ++ [instruction], resultTemp, TyBool, afterOperand + 1)
    AST.BinaryExpr operator left right -> do
      (leftInstructions, leftTemp, leftType, afterLeft) <-
        compileFrom symbols nextTemp left
      (rightInstructions, rightTemp, rightType, afterRight) <-
        compileFrom symbols afterLeft right
      let numeric ty = ty == TyInt || ty == TyReal
          isArith = operator `elem` [AST.Add, AST.Subtract, AST.Multiply, AST.Divide]
          isLogic = operator `elem` [AST.And, AST.Or]
          isIntegerDivision =
            operator == AST.Divide && leftType == TyInt && rightType == TyInt
      resultType <-
        if isLogic
          then
            if leftType == TyBool && rightType == TyBool
              then Right TyBool
              else Left "'and'/'or' need boolean operands."
          else
            if leftType /= rightType
              then
                Left
                  ( "Type error: cannot combine "
                      ++ typeName leftType
                      ++ " with "
                      ++ typeName rightType
                      ++ " (no implicit conversion)."
                  )
              else
                if isIntegerDivision
                  then Right TyReal
                  else
                    if isArith
                      then
                        if numeric leftType
                          then Right leftType
                          else Left ("Arithmetic needs numeric operands, not " ++ typeName leftType ++ ".")
                      else
                        if leftType `elem` [TyInt, TyReal, TyBool, TyChar]
                          then Right TyBool
                          else Left ("Cannot compare values of type " ++ typeName leftType ++ ".")
      let (leftOperandTemp, rightOperandTemp, conversions, afterConversions) =
            if isIntegerDivision
              then
                let leftRealTemp = makeTemp TyReal afterRight
                    rightRealTemp = makeTemp TyReal (afterRight + 1)
                 in ( leftRealTemp,
                      rightRealTemp,
                      [IntToReal leftRealTemp leftTemp, IntToReal rightRealTemp rightTemp],
                      afterRight + 2
                    )
              else (leftTemp, rightTemp, [], afterRight)
          resultTemp = makeTemp resultType afterConversions
          instruction =
            AssignBinOp
              resultTemp
              (TempAtom leftOperandTemp)
              (toInstrBinOp operator)
              (TempAtom rightOperandTemp)
      Right
        ( leftInstructions ++ rightInstructions ++ conversions ++ [instruction],
          resultTemp,
          resultType,
          afterConversions + 1
        )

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
    IntToReal destination source ->
      destination ++ " := intToReal " ++ source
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
    StoreStringLiteral name value ->
      name ++ " := " ++ show value
    ReadVar name ->
      "read " ++ name
    ReadLine ->
      "readline"
    WriteValue _ atom ->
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
  translated <- translateInstructions declaredVariables instructions -- handles reg aloc. and translates entire instruction list
  let variables = nub (map fst declaredVariables ++ concatMap instructionVariables instructions)
      stringConstants =
        [ stringLabel index ++ ": .asciiz \"" ++ escapeMipsString value ++ "\""
        | (index, WriteStringLiteral value) <- zip [0 ..] instructions
        ]
      assignedStringConstants =
        [ assignedStringLabel index ++ ": .asciiz \"" ++ escapeMipsString value ++ "\""
        | (index, StoreStringLiteral _ value) <- zip [0 ..] instructions
        ]
      floatConstants =
        [ floatConstantLabel index ++ ": .float " ++ showFFloat Nothing value ""
        | (index, Assign destination (Number value)) <- zip [0 ..] instructions,
          isRealTemp destination
        ]
      dataSection =
        [".data", ".align 2"]
          ++ map (variableStorage declaredVariables) variables
          ++ stringConstants
          ++ assignedStringConstants
          ++ floatConstants
      textSection = ["", ".text", ".globl main", "main:"]
      endSection = ["    li $v0, 10", "    syscall"]
  pure (unlines (dataSection ++ textSection ++ translated ++ endSection))

variableStorage :: [(Var, AST.PascalType)] -> Var -> String
variableStorage declaredVariables name =
  case lookup name declaredVariables of
    Just AST.StringType -> name ++ ": .space " ++ show stringBufferSize
    Just AST.RealType -> name ++ ": .float 0.0"
    _ -> name ++ ": .space 4"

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

isCompareOp :: InstrBinOp -> Bool
isCompareOp operator =
  operator `elem` [EQUAL, NOT_EQUAL, LESS_THAN, LESS_EQUAL, GREATER_THAN, GREATER_EQUAL]

floatArithOp :: InstrBinOp -> Either String String
floatArithOp operator =
  case operator of
    PLUS -> Right "add.s"
    MINUS -> Right "sub.s"
    MULT -> Right "mul.s"
    DIV -> Right "div.s"
    _ -> Left ("MIPS: operator " ++ show operator ++ " is not valid on reals")

-- (instr de comparação, operando 1, operando 2, branch quando o resultado é VERDADEIRO)
floatCompareParts :: InstrBinOp -> String -> String -> Either String (String, String, String, String)
floatCompareParts operator l r =
  case operator of
    EQUAL -> Right ("c.eq.s", l, r, "bc1t")
    NOT_EQUAL -> Right ("c.eq.s", l, r, "bc1f")
    LESS_THAN -> Right ("c.lt.s", l, r, "bc1t")
    LESS_EQUAL -> Right ("c.le.s", l, r, "bc1t")
    GREATER_THAN -> Right ("c.lt.s", r, l, "bc1t")
    GREATER_EQUAL -> Right ("c.le.s", r, l, "bc1t")
    _ -> Left "MIPS: not a comparison operator"

translateSingleInstr :: [(Var, AST.PascalType)] -> RegState -> Int -> Instr -> Either String (RegState, [String])
translateSingleInstr declaredVariables state index instruction =
  case instruction of
    -- VAR := atom
    Assign destination atom -> do
      (register, state1) <- allocateRegisterFor destination state
      load <-
        case atom of
          Number _
            | isFloatReg register ->
                Right ["    l.s " ++ register ++ ", " ++ floatConstantLabel index]
          _ -> loadAtomIntoRegister register atom
      let state2 = bindTempRegister destination register state1
      pure (state2, load)
    IntToReal destination sourceTemp -> do
      (sourceRegister, state1) <- releaseTempRegister sourceTemp state
      if isFloatReg sourceRegister
        then Left "MIPS: expected an integer register for int-to-real conversion"
        else do
          (destinationRegister, state2) <- allocateRegisterFor destination state1
          let state3 = bindTempRegister destination destinationRegister state2
          pure
            ( state3,
              [ "    mtc1 " ++ sourceRegister ++ ", " ++ destinationRegister,
                "    cvt.s.w " ++ destinationRegister ++ ", " ++ destinationRegister
              ]
            )

    -- VAR := atom binop atom
    AssignBinOp destination (TempAtom leftTemp) operator (TempAtom rightTemp) -> do
      leftRegister <- lookupTempRegister state leftTemp
      rightRegister <- lookupTempRegister state rightTemp
      let remainingTemps =
            filter (\(temp, _) -> temp /= leftTemp && temp /= rightTemp) (tempRegisters state)
      if leftRegister == rightRegister
        then Left "MIPS: two live temporaries share a register"
        else
          if not (isFloatReg leftRegister)
            then do
              -- inteiros: resultado fica no reg esquerdo, reg direito é libertado
              let state2 =
                    giveBack
                      rightRegister
                      state {tempRegisters = (destination, leftRegister) : remainingTemps}
              pure
                ( state2,
                  [ "    "
                      ++ mipsOperator operator
                      ++ " "
                      ++ leftRegister
                      ++ ", "
                      ++ leftRegister
                      ++ ", "
                      ++ rightRegister
                  ]
                )
            else
              if isCompareOp operator
                then do
                  -- comparação de reais: o resultado é um INTEIRO (0/1) num reg inteiro
                  (resultRegister, state1) <- allocateRegister state
                  (compareInstr, a, b, branch) <- floatCompareParts operator leftRegister rightRegister
                  let state2 =
                        giveBack
                          rightRegister
                          ( giveBack
                              leftRegister
                              state1 {tempRegisters = (destination, resultRegister) : remainingTemps}
                          )
                      doneLabel = "_fcmp_" ++ show index
                  pure
                    ( state2,
                      [ "    " ++ compareInstr ++ " " ++ a ++ ", " ++ b,
                        "    li " ++ resultRegister ++ ", 1",
                        "    " ++ branch ++ " " ++ doneLabel,
                        "    li " ++ resultRegister ++ ", 0",
                        doneLabel ++ ":"
                      ]
                    )
                else do
                  -- aritmética real: resultado fica no reg esquerdo
                  floatOp <- floatArithOp operator
                  let state2 =
                        giveBack
                          rightRegister
                          state {tempRegisters = (destination, leftRegister) : remainingTemps}
                  pure
                    ( state2,
                      [ "    "
                          ++ floatOp
                          ++ " "
                          ++ leftRegister
                          ++ ", "
                          ++ leftRegister
                          ++ ", "
                          ++ rightRegister
                      ]
                    )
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
      let storeOp = if isFloatReg register then "s.s" else "sw"
      pure (state2, ["    " ++ storeOp ++ " " ++ register ++ ", " ++ name])
    StoreStringLiteral name value -> do
      ensureNoLiveTemps state
      if length value >= stringBufferSize
        then Left ("MIPS: string literal assigned to '" ++ name ++ "' exceeds the buffer size.")
        else
          let copyLabel = "_copy_string_" ++ show index
              doneLabel = "_copy_string_done_" ++ show index
           in pure
                ( state,
                  [ "    la $t0, " ++ name,
                    "    la $t1, " ++ assignedStringLabel index,
                    copyLabel ++ ":",
                    "    lb $t2, 0($t1)",
                    "    sb $t2, 0($t0)",
                    "    beq $t2, $zero, " ++ doneLabel,
                    "    addi $t0, $t0, 1",
                    "    addi $t1, $t1, 1",
                    "    j " ++ copyLabel,
                    doneLabel ++ ":"
                  ]
                )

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
        Just AST.CharType ->
          let flushLabel = "_read_char_flush_" ++ show index
              doneLabel = "_read_char_done_" ++ show index
           in pure
                ( state,
                  [ "    li $v0, 12",
                    "    syscall",
                    "    sw $v0, " ++ name,
                    "    li $t0, 10",
                    "    beq $v0, $t0, " ++ doneLabel,
                    flushLabel ++ ":",
                    "    li $v0, 12",
                    "    syscall",
                    "    bne $v0, $t0, " ++ flushLabel,
                    doneLabel ++ ":"
                  ]
                )
        Just AST.RealType ->
          pure (state, ["    li $v0, 6", "    syscall", "    s.s $f0, " ++ name])
        _ ->
          pure (state, ["    li $v0, 5", "    syscall", "    sw $v0, " ++ name])

    -- READLINE
    ReadLine -> do
      ensureNoLiveTemps state
      let loopLabel = "_readline_" ++ show index
      pure (state, [loopLabel ++ ":", "    li $v0, 12", "    syscall", "    li $t0, 10", "    bne $v0, $t0, " ++ loopLabel])

    -- WRITE atom(passado a $a0 para executar syscall)
    WriteValue PrintInt (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    move $a0, " ++ register, "    li $v0, 1", "    syscall"])
    WriteValue PrintChar (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    move $a0, " ++ register, "    li $v0, 11", "    syscall"])
    WriteValue PrintReal (TempAtom temp) -> do
      (register, state2) <- releaseTempRegister temp state
      ensureNoLiveTemps state2
      pure (state2, ["    mov.s $f12, " ++ register, "    li $v0, 2", "    syscall"])
    WriteValue PrintString (VarAtom name) -> do
      ensureNoLiveTemps state
      pure (state, ["    la $a0, " ++ name, "    li $v0, 4", "    syscall"])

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
    other -> Left ("MIPS: unsupported instruction " ++ show other)

-- carrega num, bool, var ou temp para um reg (inteiro ou float, conforme o reg)
loadAtomIntoRegister :: String -> Atom -> Either String [String]
loadAtomIntoRegister register (Number value)
  | otherwise = do
      immediate <- mipsInteger value
      pure ["    li " ++ register ++ ", " ++ show immediate]
loadAtomIntoRegister register (Boolean value) =
  pure
    [ "    li "
        ++ register
        ++ ", "
        ++ if value then "1" else "0"
    ]
loadAtomIntoRegister register (VarAtom name)
  | isFloatReg register = pure ["    l.s " ++ register ++ ", " ++ name]
  | otherwise = pure ["    lw " ++ register ++ ", " ++ name]
loadAtomIntoRegister _ (TempAtom temp) =
  Left ("MIPS: unexpected temporary in Assign: " ++ temp)

instructionAtoms :: Instr -> [Atom]
instructionAtoms instruction =
  case instruction of
    Assign _ atom -> [atom]
    IntToReal _ source -> [TempAtom source]
    AssignBinOp _ left _ right -> [left, right]
    AssignUnOp _ _ operand -> [operand]
    StoreVar _ atom -> [atom]
    StoreStringLiteral _ _ -> []
    WriteValue _ atom -> [atom]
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
      StoreStringLiteral name _ -> [name]
      ReadVar name -> [name]
      _ -> []

stringLabel :: Int -> String
stringLabel index = "__string_" ++ show index

floatConstantLabel :: Int -> String
floatConstantLabel index = "__float_constant_" ++ show index

assignedStringLabel :: Int -> String
assignedStringLabel index = "__assigned_string_" ++ show index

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