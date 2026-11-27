module INSTR where

import Data.List (nub)
import qualified AST

type Temp = String

data Instr
    = Assign Temp Atom                  --VAR := atom
    | AssignBinOp Temp Atom InstrBinOp Atom  --VAR := atom binop atom
    deriving (Show, Eq)

data Atom  --pode ser variável ou num
    = VarAtom Var
    | TempAtom Temp
    | Number Double
    deriving (Show, Eq)

type Var = String

data InstrBinOp
    = PLUS
    | MINUS
    | DIV
    | MULT
    deriving (Show, Eq)

--inicia num e devolve instr e o temp final
compileExpr :: AST.Expr -> ([Instr], Temp)
compileExpr expression =
    let (instructions, result, _) = compileFrom 1 expression
    in (instructions, result)

--compila árvore recursivamente, recebe prox num do temp e devolve instr geradas, o temp com resultado e prox num
compileFrom :: Int -> AST.Expr -> ([Instr], Temp, Int)
compileFrom nextTemp expression =
    case expression of
        AST.NumberExpr value ->
            let temp = makeTemp nextTemp
            in ([Assign temp (Number value)], temp, nextTemp + 1) --cria instr pra numeros como t1 := 2.0
        AST.VariableExpr name ->
            let temp = makeTemp nextTemp
            in ([Assign temp (VarAtom name)], temp, nextTemp + 1) --cria instr para variavel como t2 := x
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

--converte ops da AST para ops das Instr
toInstrBinOp :: AST.BinOp -> InstrBinOp
toInstrBinOp operator =
    case operator of
        AST.Add -> PLUS
        AST.Subtract -> MINUS
        AST.Divide -> DIV
        AST.Multiply -> MULT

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

--formata os Atoms para imprimir
renderAtom :: Atom -> String
renderAtom atom =
    case atom of
        VarAtom name -> name
        TempAtom temp -> temp
        Number value -> show value

--formata os ops das Instr para imprimir
renderInstrBinOp :: InstrBinOp -> String
renderInstrBinOp operator =
    case operator of
        PLUS -> "+"
        MINUS -> "-"
        DIV -> "/"
        MULT -> "*"


--------------------- CRIAÇAO DO CODIGO EM MIPS (não otimizado, s. aloc. registos) ---------------------


printMIPS :: FilePath -> [Instr] -> IO ()
printMIPS filePath instructions =
    case generateMIPS instructions of
        Left message -> ioError (userError message)
        Right source -> writeFile filePath source

generateMIPS :: [Instr] -> Either String String
generateMIPS instructions = do
    translated <- mapM (translateInstr tempOffsets) instructions
    let variables = nub
            [ name
            | instruction <- instructions
            , atom <- instructionAtoms instruction
            , VarAtom name <- [atom]
            ]
        frameSize = alignToEight (8 + 4 * length destinations)
        dataSection =
            [".data", ".align 2"]
                ++ map (++ ": .space 4") variables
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
    destinations = map instructionDestination instructions
    tempOffsets =
        [ (temp, -12 - 4 * index)
        | (temp, index) <- zip destinations [0 ..]
        ]

translateInstr :: [(Temp, Int)] -> Instr -> Either String [String]
translateInstr tempOffsets instruction =
    case instruction of
        Assign destination atom -> do
            destinationOffset <- lookupTempOffset tempOffsets destination
            load <- loadAtom tempOffsets "$t0" atom
            pure (load ++ ["    sw $t0, " ++ show destinationOffset ++ "($fp)"])
        AssignBinOp destination left operator right -> do
            destinationOffset <- lookupTempOffset tempOffsets destination
            loadLeft <- loadAtom tempOffsets "$t0" left
            loadRight <- loadAtom tempOffsets "$t1" right
            pure
                ( loadLeft
                    ++ loadRight
                    ++ [ "    " ++ mipsOperator operator ++ " $t2, $t0, $t1"
                       , "    sw $t2, " ++ show destinationOffset ++ "($fp)"
                       ]
                )

loadAtom :: [(Temp, Int)] -> String -> Atom -> Either String [String]
loadAtom _ register (Number value) = do
    immediate <- mipsInteger value
    pure ["    li " ++ register ++ ", " ++ show immediate]
loadAtom _ register (VarAtom name) =
    pure ["    lw " ++ register ++ ", " ++ name]
loadAtom tempOffsets register (TempAtom temp) = do
    offset <- lookupTempOffset tempOffsets temp
    pure ["    lw " ++ register ++ ", " ++ show offset ++ "($fp)"]

lookupTempOffset :: [(Temp, Int)] -> Temp -> Either String Int
lookupTempOffset tempOffsets temp =
    case lookup temp tempOffsets of
        Just offset -> Right offset
        Nothing -> Left ("MIPS: temporary " ++ temp ++ " has no stack slot")

instructionDestination :: Instr -> Temp
instructionDestination instruction =
    case instruction of
        Assign destination _ -> destination
        AssignBinOp destination _ _ _ -> destination

instructionAtoms :: Instr -> [Atom]
instructionAtoms instruction =
    case instruction of
        Assign _ atom -> [atom]
        AssignBinOp _ left _ right -> [left, right]

mipsOperator :: InstrBinOp -> String
mipsOperator operator =
    case operator of
        PLUS -> "add"
        MINUS -> "sub"
        DIV -> "div"
        MULT -> "mul"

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