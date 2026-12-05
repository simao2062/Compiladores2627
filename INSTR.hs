module INSTR where

import Data.List (nub)
import qualified AST
import SymbolTable (SymbolTable, lookupSym, validateExpr, validateStatements)

type Temp = String

data Instr
    = Assign Temp Atom                  --VAR := atom
    | AssignBinOp Temp Atom InstrBinOp Atom  --VAR := atom binop atom
    | AssignUnOp Temp InstrUnOp Atom
    | StoreVar Var Atom
    | ReadVar Var
    | ReadLine
    | WriteValue Atom
    | WriteString String
    | WriteNewline
    | Label String
    | Jump String
    | JumpIfFalse Atom String
    deriving (Show, Eq)

data Atom  --pode ser variável ou num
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
    { tempRegisters :: [(Temp, String)]
    , freeRegisters :: [String]
    } deriving (Show, Eq)

initialRegState :: RegState
initialRegState = RegState
    { tempRegisters = []
    , freeRegisters =
        [ "$t0", "$t1", "$t2", "$t3", "$t4"
        , "$t5", "$t6", "$t7", "$t8", "$t9"
        , "$s0", "$s1", "$s2", "$s3"
        , "$s4", "$s5", "$s6", "$s7"
        ]
    }

--inicia num e devolve instr e o temp final que guarda o res
compileExpr :: AST.Expr -> ([Instr], Temp)
compileExpr expression =
    let (instructions, result, _) = compileFrom 1 expression
    in (instructions, result)

--verifica nomes com tabela de símbolos antes de compilar
compileExprChecked :: SymbolTable -> AST.Expr -> Either String ([Instr], Temp)
compileExprChecked symbols expression = do
    validateExpr symbols expression
    let (instructions, resultTemp) = compileExpr expression
    validateInstructions symbols instructions
    pure (instructions, resultTemp)

compileStatements :: [AST.Stmt] -> Either String [Instr]
compileStatements statements = fst <$> compileStatementsFrom 1 statements

compileStatementsChecked :: SymbolTable -> [AST.Stmt] -> Either String [Instr]
compileStatementsChecked symbols statements = do
    validateStatements symbols statements
    instructions <- compileStatements statements
    validateInstructions symbols instructions
    pure instructions

--valida instrucoes geradas, vê se variáveis existem na tabela de símbolos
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
            WriteValue atom -> validateAtom atom
            WriteString _ -> Right ()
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

--trata atribuições, reads e writes
compileStatement :: AST.Stmt -> Either String [Instr]
compileStatement statement = fst <$> compileStatementFrom 1 statement

compileStatementsFrom :: Int -> [AST.Stmt] -> Either String ([Instr], Int)
compileStatementsFrom nextLabel statements =
    case statements of
        [] -> Right ([], nextLabel)
        statement : remaining -> do
            (current, afterCurrent) <- compileStatementFrom nextLabel statement
            (rest, afterRest) <- compileStatementsFrom afterCurrent remaining
            pure (current ++ rest, afterRest)

compileStatementFrom :: Int -> AST.Stmt -> Either String ([Instr], Int)
compileStatementFrom nextLabel statement =
    case statement of
        AST.AssignStmt name expression ->
            let (instructions, resultTemp) = compileExpr expression
            in Right
                ( instructions ++ [StoreVar name (TempAtom resultTemp)]
                , nextLabel
                )
        AST.ReadStmt names ->
            Right (map ReadVar names, nextLabel)
        AST.ReadLineStmt ->
            Right ([ReadLine], nextLabel)
        AST.WriteStmt arguments ->
            (\instructions -> (instructions, nextLabel)) <$> compileWriteArgs arguments
        AST.WriteLineStmt arguments ->
            (\instructions ->
                (instructions ++ [WriteNewline], nextLabel))
                <$> compileWriteArgs arguments
        AST.BlockStmt statements ->
            compileStatementsFrom nextLabel statements
        AST.IfStmt condition thenStatements elseStatements ->
            compileIf nextLabel condition thenStatements elseStatements
        AST.WhileStmt condition body ->
            compileWhile nextLabel condition body

compileIf
    :: Int
    -> AST.Expr
    -> [AST.Stmt]
    -> Maybe [AST.Stmt]
    -> Either String ([Instr], Int)
compileIf nextLabel condition thenStatements elseStatements =
    let (conditionInstructions, conditionTemp) = compileExpr condition
    in case elseStatements of
        Nothing -> do
            (thenInstructions, afterThen) <-
                compileStatementsFrom (nextLabel + 1) thenStatements
            let endLabel = makeLabel nextLabel "if_end"
            pure
                ( conditionInstructions
                    ++ [JumpIfFalse (TempAtom conditionTemp) endLabel]
                    ++ thenInstructions
                    ++ [Label endLabel]
                , afterThen
                )
        Just elseBody -> do
            let elseLabel = makeLabel nextLabel "if_else"
                endLabel = makeLabel (nextLabel + 1) "if_end"
            (thenInstructions, afterThen) <-
                compileStatementsFrom (nextLabel + 2) thenStatements
            (elseInstructions, afterElse) <-
                compileStatementsFrom afterThen elseBody
            pure
                ( conditionInstructions
                    ++ [JumpIfFalse (TempAtom conditionTemp) elseLabel]
                    ++ thenInstructions
                    ++ [Jump endLabel, Label elseLabel]
                    ++ elseInstructions
                    ++ [Label endLabel]
                , afterElse
                )

--gerador marca início do ciclo, avalia condição em cada iteração e salta para o fim quando é falsa
compileWhile :: Int -> AST.Expr -> [AST.Stmt] -> Either String ([Instr], Int)
compileWhile nextLabel condition body = do
    let startLabel = makeLabel nextLabel "while_start"
        endLabel = makeLabel (nextLabel + 1) "while_end"
        (conditionInstructions, conditionTemp) = compileExpr condition
    (bodyInstructions, afterBody) <-
        compileStatementsFrom (nextLabel + 2) body
    pure
        ( [Label startLabel]
            ++ conditionInstructions
            ++ [JumpIfFalse (TempAtom conditionTemp) endLabel]
            ++ bodyInstructions
            ++ [Jump startLabel, Label endLabel]
        , afterBody
        )

makeLabel :: Int -> String -> String
makeLabel number category = "__" ++ category ++ "_" ++ show number

--compila cada arg do write/writeln
compileWriteArgs :: [AST.WriteArg] -> Either String [Instr]
compileWriteArgs = fmap concat . mapM compileWriteArg

compileWriteArg :: AST.WriteArg -> Either String [Instr]
compileWriteArg argument =
    case argument of
        AST.WriteExpr expression ->
            let (instructions, resultTemp) = compileExpr expression
            in Right (instructions ++ [WriteValue (TempAtom resultTemp)])
        AST.WriteString value ->
            Right [WriteString value]
        AST.WriteFormat _ _ _ ->
            Left "Formatted write arguments are not supported by the integer MIPS backend."

--compila árvore recursivamente, recebe prox num do temp e devolve instr geradas, o temp com resultado e prox num
compileFrom :: Int -> AST.Expr -> ([Instr], Temp, Int)
compileFrom nextTemp expression =
    case expression of
        AST.NumberExpr value ->
            let temp = makeTemp nextTemp
            in ([Assign temp (Number value)], temp, nextTemp + 1) --cria instr pra numeros como t1 := 2.0
        AST.BooleanExpr value ->
            let temp = makeTemp nextTemp
            in ([Assign temp (Boolean value)], temp, nextTemp + 1)
        AST.VariableExpr name ->
            let temp = makeTemp nextTemp
            in ([Assign temp (VarAtom name)], temp, nextTemp + 1) --cria instr para variavel como t2 := x
        AST.UnaryExpr operator operand ->
            let (operandInstructions, operandTemp, afterOperand) =
                    compileFrom nextTemp operand
                resultTemp = makeTemp afterOperand
                instruction =
                    AssignUnOp resultTemp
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
                    AssignBinOp resultTemp
                        (TempAtom leftTemp)
                        (toInstrBinOp operator)
                        (TempAtom rightTemp)
            in ( leftInstructions ++ rightInstructions ++ [instruction]  --compila operandos e cria a instr que combina left e right instr
               , resultTemp
               , afterRight + 1
               )

--o temp é só o t + um num (transforma 4 em t4)
makeTemp :: Int -> Temp
makeTemp number = "t" ++ show number


--------------------- Converter e imprimir instruções ---------------------


--converte ops da AST para ops das Instr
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

--formata as Instr para imprimir
renderInstr :: Instr -> String
renderInstr instruction =
    case instruction of
        Assign destination atom ->
            destination ++ " := " ++ renderAtom atom
        AssignBinOp destination left operator right ->
            destination ++ " := " ++ renderAtom left
                ++ " " ++ renderInstrBinOp operator
                ++ " " ++ renderAtom right
        AssignUnOp destination operator operand ->
            destination ++ " := " ++ renderInstrUnOp operator
                ++ " " ++ renderAtom operand
        StoreVar name atom ->
            name ++ " := " ++ renderAtom atom
        ReadVar name ->
            "read " ++ name
        ReadLine ->
            "readline"
        WriteValue atom ->
            "write " ++ renderAtom atom
        WriteString value ->
            "write " ++ show value
        WriteNewline ->
            "writeln"
        Label name ->
            name ++ ":"
        Jump name ->
            "goto " ++ name
        JumpIfFalse atom name ->
            "ifFalse " ++ renderAtom atom ++ " goto " ++ name

--formata os Atoms para imprimir
renderAtom :: Atom -> String
renderAtom atom =
    case atom of
        VarAtom name -> name
        TempAtom temp -> temp
        Number value -> show value
        Boolean value -> if value then "true" else "false"

--formata os ops das Instr para imprimir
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


--------------------- CRIAÇAO DO CODIGO EM MIPS (não otimizado) ---------------------


--escreve assembly num ficheiro
printMIPS :: FilePath -> [Instr] -> IO ()
printMIPS = printMIPSWithVariables []

printMIPSWithVariables :: [Var] -> FilePath -> [Instr] -> IO ()
printMIPSWithVariables variables filePath instructions =
    case generateMIPSWithVariables variables instructions of
        Left message -> ioError (userError message)
        Right source -> writeFile filePath source

--constrói texto MIPS completo(dados, temp e cód de saída)
generateMIPS :: [Instr] -> Either String String
generateMIPS = generateMIPSWithVariables []




generateMIPSWithVariables :: [Var] -> [Instr] -> Either String String
generateMIPSWithVariables declaredVariables instructions = do
    translated <- mapM
        (\(index, instruction) -> translateInstr tempOffsets index instruction)
        (zip [0 ..] instructions)
    let variables = nub (declaredVariables ++ concatMap instructionVariables instructions)
        stringConstants =
            [ stringLabel index ++ ": .asciiz \"" ++ escapeMipsString value ++ "\""
            | (index, WriteString value) <- zip [0 ..] instructions
            ]
        frameSize = alignToEight (8 + 4 * length destinations)
        dataSection =
            [".data", ".align 2"]
                ++ map (++ ": .space 4") variables
                ++ stringConstants
        textSection =
            [ ""
            , ".text"
            , ".globl main"
            , "main:"
            , "    addiu $sp, $sp, -" ++ show frameSize
            , "    sw $fp, " ++ show (frameSize - 4) ++ "($sp)"
            , "    sw $ra, " ++ show (frameSize - 8) ++ "($sp)"
            , "    addiu $fp, $sp, " ++ show frameSize
            ]
        endSection =
            [ "    move $sp, $fp"
            , "    lw $ra, -8($sp)"
            , "    lw $t3, -4($sp)"
            , "    move $fp, $t3"
            , "    li $v0, 10"
            , "    syscall"
            ]
    pure (unlines (dataSection ++ textSection ++ concat translated ++ endSection))
  where
    destinations = [temp | Just temp <- map instructionDestination instructions]
    tempNames = nub destinations
    frameSize = alignToEight (8 + 4 * length tempNames)
    tempOffsets =
        [ (temp, -12 - 4 * index)
        | (temp, index) <- zip tempNames [0 ..]
        ]

--traduz instr intermédia
translateInstr :: [(Temp, Int)] -> Int -> Instr -> Either String [String]
translateInstr tempOffsets index instruction =
    case instruction of
        Assign destination atom -> do
            destinationOffset <- lookupTempOffset tempOffsets destination
            load <- loadAtom tempOffsets "$t0" atom
            pure (load ++ ["    sw $t0"])
        AssignBinOp destination left operator right -> do
            destinationOffset <- lookupTempOffset tempOffsets destination
            loadLeft <- loadAtom tempOffsets "$t0" left
            loadRight <- loadAtom tempOffsets "$t1" right
            pure
                ( loadLeft
                    ++ loadRight
                    ++ [ "    " ++ mipsOperator operator ++ " $t2, $t0, $t1"
                       , "    sw $t2"]  
                )
        AssignUnOp destination operator operand -> do
            destinationOffset <- lookupTempOffset tempOffsets destination
            load <- loadAtom tempOffsets "$t0" operand
            pure
                ( load
                    ++ [ "    " ++ mipsUnOperator operator ++ " $t2, $t0, $zero"
                       , "    sw $t2"]
                )
        StoreVar name atom -> do
            load <- loadAtom tempOffsets "$t0" atom
            pure (load ++ ["    sw $t0, " ++ name])
        ReadVar name ->
            pure
                [ "    li $v0, 5"
                , "    syscall"
                , "    sw $v0, " ++ name
                ]
        ReadLine ->
            let loopLabel = "_readline_" ++ show index
            in pure
                [ loopLabel ++ ":"
                , "    li $v0, 12"
                , "    syscall"
                , "    li $t0, 10"
                , "    bne $v0, $t0, " ++ loopLabel
                ]
        WriteValue atom -> do
            load <- loadAtom tempOffsets "$t0" atom
            pure
                ( load
                    ++ [ "    move $a0, $t0"
                       , "    li $v0, 1"
                       , "    syscall"
                       ]
                )
        WriteString _ ->
            pure
                [ "    la $a0, " ++ stringLabel index
                , "    li $v0, 4"
                , "    syscall"
                ]
        WriteNewline ->
            pure
                [ "    li $a0, 10"
                , "    li $v0, 11"
                , "    syscall"
                ]
        Label name ->
            pure [name ++ ":"]
        Jump name ->
            pure ["    j " ++ name]
        JumpIfFalse atom name -> do
            load <- loadAtom tempOffsets "$t0" atom
            pure (load ++ ["    beq $t0, $zero, " ++ name])

--carrega num, bool, var ou temp para um reg
loadAtom :: [(Temp, Int)] -> String -> Atom -> Either String [String]
loadAtom _ register (Number value) = do
    immediate <- mipsInteger value
    pure ["    li " ++ register ++ ", " ++ show immediate]
loadAtom _ register (Boolean value) =
    pure ["    li " ++ register ++ ", " ++ if value then "1" else "0"]
loadAtom _ register (VarAtom name) =
    pure ["    lw " ++ register ++ ", " ++ name]
loadAtom tempOffsets register (TempAtom temp) = do
    offset <- lookupTempOffset tempOffsets temp
    pure ["    lw " ++ register ++ ", " ++ show offset ++ "($fp)"]

--encontra pos de um temp na stack
lookupTempOffset :: [(Temp, Int)] -> Temp -> Either String Int
lookupTempOffset tempOffsets temp =
    case lookup temp tempOffsets of
        Just offset -> Right offset
        Nothing -> Left ("MIPS: temporary " ++ temp ++ " has no stack slot")

--ajuda a ver temps e vars usados
instructionDestination :: Instr -> Maybe Temp
instructionDestination instruction =
    case instruction of
        Assign destination _ -> Just destination
        AssignBinOp destination _ _ _ -> Just destination
        AssignUnOp destination _ _ -> Just destination
        _ -> Nothing

instructionAtoms :: Instr -> [Atom]
instructionAtoms instruction =
    case instruction of
        Assign _ atom -> [atom]
        AssignBinOp _ left _ right -> [left, right]
        AssignUnOp _ _ operand -> [operand]
        StoreVar _ atom -> [atom]
        WriteValue atom -> [atom]
        WriteString _ -> []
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

--escolhe instr MIPS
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

--valida nums inteiros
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

alignToEight :: Int -> Int
alignToEight bytes = ((bytes + 7) `div` 8) * 8