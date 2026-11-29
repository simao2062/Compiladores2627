module SymbolTable
    ( SymbolInfo(..)
    , SymbolTable
    , buildSymbolTable
    , lookupSymbol
    , lookupVariableType
    , validateExpr
    ) where

import AST
import Control.Monad (forM_)
import Control.Monad.State.Strict
    ( StateT     --permite inserir e consultar símbolos, mantendo a tabela como estado
    , evalStateT
    , get
    , gets
    , modify'
    , runStateT
    )
import Control.Monad.Trans.Class (lift)
import Data.Char (toLower)
import qualified Data.Map.Strict as Map

data SymbolInfo = SymbolInfo
    { symbolType :: PascalType
    } deriving (Show, Eq)

type SymbolTable = Map.Map String SymbolInfo
type SymbolTableM = StateT SymbolTable (Either String) --permite devolver erros sem esconder falhas

buildSymbolTable :: [VarDecl] -> Either String SymbolTable
buildSymbolTable declarations = do
    (_, table) <- runStateT (mapM_ insertDeclaration declarations) Map.empty
    pure table

insertDeclaration :: VarDecl -> SymbolTableM ()
insertDeclaration (VarDecl names valueType) =
    forM_ names $ \name -> do
        table <- get
        let key = normalizeName name
        if Map.member key table
            then lift (Left ("Duplicate declaration of variable '" ++ name ++ "'."))
            else modify' (Map.insert key (SymbolInfo valueType))

lookupSymbol :: String -> SymbolTableM SymbolInfo
lookupSymbol name = do
    maybeSymbol <- gets (Map.lookup (normalizeName name))
    case maybeSymbol of
        Just symbol -> pure symbol
        Nothing -> lift (Left ("Undeclared variable '" ++ name ++ "'."))

lookupVariableType :: String -> SymbolTableM PascalType
lookupVariableType name = symbolType <$> lookupSymbol name

validateExpr :: SymbolTable -> Expr -> Either String ()
validateExpr table expression =
    evalStateT (checkExpr expression) table

checkExpr :: Expr -> SymbolTableM ()
checkExpr expression =
    case expression of
        NumberExpr _ -> pure ()
        BooleanExpr _ -> pure ()
        VariableExpr name -> lookupSymbol name >> pure ()
        UnaryExpr _ operand -> checkExpr operand
        BinaryExpr _ left right ->
            checkExpr left >> checkExpr right

normalizeName :: String -> String
normalizeName = map toLower
