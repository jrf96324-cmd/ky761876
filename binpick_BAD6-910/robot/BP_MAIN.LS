/PROG  BP_MAIN
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "BAD6-910 BinPick Main";
PROG_SIZE	= 0;
CREATE		= DATE 26-12-16  TIME 09:00:00;
MODIFIED	= DATE 26-12-16  TIME 09:00:00;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 0;
MEMORY_SIZE	= 0;
PROTECT		= READ_WRITE;
TCD:  STACK_SIZE	= 0,
      TASK_PRIORITY	= 50,
      TIME_SLICE	= 0,
      BUSY_LAMP_OFF	= 0,
      ABORT_REQUEST	= 0,
      PAUSE_REQUEST	= 0;
DEFAULT_GROUP	= 1,*,*,*,*;
CONTROL_CODE	= 00000000 00000000;
/MN
   1:  !============================ ;
   2:  !BAD6-910 3D Bin Picking MAIN ;
   3:  !正面(A面凸台朝上)=直接出料 ;
   4:  !反面(B面刻字朝上)=翻轉站翻面 ;
   5:  !============================ ;
   6:  UFRAME_NUM=1 ;
   7:  UTOOL_NUM=1 ;
   8:  OVERRIDE=100% ;
   9:  !--- 參數 --- ;
  10:  R[30:Front ModelID]=1 ;
  11:  R[31:Side H Th mm]=5.0 ;
  12:  R[32:Max Tilt deg]=35 ;
  13:  R[10:No Part Cnt]=0 ;
  14:  !--- 偏移量 --- ;
  15:  PR[1:Approach Tool]=PR[1:Approach Tool]-PR[1:Approach Tool] ;
  16:  PR[1,3:Approach Tool]=(-80) ;
  17:  !--- 原點 --- ;
  18:  LBL[1:Home] ;
  19:  J P[1:Home] 100% FINE ;
  20:  CALL BP_GRIP(0) ;
  21:  !機器人在視野外 先取像 ;
  22:  VISION RUN_FIND 'BP_3D_GEAR' ;
  23:  ! ;
  24:  LBL[10:Cycle] ;
  25:  !(1)翻轉台B已翻好 優先取出 ;
  26:  IF DI[116:Flip B Part]=ON,CALL BP_FLIP(2) ;
  27:  !(2)A有料 B空 翻轉原位 啟動翻轉 ;
  28:  IF (DI[111:Flip A Part]=ON AND DI[116:Flip B Part]=OFF AND DI[113:Flip Home]=ON),CALL BP_FLIP(3) ;
  29:  !(3)取視覺結果(含傾斜/正反一致過濾) ;
  30:  CALL BP_FIND ;
  31:  IF R[20:Find Result]=0,JMP LBL[50] ;
  32:  R[10:No Part Cnt]=0 ;
  33:  !(4)料箱取料(離開視野後自動觸發下次取像) ;
  34:  CALL BP_PICK ;
  35:  IF R[21:Pick Result]=0,JMP LBL[60] ;
  36:  !(5)正反分流 ;
  37:  IF R[5:Side 1F 2B]=1,JMP LBL[20] ;
  38:  CALL BP_FLIP(1) ;
  39:  JMP LBL[10] ;
  40:  ! ;
  41:  LBL[20:Front] ;
  42:  R[41:Front Cnt]=R[41:Front Cnt]+1 ;
  43:  CALL BP_PLACE ;
  44:  JMP LBL[10] ;
  45:  ! ;
  46:  LBL[50:No Candidate] ;
  47:  R[10:No Part Cnt]=R[10:No Part Cnt]+1 ;
  48:  IF R[10:No Part Cnt]>=3,JMP LBL[90] ;
  49:  WAIT .50(sec) ;
  50:  VISION RUN_FIND 'BP_3D_GEAR' ;
  51:  JMP LBL[10] ;
  52:  ! ;
  53:  LBL[60:Pick NG] ;
  54:  R[43:Pick NG Cnt]=R[43:Pick NG Cnt]+1 ;
  55:  !BP_PICK已退出視野並觸發取像 ;
  56:  JMP LBL[10] ;
  57:  ! ;
  58:  LBL[90:Bin Empty] ;
  59:  !先清空翻轉站 ;
  60:  IF DI[116:Flip B Part]=ON,CALL BP_FLIP(2) ;
  61:  J P[1:Home] 100% FINE ;
  62:  DO[120:Bin Empty Req]=ON ;
  63:  UALM[1] ;
  64:  !補料後按 START 繼續 ;
  65:  DO[120:Bin Empty Req]=OFF ;
  66:  R[10:No Part Cnt]=0 ;
  67:  VISION RUN_FIND 'BP_3D_GEAR' ;
  68:  JMP LBL[10] ;
/POS
P[1:"Home"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   250.000  mm,	Y =  -350.000  mm,	Z =   450.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
/END
