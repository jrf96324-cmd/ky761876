/PROG  BP_FLIP
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "Flip station";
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
   2:  !翻轉站 AR[1]: ;
   3:  ! 1=反面件放治具A ;
   4:  ! 2=取治具B(已翻正)放出料 ;
   5:  ! 3=啟動翻轉 ;
   6:  !============================ ;
   7:  SELECT AR[1]=1,JMP LBL[1] ;
   8:         =2,JMP LBL[2] ;
   9:         =3,JMP LBL[3] ;
  10:         ELSE,JMP LBL[99] ;
  11:  ! ;
  12:  LBL[1:Place A] ;
  13:  $WAITTMOUT=500 ;
  14:  WAIT (DI[111:Flip A Part]=OFF AND DI[113:Flip Home]=ON) TIMEOUT,LBL[91] ;
  15:  J P[20:Flip A Above] 100% CNT30 ;
  16:  L P[21:Flip A Place] 300mm/sec FINE ;
  17:  CALL BP_GRIP(0) ;
  18:  L P[20:Flip A Above] 1000mm/sec CNT30 ;
  19:  R[42:Flip Cnt]=R[42:Flip Cnt]+1 ;
  20:  !B空即立刻翻 機器人不等待 ;
  21:  IF (DI[116:Flip B Part]=OFF AND DI[113:Flip Home]=ON),JMP LBL[3] ;
  22:  JMP LBL[99] ;
  23:  ! ;
  24:  LBL[2:Take B] ;
  25:  J P[22:Flip B Above] 100% CNT30 ;
  26:  L P[23:Flip B Pick] 200mm/sec FINE ;
  27:  CALL BP_GRIP(1) ;
  28:  L P[22:Flip B Above] 600mm/sec CNT30 ;
  29:  IF (R[22:Grip Result]=0 OR DI[103:Grip Part]=OFF),JMP LBL[92] ;
  30:  R[5:Side 1F 2B]=1 ;
  31:  CALL BP_PLACE ;
  32:  JMP LBL[99] ;
  33:  ! ;
  34:  LBL[3:Start Flip] ;
  35:  DO[111:Flip Start]=PULSE,0.5sec ;
  36:  JMP LBL[99] ;
  37:  ! ;
  38:  LBL[91:A Not Ready] ;
  39:  UALM[2] ;
  40:  JMP LBL[1] ;
  41:  LBL[92:B Grip NG] ;
  42:  CALL BP_GRIP(0) ;
  43:  UALM[3] ;
  44:  LBL[99] ;
/POS
P[20:"Flip A Above"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =  -150.000  mm,	Y =  -450.000  mm,	Z =   250.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
P[21:"Flip A Place"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =  -150.000  mm,	Y =  -450.000  mm,	Z =   105.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
P[22:"Flip B Above"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =  -150.000  mm,	Y =  -600.000  mm,	Z =   250.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
P[23:"Flip B Pick"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =  -150.000  mm,	Y =  -600.000  mm,	Z =   112.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
/END
