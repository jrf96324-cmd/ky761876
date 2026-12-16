/PROG  BP_PICK
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "Bin pick ID grip";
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
   2:  !料箱取料 (ID撐內孔) ;
   3:  !IN : VR[1], R[5] 1正 2反 ;
   4:  !OUT: R[21]=1 OK 0 NG ;
   5:  !============================ ;
   6:  R[21:Pick Result]=0 ;
   7:  CALL BP_GRIP(0) ;
   8:  IF R[5:Side 1F 2B]=2,JMP LBL[20] ;
   9:  !--- A面朝上 參考位置 P[10] --- ;
  10:  L P[10:Pick A Ref] 1500mm/sec CNT50 VOFFSET,VR[1] Tool_Offset,PR[1:Approach Tool] ;
  11:  L P[10:Pick A Ref] 200mm/sec FINE VOFFSET,VR[1] ;
  12:  CALL BP_GRIP(1) ;
  13:  !沿工具軸退出內孔 ;
  14:  L P[10:Pick A Ref] 400mm/sec CNT30 VOFFSET,VR[1] Tool_Offset,PR[1:Approach Tool] ;
  15:  JMP LBL[30] ;
  16:  ! ;
  17:  LBL[20:Back] ;
  18:  !--- B面朝上 參考位置 P[11] --- ;
  19:  L P[11:Pick B Ref] 1500mm/sec CNT50 VOFFSET,VR[1] Tool_Offset,PR[1:Approach Tool] ;
  20:  L P[11:Pick B Ref] 200mm/sec FINE VOFFSET,VR[1] ;
  21:  CALL BP_GRIP(1) ;
  22:  L P[11:Pick B Ref] 400mm/sec CNT30 VOFFSET,VR[1] Tool_Offset,PR[1:Approach Tool] ;
  23:  ! ;
  24:  LBL[30:Check] ;
  25:  WAIT .10(sec) ;
  26:  IF (R[22:Grip Result]=1 AND DI[103:Grip Part]=ON),JMP LBL[40] ;
  27:  !--- 夾持失敗: 料箱上方放開 --- ;
  28:  CALL BP_GRIP(0) ;
  29:  L P[2:Bin Exit] 2000mm/sec FINE ;
  30:  VISION RUN_FIND 'BP_3D_GEAR' ;
  31:  JMP LBL[99] ;
  32:  ! ;
  33:  LBL[40:OK] ;
  34:  !離開相機視野即觸發下次取像 ;
  35:  L P[2:Bin Exit] 2000mm/sec CNT80 ;
  36:  VISION RUN_FIND 'BP_3D_GEAR' ;
  37:  R[21:Pick Result]=1 ;
  38:  LBL[99] ;
/POS
P[2:"Bin Exit"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   450.000  mm,	Y =  -150.000  mm,	Z =   450.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
P[10:"Pick A Ref"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   500.000  mm,	Y =   150.000  mm,	Z =    95.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
P[11:"Pick B Ref"]{
   GP1:
	UF : 1, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   500.000  mm,	Y =   150.000  mm,	Z =    87.000  mm,
	W =   180.000 deg,	P =     0.000 deg,	R =     0.000 deg
};
/END
