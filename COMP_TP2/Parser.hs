{-# OPTIONS_GHC -w #-}
module Parser where

import AST
import Lexer
import qualified Data.Array as Happy_Data_Array
import qualified Data.Bits as Bits
import Control.Applicative(Applicative(..))
import Control.Monad (ap)

-- parser produced by Happy Version 1.20.1.1

data HappyAbsSyn t4
	= HappyTerminal (Token)
	| HappyErrorToken Prelude.Int
	| HappyAbsSyn4 t4

happyExpList :: Happy_Data_Array.Array Prelude.Int Prelude.Int
happyExpList = Happy_Data_Array.listArray (0,125) ([34032,61440,132,31488,126,0,0,0,0,0,61440,132,34032,0,32379,34032,61440,132,34032,61440,132,34032,61440,132,34032,61440,132,34032,61440,132,34032,61440,132,31488,127,32376,0,0,120,30720,0,120,30720,0,120,30720,0,0,0,0,96,24576,0,32377,30720,126,0
	])

{-# NOINLINE happyExpListPerState #-}
happyExpListPerState st =
    token_strs_expected
  where token_strs = ["error","%dummy","%start_parse","Expr","number","identifier","true","false","and","or","not","'+'","'-'","'*'","'/'","'('","')'","'>='","'<='","'<>'","'='","'<'","'>'","%eof"]
        bit_start = st Prelude.* 24
        bit_end = (st Prelude.+ 1) Prelude.* 24
        read_bit = readArrayBit happyExpList
        bits = Prelude.map read_bit [bit_start..bit_end Prelude.- 1]
        bits_indexed = Prelude.zip bits [0..23]
        token_strs_expected = Prelude.concatMap f bits_indexed
        f (Prelude.False, _) = []
        f (Prelude.True, nr) = [token_strs Prelude.!! nr]

action_0 (5) = happyShift action_3
action_0 (6) = happyShift action_4
action_0 (7) = happyShift action_5
action_0 (8) = happyShift action_6
action_0 (11) = happyShift action_7
action_0 (16) = happyShift action_8
action_0 (4) = happyGoto action_9
action_0 _ = happyFail (happyExpListPerState 0)

action_1 (5) = happyShift action_3
action_1 (6) = happyShift action_4
action_1 (7) = happyShift action_5
action_1 (8) = happyShift action_6
action_1 (11) = happyShift action_7
action_1 (16) = happyShift action_8
action_1 (4) = happyGoto action_2
action_1 _ = happyFail (happyExpListPerState 1)

action_2 (9) = happyShift action_10
action_2 (10) = happyShift action_11
action_2 (12) = happyShift action_12
action_2 (13) = happyShift action_13
action_2 (14) = happyShift action_14
action_2 (15) = happyShift action_15
action_2 (18) = happyShift action_16
action_2 (19) = happyShift action_17
action_2 (20) = happyShift action_18
action_2 (21) = happyShift action_19
action_2 (22) = happyShift action_20
action_2 (23) = happyShift action_21
action_2 _ = happyFail (happyExpListPerState 2)

action_3 _ = happyReduce_7

action_4 _ = happyReduce_6

action_5 _ = happyReduce_8

action_6 _ = happyReduce_9

action_7 (5) = happyShift action_3
action_7 (6) = happyShift action_4
action_7 (7) = happyShift action_5
action_7 (8) = happyShift action_6
action_7 (11) = happyShift action_7
action_7 (16) = happyShift action_8
action_7 (4) = happyGoto action_23
action_7 _ = happyFail (happyExpListPerState 7)

action_8 (5) = happyShift action_3
action_8 (6) = happyShift action_4
action_8 (7) = happyShift action_5
action_8 (8) = happyShift action_6
action_8 (11) = happyShift action_7
action_8 (16) = happyShift action_8
action_8 (4) = happyGoto action_22
action_8 _ = happyFail (happyExpListPerState 8)

action_9 (9) = happyShift action_10
action_9 (10) = happyShift action_11
action_9 (12) = happyShift action_12
action_9 (13) = happyShift action_13
action_9 (14) = happyShift action_14
action_9 (15) = happyShift action_15
action_9 (18) = happyShift action_16
action_9 (19) = happyShift action_17
action_9 (20) = happyShift action_18
action_9 (21) = happyShift action_19
action_9 (22) = happyShift action_20
action_9 (23) = happyShift action_21
action_9 (24) = happyAccept
action_9 _ = happyFail (happyExpListPerState 9)

action_10 (5) = happyShift action_3
action_10 (6) = happyShift action_4
action_10 (7) = happyShift action_5
action_10 (8) = happyShift action_6
action_10 (11) = happyShift action_7
action_10 (16) = happyShift action_8
action_10 (4) = happyGoto action_36
action_10 _ = happyFail (happyExpListPerState 10)

action_11 (5) = happyShift action_3
action_11 (6) = happyShift action_4
action_11 (7) = happyShift action_5
action_11 (8) = happyShift action_6
action_11 (11) = happyShift action_7
action_11 (16) = happyShift action_8
action_11 (4) = happyGoto action_35
action_11 _ = happyFail (happyExpListPerState 11)

action_12 (5) = happyShift action_3
action_12 (6) = happyShift action_4
action_12 (7) = happyShift action_5
action_12 (8) = happyShift action_6
action_12 (11) = happyShift action_7
action_12 (16) = happyShift action_8
action_12 (4) = happyGoto action_34
action_12 _ = happyFail (happyExpListPerState 12)

action_13 (5) = happyShift action_3
action_13 (6) = happyShift action_4
action_13 (7) = happyShift action_5
action_13 (8) = happyShift action_6
action_13 (11) = happyShift action_7
action_13 (16) = happyShift action_8
action_13 (4) = happyGoto action_33
action_13 _ = happyFail (happyExpListPerState 13)

action_14 (5) = happyShift action_3
action_14 (6) = happyShift action_4
action_14 (7) = happyShift action_5
action_14 (8) = happyShift action_6
action_14 (11) = happyShift action_7
action_14 (16) = happyShift action_8
action_14 (4) = happyGoto action_32
action_14 _ = happyFail (happyExpListPerState 14)

action_15 (5) = happyShift action_3
action_15 (6) = happyShift action_4
action_15 (7) = happyShift action_5
action_15 (8) = happyShift action_6
action_15 (11) = happyShift action_7
action_15 (16) = happyShift action_8
action_15 (4) = happyGoto action_31
action_15 _ = happyFail (happyExpListPerState 15)

action_16 (5) = happyShift action_3
action_16 (6) = happyShift action_4
action_16 (7) = happyShift action_5
action_16 (8) = happyShift action_6
action_16 (11) = happyShift action_7
action_16 (16) = happyShift action_8
action_16 (4) = happyGoto action_30
action_16 _ = happyFail (happyExpListPerState 16)

action_17 (5) = happyShift action_3
action_17 (6) = happyShift action_4
action_17 (7) = happyShift action_5
action_17 (8) = happyShift action_6
action_17 (11) = happyShift action_7
action_17 (16) = happyShift action_8
action_17 (4) = happyGoto action_29
action_17 _ = happyFail (happyExpListPerState 17)

action_18 (5) = happyShift action_3
action_18 (6) = happyShift action_4
action_18 (7) = happyShift action_5
action_18 (8) = happyShift action_6
action_18 (11) = happyShift action_7
action_18 (16) = happyShift action_8
action_18 (4) = happyGoto action_28
action_18 _ = happyFail (happyExpListPerState 18)

action_19 (5) = happyShift action_3
action_19 (6) = happyShift action_4
action_19 (7) = happyShift action_5
action_19 (8) = happyShift action_6
action_19 (11) = happyShift action_7
action_19 (16) = happyShift action_8
action_19 (4) = happyGoto action_27
action_19 _ = happyFail (happyExpListPerState 19)

action_20 (5) = happyShift action_3
action_20 (6) = happyShift action_4
action_20 (7) = happyShift action_5
action_20 (8) = happyShift action_6
action_20 (11) = happyShift action_7
action_20 (16) = happyShift action_8
action_20 (4) = happyGoto action_26
action_20 _ = happyFail (happyExpListPerState 20)

action_21 (5) = happyShift action_3
action_21 (6) = happyShift action_4
action_21 (7) = happyShift action_5
action_21 (8) = happyShift action_6
action_21 (11) = happyShift action_7
action_21 (16) = happyShift action_8
action_21 (4) = happyGoto action_25
action_21 _ = happyFail (happyExpListPerState 21)

action_22 (9) = happyShift action_10
action_22 (10) = happyShift action_11
action_22 (12) = happyShift action_12
action_22 (13) = happyShift action_13
action_22 (14) = happyShift action_14
action_22 (15) = happyShift action_15
action_22 (17) = happyShift action_24
action_22 (18) = happyShift action_16
action_22 (19) = happyShift action_17
action_22 (20) = happyShift action_18
action_22 (21) = happyShift action_19
action_22 (22) = happyShift action_20
action_22 (23) = happyShift action_21
action_22 _ = happyFail (happyExpListPerState 22)

action_23 (12) = happyShift action_12
action_23 (13) = happyShift action_13
action_23 (14) = happyShift action_14
action_23 (15) = happyShift action_15
action_23 (18) = happyShift action_16
action_23 (19) = happyShift action_17
action_23 (20) = happyShift action_18
action_23 (21) = happyShift action_19
action_23 (22) = happyShift action_20
action_23 (23) = happyShift action_21
action_23 _ = happyReduce_10

action_24 _ = happyReduce_5

action_25 (12) = happyShift action_12
action_25 (13) = happyShift action_13
action_25 (14) = happyShift action_14
action_25 (15) = happyShift action_15
action_25 (18) = happyFail []
action_25 (19) = happyFail []
action_25 (20) = happyFail []
action_25 (21) = happyFail []
action_25 (22) = happyFail []
action_25 (23) = happyFail []
action_25 _ = happyReduce_15

action_26 (12) = happyShift action_12
action_26 (13) = happyShift action_13
action_26 (14) = happyShift action_14
action_26 (15) = happyShift action_15
action_26 (18) = happyFail []
action_26 (19) = happyFail []
action_26 (20) = happyFail []
action_26 (21) = happyFail []
action_26 (22) = happyFail []
action_26 (23) = happyFail []
action_26 _ = happyReduce_13

action_27 (12) = happyShift action_12
action_27 (13) = happyShift action_13
action_27 (14) = happyShift action_14
action_27 (15) = happyShift action_15
action_27 (18) = happyFail []
action_27 (19) = happyFail []
action_27 (20) = happyFail []
action_27 (21) = happyFail []
action_27 (22) = happyFail []
action_27 (23) = happyFail []
action_27 _ = happyReduce_11

action_28 (12) = happyShift action_12
action_28 (13) = happyShift action_13
action_28 (14) = happyShift action_14
action_28 (15) = happyShift action_15
action_28 (18) = happyFail []
action_28 (19) = happyFail []
action_28 (20) = happyFail []
action_28 (21) = happyFail []
action_28 (22) = happyFail []
action_28 (23) = happyFail []
action_28 _ = happyReduce_12

action_29 (12) = happyShift action_12
action_29 (13) = happyShift action_13
action_29 (14) = happyShift action_14
action_29 (15) = happyShift action_15
action_29 (18) = happyFail []
action_29 (19) = happyFail []
action_29 (20) = happyFail []
action_29 (21) = happyFail []
action_29 (22) = happyFail []
action_29 (23) = happyFail []
action_29 _ = happyReduce_14

action_30 (12) = happyShift action_12
action_30 (13) = happyShift action_13
action_30 (14) = happyShift action_14
action_30 (15) = happyShift action_15
action_30 (18) = happyFail []
action_30 (19) = happyFail []
action_30 (20) = happyFail []
action_30 (21) = happyFail []
action_30 (22) = happyFail []
action_30 (23) = happyFail []
action_30 _ = happyReduce_16

action_31 _ = happyReduce_4

action_32 _ = happyReduce_3

action_33 (14) = happyShift action_14
action_33 (15) = happyShift action_15
action_33 _ = happyReduce_2

action_34 (14) = happyShift action_14
action_34 (15) = happyShift action_15
action_34 _ = happyReduce_1

action_35 (9) = happyShift action_10
action_35 (12) = happyShift action_12
action_35 (13) = happyShift action_13
action_35 (14) = happyShift action_14
action_35 (15) = happyShift action_15
action_35 (18) = happyShift action_16
action_35 (19) = happyShift action_17
action_35 (20) = happyShift action_18
action_35 (21) = happyShift action_19
action_35 (22) = happyShift action_20
action_35 (23) = happyShift action_21
action_35 _ = happyReduce_18

action_36 (12) = happyShift action_12
action_36 (13) = happyShift action_13
action_36 (14) = happyShift action_14
action_36 (15) = happyShift action_15
action_36 (18) = happyShift action_16
action_36 (19) = happyShift action_17
action_36 (20) = happyShift action_18
action_36 (21) = happyShift action_19
action_36 (22) = happyShift action_20
action_36 (23) = happyShift action_21
action_36 _ = happyReduce_17

happyReduce_1 = happySpecReduce_3  4 happyReduction_1
happyReduction_1 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr Add happy_var_1 happy_var_3
	)
happyReduction_1 _ _ _  = notHappyAtAll 

happyReduce_2 = happySpecReduce_3  4 happyReduction_2
happyReduction_2 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr Subtract happy_var_1 happy_var_3
	)
happyReduction_2 _ _ _  = notHappyAtAll 

happyReduce_3 = happySpecReduce_3  4 happyReduction_3
happyReduction_3 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr Multiply happy_var_1 happy_var_3
	)
happyReduction_3 _ _ _  = notHappyAtAll 

happyReduce_4 = happySpecReduce_3  4 happyReduction_4
happyReduction_4 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr Divide happy_var_1 happy_var_3
	)
happyReduction_4 _ _ _  = notHappyAtAll 

happyReduce_5 = happySpecReduce_3  4 happyReduction_5
happyReduction_5 _
	(HappyAbsSyn4  happy_var_2)
	_
	 =  HappyAbsSyn4
		 (happy_var_2
	)
happyReduction_5 _ _ _  = notHappyAtAll 

happyReduce_6 = happySpecReduce_1  4 happyReduction_6
happyReduction_6 (HappyTerminal (Identifier happy_var_1))
	 =  HappyAbsSyn4
		 (VariableExpr happy_var_1
	)
happyReduction_6 _  = notHappyAtAll 

happyReduce_7 = happySpecReduce_1  4 happyReduction_7
happyReduction_7 (HappyTerminal (Number happy_var_1))
	 =  HappyAbsSyn4
		 (NumberExpr happy_var_1
	)
happyReduction_7 _  = notHappyAtAll 

happyReduce_8 = happySpecReduce_1  4 happyReduction_8
happyReduction_8 _
	 =  HappyAbsSyn4
		 (BooleanExpr True
	)

happyReduce_9 = happySpecReduce_1  4 happyReduction_9
happyReduction_9 _
	 =  HappyAbsSyn4
		 (BooleanExpr False
	)

happyReduce_10 = happySpecReduce_2  4 happyReduction_10
happyReduction_10 (HappyAbsSyn4  happy_var_2)
	_
	 =  HappyAbsSyn4
		 (UnaryExpr Not happy_var_2
	)
happyReduction_10 _ _  = notHappyAtAll 

happyReduce_11 = happySpecReduce_3  4 happyReduction_11
happyReduction_11 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr EqualTo happy_var_1 happy_var_3
	)
happyReduction_11 _ _ _  = notHappyAtAll 

happyReduce_12 = happySpecReduce_3  4 happyReduction_12
happyReduction_12 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr NotEqualTo happy_var_1 happy_var_3
	)
happyReduction_12 _ _ _  = notHappyAtAll 

happyReduce_13 = happySpecReduce_3  4 happyReduction_13
happyReduction_13 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr LessThan happy_var_1 happy_var_3
	)
happyReduction_13 _ _ _  = notHappyAtAll 

happyReduce_14 = happySpecReduce_3  4 happyReduction_14
happyReduction_14 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr LessEqualTo happy_var_1 happy_var_3
	)
happyReduction_14 _ _ _  = notHappyAtAll 

happyReduce_15 = happySpecReduce_3  4 happyReduction_15
happyReduction_15 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr GreaterThan happy_var_1 happy_var_3
	)
happyReduction_15 _ _ _  = notHappyAtAll 

happyReduce_16 = happySpecReduce_3  4 happyReduction_16
happyReduction_16 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr GreaterEqualTo happy_var_1 happy_var_3
	)
happyReduction_16 _ _ _  = notHappyAtAll 

happyReduce_17 = happySpecReduce_3  4 happyReduction_17
happyReduction_17 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr And happy_var_1 happy_var_3
	)
happyReduction_17 _ _ _  = notHappyAtAll 

happyReduce_18 = happySpecReduce_3  4 happyReduction_18
happyReduction_18 (HappyAbsSyn4  happy_var_3)
	_
	(HappyAbsSyn4  happy_var_1)
	 =  HappyAbsSyn4
		 (BinaryExpr Or happy_var_1 happy_var_3
	)
happyReduction_18 _ _ _  = notHappyAtAll 

happyNewToken action sts stk [] =
	action 24 24 notHappyAtAll (HappyState action) sts stk []

happyNewToken action sts stk (tk:tks) =
	let cont i = action i i tk (HappyState action) sts stk tks in
	case tk of {
	Number happy_dollar_dollar -> cont 5;
	Identifier happy_dollar_dollar -> cont 6;
	KTrue -> cont 7;
	KFalse -> cont 8;
	KAnd -> cont 9;
	KOr -> cont 10;
	KNot -> cont 11;
	Plus -> cont 12;
	Minus -> cont 13;
	Times -> cont 14;
	Division -> cont 15;
	LParen -> cont 16;
	RParen -> cont 17;
	GreaterEqual -> cont 18;
	LessEqual -> cont 19;
	NotEqual -> cont 20;
	Equal -> cont 21;
	Less -> cont 22;
	Greater -> cont 23;
	_ -> happyError' ((tk:tks), [])
	}

happyError_ explist 24 tk tks = happyError' (tks, explist)
happyError_ explist _ tk tks = happyError' ((tk:tks), explist)

newtype HappyIdentity a = HappyIdentity a
happyIdentity = HappyIdentity
happyRunIdentity (HappyIdentity a) = a

instance Prelude.Functor HappyIdentity where
    fmap f (HappyIdentity a) = HappyIdentity (f a)

instance Applicative HappyIdentity where
    pure  = HappyIdentity
    (<*>) = ap
instance Prelude.Monad HappyIdentity where
    return = pure
    (HappyIdentity p) >>= q = q p

happyThen :: () => HappyIdentity a -> (a -> HappyIdentity b) -> HappyIdentity b
happyThen = (Prelude.>>=)
happyReturn :: () => a -> HappyIdentity a
happyReturn = (Prelude.return)
happyThen1 m k tks = (Prelude.>>=) m (\a -> k a tks)
happyReturn1 :: () => a -> b -> HappyIdentity a
happyReturn1 = \a tks -> (Prelude.return) a
happyError' :: () => ([(Token)], [Prelude.String]) -> HappyIdentity a
happyError' = HappyIdentity Prelude.. (\(tokens, _) -> parseError tokens)
parse tks = happyRunIdentity happySomeParser where
 happySomeParser = happyThen (happyParse action_0 tks) (\x -> case x of {HappyAbsSyn4 z -> happyReturn z; _other -> notHappyAtAll })

happySeq = happyDontSeq


parseError :: [Token] -> a
parseError _ = error "parse error"
{-# LINE 1 "templates/GenericTemplate.hs" #-}
-- $Id: GenericTemplate.hs,v 1.26 2005/01/14 14:47:22 simonmar Exp $










































data Happy_IntList = HappyCons Prelude.Int Happy_IntList








































infixr 9 `HappyStk`
data HappyStk a = HappyStk a (HappyStk a)

-----------------------------------------------------------------------------
-- starting the parse

happyParse start_state = happyNewToken start_state notHappyAtAll notHappyAtAll

-----------------------------------------------------------------------------
-- Accepting the parse

-- If the current token is ERROR_TOK, it means we've just accepted a partial
-- parse (a %partial parser).  We must ignore the saved token on the top of
-- the stack in this case.
happyAccept (1) tk st sts (_ `HappyStk` ans `HappyStk` _) =
        happyReturn1 ans
happyAccept j tk st sts (HappyStk ans _) = 
         (happyReturn1 ans)

-----------------------------------------------------------------------------
-- Arrays only: do the next action









































indexShortOffAddr arr off = arr Happy_Data_Array.! off


{-# INLINE happyLt #-}
happyLt x y = (x Prelude.< y)






readArrayBit arr bit =
    Bits.testBit (indexShortOffAddr arr (bit `Prelude.div` 16)) (bit `Prelude.mod` 16)






-----------------------------------------------------------------------------
-- HappyState data type (not arrays)



newtype HappyState b c = HappyState
        (Prelude.Int ->                    -- token number
         Prelude.Int ->                    -- token number (yes, again)
         b ->                           -- token semantic value
         HappyState b c ->              -- current state
         [HappyState b c] ->            -- state stack
         c)



-----------------------------------------------------------------------------
-- Shifting a token

happyShift new_state (1) tk st sts stk@(x `HappyStk` _) =
     let i = (case x of { HappyErrorToken (i) -> i }) in
--     trace "shifting the error token" $
     new_state i i tk (HappyState (new_state)) ((st):(sts)) (stk)

happyShift new_state i tk st sts stk =
     happyNewToken new_state ((st):(sts)) ((HappyTerminal (tk))`HappyStk`stk)

-- happyReduce is specialised for the common cases.

happySpecReduce_0 i fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happySpecReduce_0 nt fn j tk st@((HappyState (action))) sts stk
     = action nt j tk st ((st):(sts)) (fn `HappyStk` stk)

happySpecReduce_1 i fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happySpecReduce_1 nt fn j tk _ sts@(((st@(HappyState (action))):(_))) (v1`HappyStk`stk')
     = let r = fn v1 in
       happySeq r (action nt j tk st sts (r `HappyStk` stk'))

happySpecReduce_2 i fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happySpecReduce_2 nt fn j tk _ ((_):(sts@(((st@(HappyState (action))):(_))))) (v1`HappyStk`v2`HappyStk`stk')
     = let r = fn v1 v2 in
       happySeq r (action nt j tk st sts (r `HappyStk` stk'))

happySpecReduce_3 i fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happySpecReduce_3 nt fn j tk _ ((_):(((_):(sts@(((st@(HappyState (action))):(_))))))) (v1`HappyStk`v2`HappyStk`v3`HappyStk`stk')
     = let r = fn v1 v2 v3 in
       happySeq r (action nt j tk st sts (r `HappyStk` stk'))

happyReduce k i fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happyReduce k nt fn j tk st sts stk
     = case happyDrop (k Prelude.- ((1) :: Prelude.Int)) sts of
         sts1@(((st1@(HappyState (action))):(_))) ->
                let r = fn stk in  -- it doesn't hurt to always seq here...
                happyDoSeq r (action nt j tk st1 sts1 r)

happyMonadReduce k nt fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happyMonadReduce k nt fn j tk st sts stk =
      case happyDrop k ((st):(sts)) of
        sts1@(((st1@(HappyState (action))):(_))) ->
          let drop_stk = happyDropStk k stk in
          happyThen1 (fn stk tk) (\r -> action nt j tk st1 sts1 (r `HappyStk` drop_stk))

happyMonad2Reduce k nt fn (1) tk st sts stk
     = happyFail [] (1) tk st sts stk
happyMonad2Reduce k nt fn j tk st sts stk =
      case happyDrop k ((st):(sts)) of
        sts1@(((st1@(HappyState (action))):(_))) ->
         let drop_stk = happyDropStk k stk





             _ = nt :: Prelude.Int
             new_state = action

          in
          happyThen1 (fn stk tk) (\r -> happyNewToken new_state sts1 (r `HappyStk` drop_stk))

happyDrop (0) l = l
happyDrop n ((_):(t)) = happyDrop (n Prelude.- ((1) :: Prelude.Int)) t

happyDropStk (0) l = l
happyDropStk n (x `HappyStk` xs) = happyDropStk (n Prelude.- ((1)::Prelude.Int)) xs

-----------------------------------------------------------------------------
-- Moving to a new state after a reduction









happyGoto action j tk st = action j j tk (HappyState action)


-----------------------------------------------------------------------------
-- Error recovery (ERROR_TOK is the error token)

-- parse error if we are in recovery and we fail again
happyFail explist (1) tk old_st _ stk@(x `HappyStk` _) =
     let i = (case x of { HappyErrorToken (i) -> i }) in
--      trace "failing" $ 
        happyError_ explist i tk

{-  We don't need state discarding for our restricted implementation of
    "error".  In fact, it can cause some bogus parses, so I've disabled it
    for now --SDM

-- discard a state
happyFail  ERROR_TOK tk old_st CONS(HAPPYSTATE(action),sts) 
                                                (saved_tok `HappyStk` _ `HappyStk` stk) =
--      trace ("discarding state, depth " ++ show (length stk))  $
        DO_ACTION(action,ERROR_TOK,tk,sts,(saved_tok`HappyStk`stk))
-}

-- Enter error recovery: generate an error token,
--                       save the old token and carry on.
happyFail explist i tk (HappyState (action)) sts stk =
--      trace "entering error recovery" $
        action (1) (1) tk (HappyState (action)) sts ((HappyErrorToken (i)) `HappyStk` stk)

-- Internal happy errors:

notHappyAtAll :: a
notHappyAtAll = Prelude.error "Internal Happy error\n"

-----------------------------------------------------------------------------
-- Hack to get the typechecker to accept our action functions







-----------------------------------------------------------------------------
-- Seq-ing.  If the --strict flag is given, then Happy emits 
--      happySeq = happyDoSeq
-- otherwise it emits
--      happySeq = happyDontSeq

happyDoSeq, happyDontSeq :: a -> b -> b
happyDoSeq   a b = a `Prelude.seq` b
happyDontSeq a b = b

-----------------------------------------------------------------------------
-- Don't inline any functions from the template.  GHC has a nasty habit
-- of deciding to inline happyGoto everywhere, which increases the size of
-- the generated parser quite a bit.









{-# NOINLINE happyShift #-}
{-# NOINLINE happySpecReduce_0 #-}
{-# NOINLINE happySpecReduce_1 #-}
{-# NOINLINE happySpecReduce_2 #-}
{-# NOINLINE happySpecReduce_3 #-}
{-# NOINLINE happyReduce #-}
{-# NOINLINE happyMonadReduce #-}
{-# NOINLINE happyGoto #-}
{-# NOINLINE happyFail #-}

-- end of Happy Template.
