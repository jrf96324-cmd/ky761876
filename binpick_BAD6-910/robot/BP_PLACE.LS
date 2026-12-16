/PROG  BP_PLACE
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "Place to outfeed";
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
   2:  !放置出料 (A面朝上) ;
   3:  !============================ ;
   4:  $WAITTMOUT=1000 ;
   5:  WAIT DI[120:Out Ready]=ON TIMEOUT,LBL[90] ;
   6:  J P[30:Out Above] 100% CNT30 ;
   7:  L P[31:Out Place] 300mm/sec FINE ;
   8:  CALL BP_GRIP(0) ;
   9:  L P[30:Out Above] 1000mm/sec CNT50 ;
  10:  DO[122:Out Done]=PULSE,0.2sec ;
  11:  R[40:Total Cnt]=R[40:Total Cnt]+1 ;
  12:  JMP LBL[99] ;
  13:  ! ;
  14:  LBL[90:Out Not Ready] ;
  15:  UALM[5] ;
  16:  JMP LBL[99] ;
  17:  LBL[99] ;
/POS
P[30:"Out Above"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   250.000  mm,	Y =  -650.000  mm,	Z =   250.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
P[31:"Out Place"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   250.000  mm,	Y =  -650.000  mm,	Z =    60.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
/END
