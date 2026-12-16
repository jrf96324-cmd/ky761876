/PROG  BP_FIND
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "Vision find+filter";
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
   2:  !視覺結果取得與篩選 ;
   3:  !OUT: R[20]=1有候選 0無 ;
   4:  !     VR[1] 補正, R[5] 1正 2反 ;
   5:  !============================ ;
   6:  R[20:Find Result]=0 ;
   7:  R[6:Cand Index]=0 ;
   8:  !等待影像處理完成並取數量 ;
   9:  VISION GET_NFOUND 'BP_3D_GEAR' R[1:NFound] ;
  10:  IF R[1:NFound]=0,JMP LBL[99] ;
  11:  ! ;
  12:  LBL[1:Next Cand] ;
  13:  R[6:Cand Index]=R[6:Cand Index]+1 ;
  14:  IF R[6:Cand Index]>R[1:NFound],JMP LBL[99] ;
  15:  !依Z高到低排序 逐一取出 ;
  16:  VISION GET_OFFSET 'BP_3D_GEAR' VR[1] JMP LBL[99] ;
  17:  R[2:ModelID]=VR[1].MODELID ;
  18:  R[3:Height Diff]=VR[1].MES[1] ;
  19:  R[4:Tilt deg]=VR[1].MES[2] ;
  20:  !--- 傾斜過大放棄 --- ;
  21:  IF R[4:Tilt deg]>R[32:Max Tilt deg],JMP LBL[1] ;
  22:  !--- 3D高度判面別 --- ;
  23:  IF R[3:Height Diff]>=R[31:Side H Th mm],JMP LBL[10] ;
  24:  R[5:Side 1F 2B]=2 ;
  25:  JMP LBL[11] ;
  26:  LBL[10] ;
  27:  R[5:Side 1F 2B]=1 ;
  28:  LBL[11] ;
  29:  !--- 2D ModelID 交叉確認 --- ;
  30:  IF (R[5:Side 1F 2B]=1 AND R[2:ModelID]<>R[30:Front ModelID]),JMP LBL[80] ;
  31:  IF (R[5:Side 1F 2B]=2 AND R[2:ModelID]=R[30:Front ModelID]),JMP LBL[80] ;
  32:  !--- 有效候選 --- ;
  33:  R[20:Find Result]=1 ;
  34:  JMP LBL[99] ;
  35:  ! ;
  36:  LBL[80:Side Mismatch] ;
  37:  R[44:Mismatch Cnt]=R[44:Mismatch Cnt]+1 ;
  38:  JMP LBL[1] ;
  39:  ! ;
  40:  LBL[99] ;
/POS
/END
