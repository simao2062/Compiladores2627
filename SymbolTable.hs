module SymbolTable
  ( Ident
  , Type(..)
  , SymbolInfo(..)
  , SymbolTable
  , emptyTable
  , buildSymbolTable
  , insertSym
  , lookupSym
  , openScope
  , closeScope
  , extendSym
  , validateExpr
  , validateStatements
  ) where

import AST
import Control.Monad (foldM)
import qualified Data.Map.Strict as Map
import           Data.Map.Strict (Map)
import Data.Char (toLower)

type Ident = String

--Adapta os construtores aos tipos de Pascal
data Type
  = TyInt
  | TyReal
  | TyBool
  | TyChar
  | TyString
  | TyArray Int Type      -- exemplo: tamanho e tipo do elemento
  | TyFun [Type] Type     -- (tipos dos argumentos de uma função) -> tipo de retorno
  | TyProc [Type]         -- procedimentos sem retorno se houver
  deriving (Eq, Show)

data SymbolInfo = SymbolInfo
  { symType :: Type
  , symTemp :: Maybe String --para geração de código intermédio
  } deriving (Eq, Show)

--Guarda tabela atual e uma pilha de tabelas de âmbitos exteriores
data SymbolTable = SymbolTable
  { currentEnv :: Map Ident SymbolInfo
  , outerEnvs  :: [Map Ident SymbolInfo]
  } deriving (Eq, Show)

emptyTable :: SymbolTable
emptyTable = SymbolTable Map.empty []

--cria Symbol Table convertendo declarações de variáveis em entradas na tabela(da erro se houver duplicadas)
buildSymbolTable :: [VarDecl] -> Either String SymbolTable
buildSymbolTable = foldM addDeclaration emptyTable
  where
    addDeclaration table (VarDecl names pascalType) =
      foldM (addName (toSymbolType pascalType)) table names

    addName symbolType table name
      | lookupSym name table /= Nothing =
          Left ("Duplicate declaration of variable '" ++ name ++ "'.")
      | otherwise =
          Right (insertSym name (SymbolInfo symbolType Nothing) table)

--converte os tipos de Pascal para tipos da tabela de símbolos
toSymbolType :: PascalType -> Type
toSymbolType pascalType =
  case pascalType of
    IntegerType -> TyInt
    RealType -> TyReal
    BooleanType -> TyBool
    CharType -> TyChar
    StringType -> TyString

--Vê se as variaveis das expr existem na tab de símbolos
validateExpr :: SymbolTable -> Expr -> Either String ()
validateExpr table expression =
  case expression of
    IntExpr _ -> Right ()
    RealExpr _ -> Right ()
    StringExpr _ -> Right ()
    BooleanExpr _ -> Right ()
    VariableExpr name -> requireSymbol name table
    UnaryExpr _ operand -> validateExpr table operand
    BinaryExpr _ left right ->
      validateExpr table left >> validateExpr table right

--confirma se as variáveis referenciadas e os targets de Assign/Read existem
validateStatements :: SymbolTable -> [Stmt] -> Either String ()
validateStatements table = mapM_ (validateStatement table)

validateStatement :: SymbolTable -> Stmt -> Either String ()
validateStatement table statement =
  case statement of
    AssignStmt name expression ->
      requireSymbol name table >> validateExpr table expression
    ReadStmt names -> mapM_ (`requireSymbol` table) names
    ReadLineStmt -> Right ()
    WriteStmt arguments -> mapM_ (validateWriteArg table) arguments
    WriteLineStmt arguments -> mapM_ (validateWriteArg table) arguments
    BlockStmt statements -> validateStatements table statements
    IfStmt condition thenStatements elseStatements -> do
      validateExpr table condition
      validateStatements table thenStatements
      maybe (Right ()) (validateStatements table) elseStatements
    WhileStmt condition body ->
      validateExpr table condition >> validateStatements table body

validateWriteArg :: SymbolTable -> WriteArg -> Either String ()
validateWriteArg table argument =
  case argument of
    WriteExpr expression -> validateExpr table expression
    WriteStringLiteral _ -> Right ()
    WriteFormat expression _ _ -> validateExpr table expression

requireSymbol :: Ident -> SymbolTable -> Either String ()
requireSymbol name table =
  case lookupSym name table of
    Just _ -> Right ()
    Nothing -> Left ("Undeclared variable '" ++ name ++ "'.")

normalizeIdent :: Ident -> Ident
normalizeIdent = map toLower

--Abre um novo âmbito preservando o estado atual na pilha(ao entrar num bloco com decl locais)
openScope :: SymbolTable -> SymbolTable
openScope (SymbolTable curr outers) =
  SymbolTable curr (curr : outers)

--Fecha o âmbito atual e repõe ambiente anterior(ao sair do bloco, para var locais nao vazarem para fora)
closeScope :: SymbolTable -> SymbolTable
closeScope st = case outerEnvs st of
  []          -> st --caso feche no nível de topo
  (prev : rs) -> SymbolTable prev rs

--Insere/atualiza um identificador no âmbito ativo
insertSym :: Ident -> SymbolInfo -> SymbolTable -> SymbolTable
insertSym name info (SymbolTable curr outers) =
  SymbolTable (Map.insert (normalizeIdent name) info curr) outers

--Insere vários símbolos de uma vez
extendSym :: [(Ident, SymbolInfo)] -> SymbolTable -> SymbolTable
extendSym entries st = foldl (\acc (k, v) -> insertSym k v acc) st entries

--Procura o Ident no âmbito ativo (que já contém as ligações visíveis)
lookupSym :: Ident -> SymbolTable -> Maybe SymbolInfo
lookupSym name (SymbolTable curr _) = Map.lookup (normalizeIdent name) curr