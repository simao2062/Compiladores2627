{-# OPTIONS_GHC -w #-}
module Parser where

import AST
import Lexer
import qualified Data.Array as Happy_Data_Array
import qualified Data.Bits as Bits
import Control.Applicative(Applicative(..))
import Control.Monad (ap)

-- parser produced by Happy Version 1.20.1.1

data HappyAbsSyn t4 t5 t6 t7 t8 t9 t10
	= HappyTerminal (Token)
	| HappyErrorToken Prelude.Int
	| HappyAbsSyn4 t4
	| HappyAbsSyn5 t5
	| HappyAbsSyn6 t6
	| HappyAbsSyn7 t7
	| HappyAbsSyn8 t8
	| HappyAbsSyn9 t9
	| HappyAbsSyn10 t10

happyExpList :: Happy_Data_Array.Array Prelude.Int Prelude.Int
happyExpList = Happy_Data_Array.listArray (0,236) ([56320,2207,1,33152,8449,0,0,62424,3,0,0,0,0,0,0,0,0,0,0,0,24672,2112,0,3084,264,0,0,0,0,0,2048,0,0,0,0,0,16,10160,1,0,0,64,0,0,8,0,0,1,0,8192,0,12336,1056,0,1542,132,0,28672,4047,0,60480,505,768,49667,0,24672,2112,0,8,0,0,1,0,32768,0,2048,0,0,128,49344,4224,0,10160,1,0,32768,16317,0,32768,2023,3072,2060,1,33152,8449,0,12336,1056,0,1542,132,49152,32960,16,6144,4120,2,768,16899,0,24672,2112,0,3084,264,32768,385,33,12288,8240,4,1536,33798,0,0,3840,0,0,480,0,0,60,0,32768,7,0,61440,0,0,7680,0,0,0,0,0,0,0,0,12,0,32768,1,0,15488,63,0,59264,7,0,0,0,0,0,0,55296,1011,0,0,0,0,8192,64,0,0,0,0,128,1,0,8208,0,0,0,0,40640,287,0,2048,16,0,0,32768,2365,0,45056,295,0,0,0,0,0,2,0,0,0,32768,385,33,4096,0,0,0,0,0,0,0,0,16,0,0,0,0,0,0,0,0,0,2048,0,0,0,20320,2,0,0,0,16384,0,0,0,0,0,0
	])

{-# NOINLINE happyExpListPerState #-}
happyExpListPerState st =
    token_strs_expected
  where token_strs = ["error","%dummy","%start_parse","Input","StmtList","Stmt","IdentList","WriteArgs","WriteArg","Expr","number","identifier","begin","end","read","readln","write","writeln","true","false","if","then","else","while","do","and","or","not","'+'","'-'","'*'","'/'","'('","')'","'>='","'<='","'<>'","'='","'<'","'>'","':='","';'","','","':'","%eof"]
        bit_start = st Prelude.* 45
        bit_end = (st Prelude.+ 1) Prelude.* 45
        read_bit = readArrayBit happyExpList
        bits = Prelude.map read_bit [bit_start..bit_end Prelude.- 1]
        bits_indexed = Prelude.zip bits [0..44]
        token_strs_expected = Prelude.concatMap f bits_indexed
        f (Prelude.False, _) = []
        f (Prelude.True, nr) = [token_strs Prelude.!! nr]

action_0 (11) = happyShift action_3
action_0 (12) = happyShift action_12
action_0 (13) = happyShift action_13
action_0 (15) = happyShift action_14
action_0 (16) = happyShift action_15
action_0 (17) = happyShift action_16
action_0 (18) = happyShift action_17
action_0 (19) = happyShift action_5
action_0 (20) = happyShift action_6
action_0 (21) = happyShift action_18
action_0 (24) = happyShift action_19
action_0 (28) = happyShift action_7
action_0 (33) = happyShift action_8
action_0 (4) = happyGoto action_9
action_0 (5) = happyGoto action_10
action_0 (6) = happyGoto action_11
action_0 (10) = happyGoto action_2
action_0 _ = happyFail (happyExpListPerState 0)

action_1 (11) = happyShift action_3
action_1 (12) = happyShift action_4
action_1 (19) = happyShift action_5
action_1 (20) = happyShift action_6
action_1 (28) = happyShift action_7
action_1 (33) = happyShift action_8
action_1 (10) = happyGoto action_2
action_1 _ = happyFail (happyExpListPerState 1)

action_2 (26) = happyShift action_32
action_2 (27) = happyShift action_33
action_2 (29) = happyShift action_34
action_2 (30) = happyShift action_35
action_2 (31) = happyShift action_36
action_2 (32) = happyShift action_37
action_2 (35) = happyShift action_38
action_2 (36) = happyShift action_39
action_2 (37) = happyShift action_40
action_2 (38) = happyShift action_41
action_2 (39) = happyShift action_42
action_2 (40) = happyShift action_43
action_2 _ = happyReduce_1

action_3 _ = happyReduce_29

action_4 _ = happyReduce_28

action_5 _ = happyReduce_30

action_6 _ = happyReduce_31

action_7 (11) = happyShift action_3
action_7 (12) = happyShift action_4
action_7 (19) = happyShift action_5
action_7 (20) = happyShift action_6
action_7 (28) = happyShift action_7
action_7 (33) = happyShift action_8
action_7 (10) = happyGoto action_31
action_7 _ = happyFail (happyExpListPerState 7)

action_8 (11) = happyShift action_3
action_8 (12) = happyShift action_4
action_8 (19) = happyShift action_5
action_8 (20) = happyShift action_6
action_8 (28) = happyShift action_7
action_8 (33) = happyShift action_8
action_8 (10) = happyGoto action_30
action_8 _ = happyFail (happyExpListPerState 8)

action_9 (45) = happyAccept
action_9 _ = happyFail (happyExpListPerState 9)

action_10 (42) = happyShift action_29
action_10 _ = happyReduce_2

action_11 _ = happyReduce_3

action_12 (41) = happyShift action_28
action_12 _ = happyReduce_28

action_13 (12) = happyShift action_27
action_13 (13) = happyShift action_13
action_13 (15) = happyShift action_14
action_13 (16) = happyShift action_15
action_13 (17) = happyShift action_16
action_13 (18) = happyShift action_17
action_13 (21) = happyShift action_18
action_13 (24) = happyShift action_19
action_13 (5) = happyGoto action_26
action_13 (6) = happyGoto action_11
action_13 _ = happyFail (happyExpListPerState 13)

action_14 (33) = happyShift action_25
action_14 _ = happyFail (happyExpListPerState 14)

action_15 (33) = happyShift action_24
action_15 _ = happyReduce_9

action_16 (33) = happyShift action_23
action_16 _ = happyFail (happyExpListPerState 16)

action_17 (33) = happyShift action_22
action_17 _ = happyFail (happyExpListPerState 17)

action_18 (11) = happyShift action_3
action_18 (12) = happyShift action_4
action_18 (19) = happyShift action_5
action_18 (20) = happyShift action_6
action_18 (28) = happyShift action_7
action_18 (33) = happyShift action_8
action_18 (10) = happyGoto action_21
action_18 _ = happyFail (happyExpListPerState 18)

action_19 (11) = happyShift action_3
action_19 (12) = happyShift action_4
action_19 (19) = happyShift action_5
action_19 (20) = happyShift action_6
action_19 (28) = happyShift action_7
action_19 (33) = happyShift action_8
action_19 (10) = happyGoto action_20
action_19 _ = happyFail (happyExpListPerState 19)

action_20 (25) = happyShift action_69
action_20 (26) = happyShift action_32
action_20 (27) = happyShift action_33
action_20 (29) = happyShift action_34
action_20 (30) = happyShift action_35
action_20 (31) = happyShift action_36
action_20 (32) = happyShift action_37
action_20 (35) = happyShift action_38
action_20 (36) = happyShift action_39
action_20 (37) = happyShift action_40
action_20 (38) = happyShift action_41
action_20 (39) = happyShift action_42
action_20 (40) = happyShift action_43
action_20 _ = happyFail (happyExpListPerState 20)

action_21 (22) = happyShift action_68
action_21 (26) = happyShift action_32
action_21 (27) = happyShift action_33
action_21 (29) = happyShift action_34
action_21 (30) = happyShift action_35
action_21 (31) = happyShift action_36
action_21 (32) = happyShift action_37
action_21 (35) = happyShift action_38
action_21 (36) = happyShift action_39
action_21 (37) = happyShift action_40
action_21 (38) = happyShift action_41
action_21 (39) = happyShift action_42
action_21 (40) = happyShift action_43
action_21 _ = happyFail (happyExpListPerState 21)

action_22 (11) = happyShift action_3
action_22 (12) = happyShift action_4
action_22 (19) = happyShift action_5
action_22 (20) = happyShift action_6
action_22 (28) = happyShift action_7
action_22 (33) = happyShift action_8
action_22 (34) = happyShift action_67
action_22 (8) = happyGoto action_66
action_22 (9) = happyGoto action_64
action_22 (10) = happyGoto action_65
action_22 _ = happyFail (happyExpListPerState 22)

action_23 (11) = happyShift action_3
action_23 (12) = happyShift action_4
action_23 (19) = happyShift action_5
action_23 (20) = happyShift action_6
action_23 (28) = happyShift action_7
action_23 (33) = happyShift action_8
action_23 (8) = happyGoto action_63
action_23 (9) = happyGoto action_64
action_23 (10) = happyGoto action_65
action_23 _ = happyFail (happyExpListPerState 23)

action_24 (12) = happyShift action_61
action_24 (7) = happyGoto action_62
action_24 _ = happyFail (happyExpListPerState 24)

action_25 (12) = happyShift action_61
action_25 (7) = happyGoto action_60
action_25 _ = happyFail (happyExpListPerState 25)

action_26 (14) = happyShift action_59
action_26 (42) = happyShift action_29
action_26 _ = happyFail (happyExpListPerState 26)

action_27 (41) = happyShift action_28
action_27 _ = happyFail (happyExpListPerState 27)

action_28 (11) = happyShift action_3
action_28 (12) = happyShift action_4
action_28 (19) = happyShift action_5
action_28 (20) = happyShift action_6
action_28 (28) = happyShift action_7
action_28 (33) = happyShift action_8
action_28 (10) = happyGoto action_58
action_28 _ = happyFail (happyExpListPerState 28)

action_29 (12) = happyShift action_27
action_29 (13) = happyShift action_13
action_29 (15) = happyShift action_14
action_29 (16) = happyShift action_15
action_29 (17) = happyShift action_16
action_29 (18) = happyShift action_17
action_29 (21) = happyShift action_18
action_29 (24) = happyShift action_19
action_29 (6) = happyGoto action_57
action_29 _ = happyReduce_5

action_30 (26) = happyShift action_32
action_30 (27) = happyShift action_33
action_30 (29) = happyShift action_34
action_30 (30) = happyShift action_35
action_30 (31) = happyShift action_36
action_30 (32) = happyShift action_37
action_30 (34) = happyShift action_56
action_30 (35) = happyShift action_38
action_30 (36) = happyShift action_39
action_30 (37) = happyShift action_40
action_30 (38) = happyShift action_41
action_30 (39) = happyShift action_42
action_30 (40) = happyShift action_43
action_30 _ = happyFail (happyExpListPerState 30)

action_31 (29) = happyShift action_34
action_31 (30) = happyShift action_35
action_31 (31) = happyShift action_36
action_31 (32) = happyShift action_37
action_31 (35) = happyShift action_38
action_31 (36) = happyShift action_39
action_31 (37) = happyShift action_40
action_31 (38) = happyShift action_41
action_31 (39) = happyShift action_42
action_31 (40) = happyShift action_43
action_31 _ = happyReduce_32

action_32 (11) = happyShift action_3
action_32 (12) = happyShift action_4
action_32 (19) = happyShift action_5
action_32 (20) = happyShift action_6
action_32 (28) = happyShift action_7
action_32 (33) = happyShift action_8
action_32 (10) = happyGoto action_55
action_32 _ = happyFail (happyExpListPerState 32)

action_33 (11) = happyShift action_3
action_33 (12) = happyShift action_4
action_33 (19) = happyShift action_5
action_33 (20) = happyShift action_6
action_33 (28) = happyShift action_7
action_33 (33) = happyShift action_8
action_33 (10) = happyGoto action_54
action_33 _ = happyFail (happyExpListPerState 33)

action_34 (11) = happyShift action_3
action_34 (12) = happyShift action_4
action_34 (19) = happyShift action_5
action_34 (20) = happyShift action_6
action_34 (28) = happyShift action_7
action_34 (33) = happyShift action_8
action_34 (10) = happyGoto action_53
action_34 _ = happyFail (happyExpListPerState 34)

action_35 (11) = happyShift action_3
action_35 (12) = happyShift action_4
action_35 (19) = happyShift action_5
action_35 (20) = happyShift action_6
action_35 (28) = happyShift action_7
action_35 (33) = happyShift action_8
action_35 (10) = happyGoto action_52
action_35 _ = happyFail (happyExpListPerState 35)

action_36 (11) = happyShift action_3
action_36 (12) = happyShift action_4
action_36 (19) = happyShift action_5
action_36 (20) = happyShift action_6
action_36 (28) = happyShift action_7
action_36 (33) = happyShift action_8
action_36 (10) = happyGoto action_51
action_36 _ = happyFail (happyExpListPerState 36)

action_37 (11) = happyShift action_3
action_37 (12) = happyShift action_4
action_37 (19) = happyShift action_5
action_37 (20) = happyShift action_6
action_37 (28) = happyShift action_7
action_37 (33) = happyShift action_8
action_37 (10) = happyGoto action_50
action_37 _ = happyFail (happyExpListPerState 37)

action_38 (11) = happyShift action_3
action_38 (12) = happyShift action_4
action_38 (19) = happyShift action_5
action_38 (20) = happyShift action_6
action_38 (28) = happyShift action_7
action_38 (33) = happyShift action_8
action_38 (10) = happyGoto action_49
action_38 _ = happyFail (happyExpListPerState 38)

action_39 (11) = happyShift action_3
action_39 (12) = happyShift action_4
action_39 (19) = happyShift action_5
action_39 (20) = happyShift action_6
action_39 (28) = happyShift action_7
action_39 (33) = happyShift action_8
action_39 (10) = happyGoto action_48
action_39 _ = happyFail (happyExpListPerState 39)

action_40 (11) = happyShift action_3
action_40 (12) = happyShift action_4
action_40 (19) = happyShift action_5
action_40 (20) = happyShift action_6
action_40 (28) = happyShift action_7
action_40 (33) = happyShift action_8
action_40 (10) = happyGoto action_47
action_40 _ = happyFail (happyExpListPerState 40)

action_41 (11) = happyShift action_3
action_41 (12) = happyShift action_4
action_41 (19) = happyShift action_5
action_41 (20) = happyShift action_6
action_41 (28) = happyShift action_7
action_41 (33) = happyShift action_8
action_41 (10) = happyGoto action_46
action_41 _ = happyFail (happyExpListPerState 41)

action_42 (11) = happyShift action_3
action_42 (12) = happyShift action_4
action_42 (19) = happyShift action_5
action_42 (20) = happyShift action_6
action_42 (28) = happyShift action_7
action_42 (33) = happyShift action_8
action_42 (10) = happyGoto action_45
action_42 _ = happyFail (happyExpListPerState 42)

action_43 (11) = happyShift action_3
action_43 (12) = happyShift action_4
action_43 (19) = happyShift action_5
action_43 (20) = happyShift action_6
action_43 (28) = happyShift action_7
action_43 (33) = happyShift action_8
action_43 (10) = happyGoto action_44
action_43 _ = happyFail (happyExpListPerState 43)

action_44 (29) = happyShift action_34
action_44 (30) = happyShift action_35
action_44 (31) = happyShift action_36
action_44 (32) = happyShift action_37
action_44 (35) = happyFail []
action_44 (36) = happyFail []
action_44 (37) = happyFail []
action_44 (38) = happyFail []
action_44 (39) = happyFail []
action_44 (40) = happyFail []
action_44 _ = happyReduce_37

action_45 (29) = happyShift action_34
action_45 (30) = happyShift action_35
action_45 (31) = happyShift action_36
action_45 (32) = happyShift action_37
action_45 (35) = happyFail []
action_45 (36) = happyFail []
action_45 (37) = happyFail []
action_45 (38) = happyFail []
action_45 (39) = happyFail []
action_45 (40) = happyFail []
action_45 _ = happyReduce_35

action_46 (29) = happyShift action_34
action_46 (30) = happyShift action_35
action_46 (31) = happyShift action_36
action_46 (32) = happyShift action_37
action_46 (35) = happyFail []
action_46 (36) = happyFail []
action_46 (37) = happyFail []
action_46 (38) = happyFail []
action_46 (39) = happyFail []
action_46 (40) = happyFail []
action_46 _ = happyReduce_33

action_47 (29) = happyShift action_34
action_47 (30) = happyShift action_35
action_47 (31) = happyShift action_36
action_47 (32) = happyShift action_37
action_47 (35) = happyFail []
action_47 (36) = happyFail []
action_47 (37) = happyFail []
action_47 (38) = happyFail []
action_47 (39) = happyFail []
action_47 (40) = happyFail []
action_47 _ = happyReduce_34

action_48 (29) = happyShift action_34
action_48 (30) = happyShift action_35
action_48 (31) = happyShift action_36
action_48 (32) = happyShift action_37
action_48 (35) = happyFail []
action_48 (36) = happyFail []
action_48 (37) = happyFail []
action_48 (38) = happyFail []
action_48 (39) = happyFail []
action_48 (40) = happyFail []
action_48 _ = happyReduce_36

action_49 (29) = happyShift action_34
action_49 (30) = happyShift action_35
action_49 (31) = happyShift action_36
action_49 (32) = happyShift action_37
action_49 (35) = happyFail []
action_49 (36) = happyFail []
action_49 (37) = happyFail []
action_49 (38) = happyFail []
action_49 (39) = happyFail []
action_49 (40) = happyFail []
action_49 _ = happyReduce_38

action_50 _ = happyReduce_26

action_51 _ = happyReduce_25

action_52 (31) = happyShift action_36
action_52 (32) = happyShift action_37
action_52 _ = happyReduce_24

action_53 (31) = happyShift action_36
action_53 (32) = happyShift action_37
action_53 _ = happyReduce_23

action_54 (26) = happyShift action_32
action_54 (29) = happyShift action_34
action_54 (30) = happyShift action_35
action_54 (31) = happyShift action_36
action_54 (32) = happyShift action_37
action_54 (35) = happyShift action_38
action_54 (36) = happyShift action_39
action_54 (37) = happyShift action_40
action_54 (38) = happyShift action_41
action_54 (39) = happyShift action_42
action_54 (40) = happyShift action_43
action_54 _ = happyReduce_40

action_55 (29) = happyShift action_34
action_55 (30) = happyShift action_35
action_55 (31) = happyShift action_36
action_55 (32) = happyShift action_37
action_55 (35) = happyShift action_38
action_55 (36) = happyShift action_39
action_55 (37) = happyShift action_40
action_55 (38) = happyShift action_41
action_55 (39) = happyShift action_42
action_55 (40) = happyShift action_43
action_55 _ = happyReduce_39

action_56 _ = happyReduce_27

action_57 _ = happyReduce_4

action_58 (26) = happyShift action_32
action_58 (27) = happyShift action_33
action_58 (29) = happyShift action_34
action_58 (30) = happyShift action_35
action_58 (31) = happyShift action_36
action_58 (32) = happyShift action_37
action_58 (35) = happyShift action_38
action_58 (36) = happyShift action_39
action_58 (37) = happyShift action_40
action_58 (38) = happyShift action_41
action_58 (39) = happyShift action_42
action_58 (40) = happyShift action_43
action_58 _ = happyReduce_6

action_59 _ = happyReduce_16

action_60 (34) = happyShift action_78
action_60 (43) = happyShift action_77
action_60 _ = happyFail (happyExpListPerState 60)

action_61 _ = happyReduce_17

action_62 (34) = happyShift action_76
action_62 (43) = happyShift action_77
action_62 _ = happyFail (happyExpListPerState 62)

action_63 (34) = happyShift action_75
action_63 (43) = happyShift action_73
action_63 _ = happyFail (happyExpListPerState 63)

action_64 _ = happyReduce_19

action_65 (26) = happyShift action_32
action_65 (27) = happyShift action_33
action_65 (29) = happyShift action_34
action_65 (30) = happyShift action_35
action_65 (31) = happyShift action_36
action_65 (32) = happyShift action_37
action_65 (35) = happyShift action_38
action_65 (36) = happyShift action_39
action_65 (37) = happyShift action_40
action_65 (38) = happyShift action_41
action_65 (39) = happyShift action_42
action_65 (40) = happyShift action_43
action_65 (44) = happyShift action_74
action_65 _ = happyReduce_21

action_66 (34) = happyShift action_72
action_66 (43) = happyShift action_73
action_66 _ = happyFail (happyExpListPerState 66)

action_67 _ = happyReduce_12

action_68 (12) = happyShift action_27
action_68 (13) = happyShift action_13
action_68 (15) = happyShift action_14
action_68 (16) = happyShift action_15
action_68 (17) = happyShift action_16
action_68 (18) = happyShift action_17
action_68 (21) = happyShift action_18
action_68 (24) = happyShift action_19
action_68 (6) = happyGoto action_71
action_68 _ = happyFail (happyExpListPerState 68)

action_69 (12) = happyShift action_27
action_69 (13) = happyShift action_13
action_69 (15) = happyShift action_14
action_69 (16) = happyShift action_15
action_69 (17) = happyShift action_16
action_69 (18) = happyShift action_17
action_69 (21) = happyShift action_18
action_69 (24) = happyShift action_19
action_69 (6) = happyGoto action_70
action_69 _ = happyFail (happyExpListPerState 69)

action_70 _ = happyReduce_15

action_71 (23) = happyShift action_82
action_71 _ = happyReduce_13

action_72 _ = happyReduce_11

action_73 (11) = happyShift action_3
action_73 (12) = happyShift action_4
action_73 (19) = happyShift action_5
action_73 (20) = happyShift action_6
action_73 (28) = happyShift action_7
action_73 (33) = happyShift action_8
action_73 (9) = happyGoto action_81
action_73 (10) = happyGoto action_65
action_73 _ = happyFail (happyExpListPerState 73)

action_74 (11) = happyShift action_80
action_74 _ = happyFail (happyExpListPerState 74)

action_75 _ = happyReduce_10

action_76 _ = happyReduce_8

action_77 (12) = happyShift action_79
action_77 _ = happyFail (happyExpListPerState 77)

action_78 _ = happyReduce_7

action_79 _ = happyReduce_18

action_80 (44) = happyShift action_84
action_80 _ = happyFail (happyExpListPerState 80)

action_81 _ = happyReduce_20

action_82 (12) = happyShift action_27
action_82 (13) = happyShift action_13
action_82 (15) = happyShift action_14
action_82 (16) = happyShift action_15
action_82 (17) = happyShift action_16
action_82 (18) = happyShift action_17
action_82 (21) = happyShift action_18
action_82 (24) = happyShift action_19
action_82 (6) = happyGoto action_83
action_82 _ = happyFail (happyExpListPerState 82)

action_83 _ = happyReduce_14

action_84 (11) = happyShift action_85
action_84 _ = happyFail (happyExpListPerState 84)

action_85 _ = happyReduce_22

happyReduce_1 = happySpecReduce_1  4 happyReduction_1
happyReduction_1 (HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn4
		 (ExpressionInput happy_var_1
	)
happyReduction_1 _  = notHappyAtAll 

happyReduce_2 = happySpecReduce_1  4 happyReduction_2
happyReduction_2 (HappyAbsSyn5  happy_var_1)
	 =  HappyAbsSyn4
		 (StatementsInput happy_var_1
	)
happyReduction_2 _  = notHappyAtAll 

happyReduce_3 = happySpecReduce_1  5 happyReduction_3
happyReduction_3 (HappyAbsSyn6  happy_var_1)
	 =  HappyAbsSyn5
		 ([happy_var_1]
	)
happyReduction_3 _  = notHappyAtAll 

happyReduce_4 = happySpecReduce_3  5 happyReduction_4
happyReduction_4 (HappyAbsSyn6  happy_var_3)
	_
	(HappyAbsSyn5  happy_var_1)
	 =  HappyAbsSyn5
		 (happy_var_1 ++ [happy_var_3]
	)
happyReduction_4 _ _ _  = notHappyAtAll 

happyReduce_5 = happySpecReduce_2  5 happyReduction_5
happyReduction_5 _
	(HappyAbsSyn5  happy_var_1)
	 =  HappyAbsSyn5
		 (happy_var_1
	)
happyReduction_5 _ _  = notHappyAtAll 

happyReduce_6 = happySpecReduce_3  6 happyReduction_6
happyReduction_6 (HappyAbsSyn10  happy_var_3)
	_
	(HappyTerminal (Identifier happy_var_1))
	 =  HappyAbsSyn6
		 (AssignStmt happy_var_1 happy_var_3
	)
happyReduction_6 _ _ _  = notHappyAtAll 

happyReduce_7 = happyReduce 4 6 happyReduction_7
happyReduction_7 (_ `HappyStk`
	(HappyAbsSyn7  happy_var_3) `HappyStk`
	_ `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (ReadStmt happy_var_3
	) `HappyStk` happyRest

happyReduce_8 = happyReduce 4 6 happyReduction_8
happyReduction_8 (_ `HappyStk`
	(HappyAbsSyn7  happy_var_3) `HappyStk`
	_ `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (ReadStmt happy_var_3
	) `HappyStk` happyRest

happyReduce_9 = happySpecReduce_1  6 happyReduction_9
happyReduction_9 _
	 =  HappyAbsSyn6
		 (ReadLineStmt
	)

happyReduce_10 = happyReduce 4 6 happyReduction_10
happyReduction_10 (_ `HappyStk`
	(HappyAbsSyn8  happy_var_3) `HappyStk`
	_ `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (WriteStmt happy_var_3
	) `HappyStk` happyRest

happyReduce_11 = happyReduce 4 6 happyReduction_11
happyReduction_11 (_ `HappyStk`
	(HappyAbsSyn8  happy_var_3) `HappyStk`
	_ `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (WriteLineStmt happy_var_3
	) `HappyStk` happyRest

happyReduce_12 = happySpecReduce_3  6 happyReduction_12
happyReduction_12 _
	_
	_
	 =  HappyAbsSyn6
		 (WriteLineStmt []
	)

happyReduce_13 = happyReduce 4 6 happyReduction_13
happyReduction_13 ((HappyAbsSyn6  happy_var_4) `HappyStk`
	_ `HappyStk`
	(HappyAbsSyn10  happy_var_2) `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (IfStmt happy_var_2 [happy_var_4] Nothing
	) `HappyStk` happyRest

happyReduce_14 = happyReduce 6 6 happyReduction_14
happyReduction_14 ((HappyAbsSyn6  happy_var_6) `HappyStk`
	_ `HappyStk`
	(HappyAbsSyn6  happy_var_4) `HappyStk`
	_ `HappyStk`
	(HappyAbsSyn10  happy_var_2) `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (IfStmt happy_var_2 [happy_var_4] (Just [happy_var_6])
	) `HappyStk` happyRest

happyReduce_15 = happyReduce 4 6 happyReduction_15
happyReduction_15 ((HappyAbsSyn6  happy_var_4) `HappyStk`
	_ `HappyStk`
	(HappyAbsSyn10  happy_var_2) `HappyStk`
	_ `HappyStk`
	happyRest)
	 = HappyAbsSyn6
		 (WhileStmt happy_var_2 [happy_var_4]
	) `HappyStk` happyRest

happyReduce_16 = happySpecReduce_3  6 happyReduction_16
happyReduction_16 _
	(HappyAbsSyn5  happy_var_2)
	_
	 =  HappyAbsSyn6
		 (BlockStmt happy_var_2
	)
happyReduction_16 _ _ _  = notHappyAtAll 

happyReduce_17 = happySpecReduce_1  7 happyReduction_17
happyReduction_17 (HappyTerminal (Identifier happy_var_1))
	 =  HappyAbsSyn7
		 ([happy_var_1]
	)
happyReduction_17 _  = notHappyAtAll 

happyReduce_18 = happySpecReduce_3  7 happyReduction_18
happyReduction_18 (HappyTerminal (Identifier happy_var_3))
	_
	(HappyAbsSyn7  happy_var_1)
	 =  HappyAbsSyn7
		 (happy_var_1 ++ [happy_var_3]
	)
happyReduction_18 _ _ _  = notHappyAtAll 

happyReduce_19 = happySpecReduce_1  8 happyReduction_19
happyReduction_19 (HappyAbsSyn9  happy_var_1)
	 =  HappyAbsSyn8
		 ([happy_var_1]
	)
happyReduction_19 _  = notHappyAtAll 

happyReduce_20 = happySpecReduce_3  8 happyReduction_20
happyReduction_20 (HappyAbsSyn9  happy_var_3)
	_
	(HappyAbsSyn8  happy_var_1)
	 =  HappyAbsSyn8
		 (happy_var_1 ++ [happy_var_3]
	)
happyReduction_20 _ _ _  = notHappyAtAll 

happyReduce_21 = happySpecReduce_1  9 happyReduction_21
happyReduction_21 (HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn9
		 (WriteExpr happy_var_1
	)
happyReduction_21 _  = notHappyAtAll 

happyReduce_22 = happyReduce 5 9 happyReduction_22
happyReduction_22 ((HappyTerminal (Number happy_var_5)) `HappyStk`
	_ `HappyStk`
	(HappyTerminal (Number happy_var_3)) `HappyStk`
	_ `HappyStk`
	(HappyAbsSyn10  happy_var_1) `HappyStk`
	happyRest)
	 = HappyAbsSyn9
		 (WriteFormat happy_var_1 happy_var_3 happy_var_5
	) `HappyStk` happyRest

happyReduce_23 = happySpecReduce_3  10 happyReduction_23
happyReduction_23 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr Add happy_var_1 happy_var_3
	)
happyReduction_23 _ _ _  = notHappyAtAll 

happyReduce_24 = happySpecReduce_3  10 happyReduction_24
happyReduction_24 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr Subtract happy_var_1 happy_var_3
	)
happyReduction_24 _ _ _  = notHappyAtAll 

happyReduce_25 = happySpecReduce_3  10 happyReduction_25
happyReduction_25 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr Multiply happy_var_1 happy_var_3
	)
happyReduction_25 _ _ _  = notHappyAtAll 

happyReduce_26 = happySpecReduce_3  10 happyReduction_26
happyReduction_26 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr Divide happy_var_1 happy_var_3
	)
happyReduction_26 _ _ _  = notHappyAtAll 

happyReduce_27 = happySpecReduce_3  10 happyReduction_27
happyReduction_27 _
	(HappyAbsSyn10  happy_var_2)
	_
	 =  HappyAbsSyn10
		 (happy_var_2
	)
happyReduction_27 _ _ _  = notHappyAtAll 

happyReduce_28 = happySpecReduce_1  10 happyReduction_28
happyReduction_28 (HappyTerminal (Identifier happy_var_1))
	 =  HappyAbsSyn10
		 (VariableExpr happy_var_1
	)
happyReduction_28 _  = notHappyAtAll 

happyReduce_29 = happySpecReduce_1  10 happyReduction_29
happyReduction_29 (HappyTerminal (Number happy_var_1))
	 =  HappyAbsSyn10
		 (NumberExpr happy_var_1
	)
happyReduction_29 _  = notHappyAtAll 

happyReduce_30 = happySpecReduce_1  10 happyReduction_30
happyReduction_30 _
	 =  HappyAbsSyn10
		 (BooleanExpr True
	)

happyReduce_31 = happySpecReduce_1  10 happyReduction_31
happyReduction_31 _
	 =  HappyAbsSyn10
		 (BooleanExpr False
	)

happyReduce_32 = happySpecReduce_2  10 happyReduction_32
happyReduction_32 (HappyAbsSyn10  happy_var_2)
	_
	 =  HappyAbsSyn10
		 (UnaryExpr Not happy_var_2
	)
happyReduction_32 _ _  = notHappyAtAll 

happyReduce_33 = happySpecReduce_3  10 happyReduction_33
happyReduction_33 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr EqualTo happy_var_1 happy_var_3
	)
happyReduction_33 _ _ _  = notHappyAtAll 

happyReduce_34 = happySpecReduce_3  10 happyReduction_34
happyReduction_34 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr NotEqualTo happy_var_1 happy_var_3
	)
happyReduction_34 _ _ _  = notHappyAtAll 

happyReduce_35 = happySpecReduce_3  10 happyReduction_35
happyReduction_35 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr LessThan happy_var_1 happy_var_3
	)
happyReduction_35 _ _ _  = notHappyAtAll 

happyReduce_36 = happySpecReduce_3  10 happyReduction_36
happyReduction_36 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr LessEqualTo happy_var_1 happy_var_3
	)
happyReduction_36 _ _ _  = notHappyAtAll 

happyReduce_37 = happySpecReduce_3  10 happyReduction_37
happyReduction_37 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr GreaterThan happy_var_1 happy_var_3
	)
happyReduction_37 _ _ _  = notHappyAtAll 

happyReduce_38 = happySpecReduce_3  10 happyReduction_38
happyReduction_38 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr GreaterEqualTo happy_var_1 happy_var_3
	)
happyReduction_38 _ _ _  = notHappyAtAll 

happyReduce_39 = happySpecReduce_3  10 happyReduction_39
happyReduction_39 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr And happy_var_1 happy_var_3
	)
happyReduction_39 _ _ _  = notHappyAtAll 

happyReduce_40 = happySpecReduce_3  10 happyReduction_40
happyReduction_40 (HappyAbsSyn10  happy_var_3)
	_
	(HappyAbsSyn10  happy_var_1)
	 =  HappyAbsSyn10
		 (BinaryExpr Or happy_var_1 happy_var_3
	)
happyReduction_40 _ _ _  = notHappyAtAll 

happyNewToken action sts stk [] =
	action 45 45 notHappyAtAll (HappyState action) sts stk []

happyNewToken action sts stk (tk:tks) =
	let cont i = action i i tk (HappyState action) sts stk tks in
	case tk of {
	Number happy_dollar_dollar -> cont 11;
	Identifier happy_dollar_dollar -> cont 12;
	KBegin -> cont 13;
	KEnd -> cont 14;
	KRead -> cont 15;
	KReadln -> cont 16;
	KWrite -> cont 17;
	KWriteln -> cont 18;
	KTrue -> cont 19;
	KFalse -> cont 20;
	KIf -> cont 21;
	KThen -> cont 22;
	KElse -> cont 23;
	KWhile -> cont 24;
	KDo -> cont 25;
	KAnd -> cont 26;
	KOr -> cont 27;
	KNot -> cont 28;
	Plus -> cont 29;
	Minus -> cont 30;
	Times -> cont 31;
	Division -> cont 32;
	LParen -> cont 33;
	RParen -> cont 34;
	GreaterEqual -> cont 35;
	LessEqual -> cont 36;
	NotEqual -> cont 37;
	Equal -> cont 38;
	Less -> cont 39;
	Greater -> cont 40;
	Assign -> cont 41;
	Semicolon -> cont 42;
	Comma -> cont 43;
	Colon -> cont 44;
	_ -> happyError' ((tk:tks), [])
	}

happyError_ explist 45 tk tks = happyError' (tks, explist)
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
