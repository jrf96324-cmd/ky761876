/PROG  BP_GRIP
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "Gripper ctrl";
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
DEFAULT_GROUP	= *,*,*,*,*;
CONTROL_CODE	= 00000000 00000000;
/MN
   1:  !============================ ;
   2:  !夾爪 AR[1]=1撐開夾持 0收回 ;
   3:  !OUT: R[22]=1 OK 0 NG ;
   4:  !DI[101]=全行程(空夾) ;
   5:  !============================ ;
   6:  R[22:Grip Result]=0 ;
   7:  IF AR[1]=1,JMP LBL[10] ;
   8:  !--- 收回(釋放) --- ;
   9:  DO[101:Grip Expand]=OFF ;
  10:  DO[102:Grip Retract]=ON ;
  11:  $WAITTMOUT=200 ;
  12:  WAIT DI[102:Grip Retracted]=ON TIMEOUT,LBL[90] ;
  13:  R[22:Grip Result]=1 ;
  14:  JMP LBL[99] ;
  15:  ! ;
  16:  LBL[10:Expand] ;
  17:  DO[102:Grip Retract]=OFF ;
  18:  DO[101:Grip Expand]=ON ;
  19:  WAIT .30(sec) ;
  20:  !撐到全行程=孔內無工件 ;
  21:  IF DI[101:Grip Full Stroke]=ON,JMP LBL[99] ;
  22:  R[22:Grip Result]=1 ;
  23:  JMP LBL[99] ;
  24:  ! ;
  25:  LBL[90:Timeout] ;
  26:  DO[121:Vision Warn Lamp]=ON ;
  27:  UALM[4] ;
  28:  DO[121:Vision Warn Lamp]=OFF ;
  29:  LBL[99] ;
/POS
/END
