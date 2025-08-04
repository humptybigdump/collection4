!-----Version: 03.01.2012
!               ************
!               * prtcal.f *
!               ************
!     Subroutines for printing the result
!
!     Any suggestions, complaints or comments are greatly appreciated
!     by the author and should be sent to:
!
!          Christian de Capitani
!          Mineralogisch-Petrographisches Institut
!          Universitaet Basel
!          Bernoullistrasse 30
!          CH-4056 BASEL
!
!
      SUBROUTINE PRTCAL
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!	
      LOGICAL*4 ISASOLID(COMAX)
      COMMON /LOSOLID/ ISASOLID
!
!-----END OF COMMON VARIABLES
      INTEGER*4 I,II,I001,I002,IS,IL,IE,LL,ILX,IK,JJ,IX1,K,IP,J,IPH
      LOGICAL*4 SPACE,AFAIL(EMAX),WHS,WHNS,WHH2O,WHSH2O,WHNSH2O
      CHARACTER*16 TEXT(COMAX)
      CHARACTER*133 CH001
      CHARACTER*32 CH16,CHTXT
      CHARACTER*24 CH12
      CHARACTER*2 CH2
      REAL*8 SUMM(COMAX),EXPO,ACT,XACT,SUMME,NNPC,AR001(EMAX),F001, &
      TOTAL,F002,F003,F004,VPRO,WPRO,DENS,X16,MUE(EMAX),COEF(COMAX), &
      FEM1,FEM2,MGM1,MGM2,OPXKD,DENS2,ZERO,DXP,DG1,DG2,PVOR
!----- variables on last line are for the opx-kd
!----- 
!----- SECO is used to print solution compositions for ini
!----- is set false in PROREAD. True if prtcod>10
!      SECO=.TRUE.
      ZERO=0.0D0
      DXP=P/1.0D5
      FEM1=0.0D0
      FEM2=0.0D0
      MGM1=0.0D0
      MGM2=0.0D0
      OPXKD=0.0D0
      WHS=.FALSE.
      WHNS=.FALSE.
      WHH2O=.FALSE.
      WHSH2O=.FALSE.
      WHNSH2O=.FALSE.
!---- check for stable endmembers
      DO I=1,NUN
      IF (EMCODE(I).EQ.0) THEN
      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      WRITE (UNIT=6,FMT='(''stable endmember '',A16)') NAME(NUMMER(I))
      IS=EMSOL(NUMMER(I))
      DO II=1,NEND(IS)
      XXEM(II)=0.0D0
      END DO
      XXEM(EMNR(NUMMER(I)))=1.0D0
      CALL NEWPH(IS)
!      IF (G(I).NE.G(NMAX)) THEN
!      WRITE (UNIT=6,FMT='(''Gi, Gnmax  '',1PE14.7,2X,1PE14.7)') &
!      G(I),G(NMAX)
!      END IF
      I001=I
      I002=NMAX
      CALL COLCHG(I001,I002)
      NN(I)=NN(NMAX)
      NN(NMAX)=0.0D0
      END IF
      END IF
      END DO
!---- end check for stable endmembers
!---- ordnen nach Nummern (Solutions first)
      IF (PRTLOG(10)) DRU=.FALSE.
      I=1
! GE replaced with GT, aug2009
   10 IF (I.GT.NUN-1) GOTO 1
      IF ((NUMMER(I+1).LT.NUMMER(I)).OR.(NUMMER(I).EQ.0.AND. &
      NUMMER(I+1).EQ.0.AND.EMCODE(I+1).LT.EMCODE(I))) THEN
      I001=I+1
      CALL COLCHG(I,I001)
      I=I-1
      ELSE
      I=I+1
      END IF
      IF (I.EQ.0) I=2
      GOTO 10
    1 CALL MULCHK
      CALL NAMESTPH
!cdcmar08
! GE replaced with GT, aug2009
!---- ordnen Solutions
      I=1
   11 IF (I.GT.NUN2-1) GOTO 2
      IF (EMCODE(I).EQ.EMCODE(I+1).AND. &
      STSOLCOD(I+1).LT.STSOLCOD(I)) THEN
      I001=I+1
      CALL COLCHG(I,I001)
      I002=STSOLCOD(I)
      STSOLCOD(I)=STSOLCOD(I001)
      STSOLCOD(I001)=I002
      CH16=STPHNAM(I)
      STPHNAM(I)=STPHNAM(I001)
      STPHNAM(I001)=CH16
      CH16=SHORTNAM(I)
      SHORTNAM(I)=SHORTNAM(I001)
      SHORTNAM(I001)=CH16
!     STPHCOD ist sowieso gleich
      I=I-1
      ELSE
      I=I+1
      END IF
      IF (I.EQ.0) I=2
      GOTO 11
    2 CONTINUE
!-----
      GGTOT=0.0D0
      DO 491,I=1,NUN
      SUMME=0.0D0
      DO 490,II=1,NUN2
  490 SUMME=SUMME+NN(II)*X(II,I)
  491 GGTOT=GGTOT+SUMME*GG(I)
!DC09okt06      GGTOT=-GGTOT
      GGTOT=-GGTOT
      TOTAL=GGTOT
!*****
!----- with prtlog(11) the following has to be made by the main program
      IF (PRTLOG(9)) THEN
      NROWTBL=NROWTBL+1
      IF (NROWTBL.GT.MAXTBL) THEN
      WRITE (UNIT=6,FMT='(''too many rows: calculation stopped'')')
      NROWTBL=NROWTBL-1
!C      CALL PRTTBL
      PRTLOG(9)=.FALSE.
      GOTO 20
!C      STOP
      END IF
!---
      DO 600,I=1,NVARTBL
  600 OUTTBL(NROWTBL,I)=0.0D0
!-----general variables
!wien09      CH16='loop'
      CH16=':NR(step)'
      X16=DBLE(NROWTBL)
      CALL SETTBL(CH16,X16)
      CH16=':Temperature'
      X16=TC
      CALL SETTBL(CH16,X16)
      CH16=':Pressure'
      X16=P
      CALL SETTBL(CH16,X16)
      CH16='G_system'
      X16=GGTOT
      CALL SETTBL(CH16,X16)
!
      CALL DSDV
!
!-----bulk composition
      DO 480,I=1,NUN
      CH16='blk_'//CHNAME(I)
      X16=BULK(I)
      CALL SETTBL(CH16,X16)
  480 CONTINUE
      END IF
!*****
      IF (PRTLOG(10)) THEN
      NROWTBL=NROWTBL+1
      CH16='G_system'
      X16=GGTOT
      CALL SETMAP(CH16,X16)
!
      CALL DSDV10
!
      END IF
!*****
   20 CALL VOLCALC
!----- falls nur solids, muss DSDV nach VOLCALC aufgerufen werden
!----- (auch in subroutine RECHG ... IF (ISASOLID(I)) ....
!      IF (PRTLOG(9)) CALL DSDV
!=====
      IF (PRTLOG(6).OR.PRTLOG(7).OR.PRTLOG(8)) THEN
      SPACE=.TRUE.
      DO 502,I=1,NUN2
      IF (NUMMER(I).LE.0) THEN
      TEXT(I)=SOLNAM(EMCODE(I))
      ELSE
      TEXT(I)=NAME(NUMMER(I))
      END IF
      IF (NUMMER(I).LE.NUN.AND.NUMMER(I).NE.0) SPACE=.FALSE.
  502 CONTINUE
!     CALL TRENNE(132)
!10-A-
      IF (DRU) THEN
!-----
!----- determine which headers to print
      DO I=1,NUN2
        IF (ISASOLID(I)) THEN
          WHS=.TRUE.
          IF (H2OM(I).GT.0.0D0) THEN
            WHH2O=.TRUE.
            WHSH2O=.TRUE.
          END IF
        ELSE
          WHNS=.TRUE.
          IF (H2OM(I).GT.0.0D0) THEN
            WHH2O=.TRUE.
            WHNSH2O=.TRUE.
          END IF
        END IF
      END DO
!-----
!----- hier Volumen mit dG/dP, volume check
      DO I=1,NUN2
        IPH=I
        CALL SORTOFNURVONPT
        CALL RECHG2(IPH,DG1)
        PVOR=P
        P=P+DXP
        CALL SORTOFNURVONPT
        CALL RECHG2(IPH,DG2)
        VOLPH2(I)=(DG2-DG1)/DXP*10.0D0
        VOLM2(I)=VOLPH2(I)/NN(I)
        P=PVOR
        CALL SORTOFNURVONPT
      END DO
!-----
!-----
      WRITE (*,100)
      WRITE (out,100)
  100 FORMAT (/ &
      ' -----------------------'/ &
      ' equilibrium assemblage:'/ &
      ' -----------------------')
      I001=LOO1-1
      I002=LOO1A
!23456789.123456789.123456789.123456789.123456789.123456789.123456789.
      WRITE (*,102) P,PGAS,TC,T,NUN2,I001,I002,NMAXMAX,GNOM, &
      BLKSHIFT,GTOT,TOTAL,DISTAMAX,R
      WRITE (out,102) P,PGAS,TC,T,NUN2,I001,I002,NMAXMAX,GNOM, &
      BLKSHIFT,GTOT,TOTAL,DISTAMAX,R
  102 FORMAT (/2X,'P =',F9.2,' bar',7X,'P(Gas) =',F9.2,' bar     T =', &
      F8.2,' C    =',F8.2,' K'/2X,'stable phases:',I4,5X,'loop =',I4, &
      5X,'loop2 =',I4,5X,'max.phases =',I7,8X,'gcalc =',I10,7X, &
      'blkshift =',1PE12.5, &
      /2X,'G(-) =',1PE12.5,0P,5X,'G(System) =',F15.2,5X,'stepsize =', &
      1PE12.5,0P,5X,'R =',F14.7)
      IF (.NOT.SPACE) WRITE (UNIT=scr,FMT=104)
      IF (.NOT.SPACE) WRITE (UNIT=out,FMT=104)
  104 FORMAT (/' Composition may be outside space defined by phases')
      IF (I001.GE.LO1MAX) WRITE (UNIT=scr,FMT=106)
      IF (I001.GE.LO1MAX) WRITE (UNIT=out,FMT=106)
  106 FORMAT (/' Equilibrium not reached after maximum number of', &
      ' loops. Compare columns "activity" and "act.(x)" below')
      END IF
!10-B-
      IF (NUN2.LE.0) RETURN
      END IF
      IF (PRTLOG(6)) THEN
!10-A-
      IF (DRU) THEN
      WRITE (UNIT=scr,FMT=108)
      WRITE (UNIT=out,FMT=108)
  108 FORMAT(//9X,'phase',19X,'N',9X,'mol%',35X,'x',14X,'x', &
      9X,'activity',7X,'act.(x)'/ &
      9X,'-----',19X,'-',9X,'----',35X,'-',14X,'-', &
      9X,'--------',7X,'-------')
      END IF
!10-B-
      SUMME=0.0D0
      DO 503,I=1,NUN2
  503 SUMME=SUMME+DABS(NN(I))
!-----
!-510-
      DO 510,I=1,NUN2
      NNPC=(NN(I)/SUMME)*100.0D0
      WRITE (UNIT=CH001,FMT=110) NUMMER(I),EMCODE(I),STPHNAM(I),NN(I), &
      NNPC
  110 FORMAT (1X,I3,I3,2X,A16,3X,F11.6,1X,F11.6)
!+++++
!*****
      IF (PRTLOG(9).OR.PRTLOG(11)) THEN
!wien09      CH16='n_'//STPHNAM(I)
      CH16='n_'//SHORTNAM(I)
      X16=NN(I)
      CALL SETTBL(CH16,X16)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CH16='n_'//SOLNAM(EMSOL(NUMMER(I)))
!      X16=NN(I)
!      CALL SETTBL(CH16,X16)
!      CH16='x_'//TEXT(I)
!      X16=1.0D0
!      CALL SETTBL(CH16,X16)
!      CH16='act_'//TEXT(I)
!      X16=1.0D0
!      CALL SETTBL(CH16,X16)
!      END IF
!      END IF
!
      END IF
!*****
      IF (PRTLOG(10)) THEN
!wien09      CH16='n_'//STPHNAM(I)
      CH16='n_'//SHORTNAM(I)
      X16=NN(I)
      CALL SETMAP(CH16,X16)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CH16='n_'//SOLNAM(EMSOL(NUMMER(I)))
!      X16=NN(I)
!      CALL SETMAP(CH16,X16)
!      CH16='x_'//TEXT(I)
!      X16=1.0D0
!      CALL SETMAP(CH16,X16)
!C      CH16='act_'//TEXT(I)
!C      X16=1.0D0
!C      CALL SETMAP(CH16,X16)
!      END IF
!      END IF
!
      END IF
!*****
      IF (EMCODE(I).GT.0) THEN
      SPACE=.FALSE.
      IS=EMCODE(I)
      DO 504,I001=1,EMAX
  504 AR001(I001)=XEM(I,I001)
      CALL MUECAL(IS,AR001,MUE)
!+++++
!*****
!cdcFeb2011
      IF (SECO) THEN
!      IF (STPHNAM(I)(1:5).EQ.'ClAMP') THEN
!      OPEN (UNIT=60,FILE='seco',STATUS='UNKNOWN',ACCESS='APPEND')
!      WRITE (UNIT=60,FMT='(A16,100(3X,1PE12.5))') &
!      STPHNAM(I),(XEM(I,II),II=1,NEND(IS))
!      CLOSE (UNIT=60)
!      END IF
!=====Jul2011
      CALL LABLA(SOLNAM(IS),I001)
      OPEN (UNIT=60,FILE='seco_'//SOLNAM(IS)(1:I001), &
      STATUS='UNKNOWN',ACCESS='APPEND')
      WRITE (UNIT=60,FMT='(F8.2,2X,F10.1,100(2X,A16))') &
      TC,P,(NAME(EM(IS,II)),II=1,NEND(IS))
      WRITE (UNIT=60,FMT='(100(3X,1PE15.8))') &
      (XEM(I,II),II=1,NEND(IS))
      CLOSE (UNIT=60)
!=====
      END IF
!*****
!*****
      DO 505,II=1,NEND(IS)
      AFAIL(II)=.FALSE.
      EXPO=-GG(EM(IS,II))/RT
      IF (EXPO.LT.-150) THEN
      ACT=0.0D0
      ELSE
!test
      IF (EXPO.GT.200) THEN
      WRITE (UNIT=6,FMT='(''prtcal01: expo= '',1PE12.5)') EXPO
      WRITE (UNIT=out,FMT='(''prtcal01: expo= '',1PE12.5)') EXPO
      END IF
!test
      ACT=DEXP(EXPO)
      END IF
      EXPO=(MUE(II)-GG(EM(IS,II)))/RT
      IF (EXPO.LT.-150) THEN
      XACT=0.0D0
      ELSE
!test
      IF (EXPO.GT.200) THEN
      WRITE (UNIT=6,FMT='(''prtcal02: expo= '',1PE12.5)') EXPO
      WRITE (UNIT=out,FMT='(''prtcal02: expo= '',1PE12.5)') EXPO
      END IF
!test
      XACT=DEXP(EXPO)
      END IF
      IF (DABS(ACT-XACT).GT.1D-4) THEN
      CH2='**'
      SPACE=.TRUE.
      AFAIL(II)=.TRUE.
      ELSE
      CH2='  '
      END IF
      WRITE (UNIT=CH001(61:),FMT=112) NAME(EM(IS,II)),CH2, &
      XEM(I,II),XEM(I,II),ACT,XACT
  112 FORMAT (A16,A2,F9.6,2X,3(2X,1PE12.5))
!*****
      CALL LABLA(ABK(EM(IS,II)),I001)
!wien09      CHTXT=ABK(EM(IS,II))(1:I001)//'_'//STPHNAM(I)
      CHTXT=ABK(EM(IS,II))(1:I001)//'_'//SHORTNAM(I)
      IF (PRTLOG(9).OR.PRTLOG(11)) THEN
      CH16='n_'//CHTXT
      X16=XEM(I,II)*NN(I)
      IF (PRTLOG(9)) CALL SETTBL(CH16,X16)
      CH16='x_'//CHTXT
      X16=XEM(I,II)
      CALL SETTBL(CH16,X16)
      CH16='a_'//CHTXT
      X16=ACT
      CALL SETTBL(CH16,X16)
      END IF
!*****
      IF (PRTLOG(10)) THEN
      CALL LABLA(ABK(EM(IS,II)),I001)
!wien09      CHTXT=ABK(EM(IS,II))(1:I001)//'_'//STPHNAM(I)
      CHTXT=ABK(EM(IS,II))(1:I001)//'_'//SHORTNAM(I)
!      CH16='nSOL_'//CHTXT
!      X16=XEM(I,II)*NN(I)
!      CALL SETMAP(CH16,X16)
      CH16='x_'//CHTXT
      X16=XEM(I,II)
      CALL SETMAP(CH16,X16)
!      CH16='actSOL_'//CHTXT
!      X16=ACT
!      CALL SETMAP(CH16,X16)
      END IF
!*****
!10-A-
      IF (DRU) THEN
      IF (CH001(1:4).EQ.'    ') THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      ELSE
!dC
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      END IF
      END IF
!10-B-
  505 CH001=' '
!+++++
      IF (SPACE.AND.(DRU)) THEN
      WRITE (UNIT=scr,FMT='('' '')')
      WRITE (UNIT=out,FMT='('' '')')
      DO 506,II=1,NEND(IS)
      IF (AFAIL(II)) THEN
      WRITE (6,114) NAME(EM(IS,II)),MUE(II)
      WRITE (out,114) NAME(EM(IS,II)),MUE(II)
  114 FORMAT (76X,'** activity test: ',A16,': ', &
      ' mue = ',1PE12.5)
      END IF
  506 CONTINUE
      END IF
!+++++
      IF (NSITE(IS).GT.0.AND.CHSITE(IS,1).NE.' ') THEN
      DO 507,ILX=1,NSIEL(IS)
      XELSI(IS,ILX)=0.0D0
      DO 507,IK=1,NEMQQ(IS,ILX)
      IE=EMQQ(IS,ILX,IK)
  507 XELSI(IS,ILX)=XELSI(IS,ILX)+EMXX(IS,ILX,IE)*XEM(I,IE)
!!    das folgende muesste vielleicht noch hier hin kommen
!      IX1=0
!      DO II=1,NSITE(IS)
!       DO K=1,NELPS(IS,II)
!        IX1=IX1+1
!        XEL(IS,II,K)=XELSI(IS,IX1)
!       END DO
!      END DO
!!
!-----
      CH001=' '
      ILX=0
!---- for opx-kd
      FEM1=0.0D0
      FEM2=0.0D0
      MGM1=0.0D0
      MGM2=0.0D0
      OPXKD=0.0D0
!----
      DO 509,II=1,NSITE(IS)
!10-A-
      IF (DRU) THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      END IF
!10-B-
      CH001=' '
      DO 509,IL=1,NELPS(IS,II)
      ILX=ILX+1
      IF (XELSI(IS,ILX).NE.0.0D0) THEN
      CH12=' '
!---- for opx-kd
      IF (SIEL(IS,ILX).EQ.'Fe(M1)') FEM1=XELSI(IS,ILX)
      IF (SIEL(IS,ILX).EQ.'Fe(M2)') FEM2=XELSI(IS,ILX)
      IF (SIEL(IS,ILX).EQ.'Mg(M1)') MGM1=XELSI(IS,ILX)
      IF (SIEL(IS,ILX).EQ.'Mg(M2)') MGM2=XELSI(IS,ILX)
!----
      WRITE (UNIT=CH12,FMT='(''['',A8)') SIEL(IS,ILX)
      CALL LABLA(CH12,LL)
      WRITE (UNIT=CH12(LL+1:),FMT='('']'')')
      CALL LABLA(CH001,LL)
      IF (LL.GT.110) THEN
!10-A-
      IF (DRU) THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      END IF
!10-B-
      CH001=' '
      LL=0
      END IF
      IF (LL.EQ.0) LL=24
      WRITE (UNIT=CH001(LL+6:),FMT='(A12,''='',F9.6)') &
       CH12,XELSI(IS,ILX)
!*****
      IF (PRTLOG(9)) THEN
      CALL LABLA(CH12,LL)
!wien09      CH16=CH12(1:LL)//'_'//STPHNAM(I)
      CH16='x_'//CH12(2:LL-1)//'_'//SHORTNAM(I)
      X16=XELSI(IS,ILX)
      CALL SETTBL(CH16,X16)
      END IF
!*****
      END IF
  509 CONTINUE
!10-A-
!---- last line for site occupancies of solution phases:
      IF (DRU) THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      END IF
      END IF
!+++
!---- for opx-kd
      IF (MGM2.NE.0.0D0.AND.FEM1.NE.0.0D0.AND. &
      MGM1.NE.0.0D0.AND.FEM2.NE.0.0D0) THEN
      OPXKD=DLOG(FEM2*MGM1/(MGM2*FEM1))
      IF (DRU) THEN
      WRITE (UNIT=scr,FMT='(28X,'' lnKD(ord)   ='',F9.6)') OPXKD
      WRITE (UNIT=out,FMT='(28X,'' lnKD(ord)   ='',F9.6)') OPXKD
      END IF
!*****
      IF (PRTLOG(9)) THEN
      CH16='lnKD(ord)'
      X16=OPXKD
      CALL SETTBL(CH16,X16)
      END IF
      END IF
!*****
!----
!---- for non-solution phases:
      ELSE
      IF (DRU) THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      END IF
      END IF
!10-B-
      IF (DRU) THEN
      IF (MGFE(I).NE.0.0D0.AND.MGFE(I).NE.1.0D0) THEN
       WRITE (UNIT=scr,FMT='(29X,''Mg/(Fe+Mg)  ='',F9.6)') MGFE(I)
       WRITE (UNIT=out,FMT='(29X,''Mg/(Fe+Mg)  ='',F9.6)') MGFE(I)
      END IF
      IF (SIPFU(I).NE.0) THEN
       WRITE (UNIT=scr,FMT='(29X,''Si(pfu)     ='',F9.6)') SIPFU(I)
       WRITE (UNIT=out,FMT='(29X,''Si(pfu)     ='',F9.6)') SIPFU(I)
      END IF
      IF (ALPFU(I).NE.0) THEN
       WRITE (UNIT=scr,FMT='(29X,''Al(pfu)     ='',F9.6)') ALPFU(I)
       WRITE (UNIT=out,FMT='(29X,''Al(pfu)     ='',F9.6)') ALPFU(I)
      END IF
      WRITE (UNIT=scr,FMT='('' '')')
      WRITE (UNIT=out,FMT='('' '')')
      END IF
!+++++
!+++++
  510 CONTINUE
!+++++ check for KD (Fe-Mg)
      DO I=1,NUN2
       IF (MGFE(I).NE.0.0D0.AND.MGFE(I).NE.1.0D0) THEN
        DO J=I+1,NUN2
         IF (MGFE(J).NE.0.0D0.AND.MGFE(J).NE.1.0D0) THEN
          F001=(MGFE(J)*(1.0D0-MGFE(I)))/(MGFE(I)*(1.0D0-MGFE(J)))
!----
      IF (DRU) THEN
      CH001=' '
      CALL LABLA(TEXT(I),I001)
      CALL LABLA(TEXT(J),I002)
      WRITE (CH001,156) TEXT(I)(1:I001),TEXT(J)(1:I002)
  156 FORMAT(' (Fe/Mg): ',A,' - ',A)
      WRITE (CH001(39:),158) F001,DLOG(F001)
  158 FORMAT('KD = ',F10.4,5X,'ln(KD) = ',F9.4)
      CALL PUST(scr,CH001)
      END IF
!*****
!      IF (PRTLOG(9)) THEN
!      CALL LABLA(SHORTNAM(I),I001)
!      CALL LABLA(SHORTNAM(J),I002)
!      CH16='LnKD'//SHORTNAM(I)(1:i001)//SHORTNAM(J)(1:I002)
!      X16=DLOG(F001)
!      CALL SETTBL(CH16,X16)
!      END IF
!*****
         END IF
        END DO
       END IF
      END DO
!+++++ check for excluded phases
      IF (DRU) THEN
      IF (SEXCL.GT.0.OR.PEXCL.GT.0) THEN
       WRITE (UNIT=scr,FMT='(89A1)') ('-',I=1,89)
       WRITE (UNIT=out,FMT='(89A1)') ('-',I=1,89)
       WRITE (scr,160)
       WRITE (out,160)
  160  FORMAT(' Excluded phases',14X,'G[J/mol]',7X,'V[ccm]',30X,'x')
       WRITE (UNIT=scr,FMT='(89A1)') ('-',I=1,89)
       WRITE (UNIT=out,FMT='(89A1)') ('-',I=1,89)
      END IF
!----
!
!      DO I=1,NUN
!       WRITE (UNIT=scr,FMT='(89A1)') ('-',J=1,11)
!       WRITE (UNIT=out,FMT='(89A1)') ('-',J=1,11)
!         DO II=1,NUN
!          WRITE (UNIT=scr,FMT='(4X,I3,1X,1PE12.5)') II,X(I,II)
!          WRITE (UNIT=out,FMT='(4X,I3,1X,1PE12.5)') II,X(I,II)
!         END DO
!      END DO
!
!----- solution phases
      IF (SEXCL.GT.0) THEN
      DO I=1,NMAX
       IF (NUMMER(I).EQ.0) THEN
        IS=EMCODE(I)
        IF (EXSOL(IS).AND.SUGG(I).EQ.MINISUG(IS)) THEN
          WRITE (UNIT=scr,FMT='('' '')')
          WRITE (UNIT=out,FMT='('' '')')
         F001=0.0D0
         DO II=1,NEND(IS)
          F001=F001+XEM(I,II)*VV(EM(IS,II))*10.0D0
         END DO
         CH001=' '
         WRITE (CH001,162) NUMMER(I),EMCODE(I),SOLNAM(IS),G(I),F001
  162    FORMAT(1X,I3,I3,2X,A16,2x,1PE12.5,2x,0PF10.4)
         DO II=1,NEND(IS)
          WRITE (CH001(61:),FMT='(A16,1X,1PE12.5)') &
                 NAME(EM(IS,II)),XEM(I,II)
          CALL PUST(scr,CH001)
          CALL PUST(out,CH001)
          CH001=' '
         END DO
!-----
         IP=I
         CALL MINIREA(IP)
!-----
        END IF
       END IF
      END DO
      END IF
!----- non-solution phases
      IF (PEXCL.GT.0) THEN
      DO I=1,NMAX
       IF (NUMMER(I).NE.0) THEN
        IF (NAME(NUMMER(I))(1:1).EQ.'$') THEN
         WRITE (UNIT=scr,FMT='('' '')')
         WRITE (UNIT=out,FMT='('' '')')
         WRITE (scr,162) NUMMER(I),EMCODE(I), &
                NAME(NUMMER(I)),G(I),VV(I)*10.0D0
         WRITE (out,162) NUMMER(I),EMCODE(I), &
                NAME(NUMMER(I)),G(I),VV(I)*10.0D0
!-----
         IP=I
         CALL MINIREA(IP)
!-----
        END IF
       END IF
      END DO
      END IF
      END IF
!+++++
      END IF
!=====
!=====
      IF (PRTLOG(9)) THEN
      DO I=1,NMAX
       IF (NUMMER(I).EQ.0) THEN
        IS=EMCODE(I)
        IF (EXSOL(IS).AND.SUGG(I).EQ.MINISUG(IS)) THEN
!      WRITE (6,121) SOLNAM(EMCODE(I))
!      WRITE (out,121) SOLNAM(EMCODE(I))
!  121 FORMAT (/,'GGG',1X,A)
         CH16='G_'//SOLNAM(EMCODE(I))
         X16=G(I)
         CALL SETTBL(CH16,X16)
        END IF
       ELSE
       IF (NAME(NUMMER(I))(1:1).EQ.'$') THEN
!      WRITE (6,121) NAME(NUMMER(I))
!      WRITE (out,121) NAME(NUMMER(I))
         CH16='G_'//NAME(NUMMER(I))(2:)
         X16=G(I)
         CALL SETTBL(CH16,X16)
       END IF
       END IF
      END DO
      END IF
!=====
!=====
      IF (PRTLOG(10)) THEN
      DO I=1,NMAX
       IF (NUMMER(I).EQ.0) THEN
        IS=EMCODE(I)
        IF (EXSOL(IS).AND.SUGG(I).EQ.MINISUG(IS)) THEN
!      WRITE (6,121) SOLNAM(EMCODE(I))
!      WRITE (out,121) SOLNAM(EMCODE(I))
!  121 FORMAT (/,'GGG',1X,A)
         CH16='G_'//SOLNAM(EMCODE(I))
         X16=G(I)
         CALL SETMAP(CH16,X16)
         IF (G(I).LE.0.0D0) THEN
          X16=G(I)
          CH16='Gneg_'//SOLNAM(EMCODE(I))
          CALL SETMAP(CH16,X16)
         END IF
        END IF
        ELSE
       IF (NAME(NUMMER(I))(1:1).EQ.'$') THEN
!      WRITE (6,121) NAME(NUMMER(I))
!      WRITE (out,121) NAME(NUMMER(I))
         CH16='G_'//NAME(NUMMER(I))(2:)
         X16=G(I)
         CALL SETMAP(CH16,X16)
         IF (G(I).LE.0.0D0) THEN
          X16=G(I)
          CH16='Gneg_'//NAME(NUMMER(I))(2:)
          CALL SETMAP(CH16,X16)
         END IF
       END IF
       END IF
      END DO
      END IF
!=====
!=====
!      IF (PRTLOG(6).AND.(VOLSOL.NE.0.0D0.OR.WTSOL.NE.0.0D0)) THEN
      IF (PRTLOG(6)) THEN
!=====
!10-A-
      IF (DRU) THEN
      WRITE (6,120)
      WRITE (out,120)
  120 FORMAT (/ &
      ' ---------------------------------------'/ &
      ' volumes and densities of stable phases:'/ &
      ' ---------------------------------------')
      IF (WHS) THEN
      WRITE (6,121)
      WRITE (out,121)
  121 FORMAT ( &
      /'  solid phases',11X,'N',7X, &
      'volume/mol',2X,'volume[ccm]',4X,'vol%  |',4X,'wt/mol',7X, &
      'wt [g]',6X,'wt %  |',1X,'density [g/ccm]' &
      /'  ------------',11X,' ',7X, &
      '          ',2X,'          ',4X,'       |',4X,'      ',7X, &
      '      ',6X,'      |',1X,'               ' &
      )
      END IF
      END IF
!10-B-
!-----
      F001=0.0D0
      F002=0.0D0
      DO 700,I=1,NUN2
      IF (ISASOLID(I)) THEN
      IF (VOLSOL.EQ.0.0D0) THEN
      VPRO=0.0D0
      ELSE
      VPRO=VOLPH(I)/VOLSOL*100.0D0
      END IF
      F001=F001+VPRO
      IF (WTSOL.EQ.0.0D0) THEN
      WPRO=0.0D0
      ELSE
      WPRO=WTPH(I)/WTSOL*100.0D0
      END IF
      F002=F002+WPRO
      IF (VOLPH(I).EQ.0.0D0) THEN
      DENS=0.0D0
      DENS2=0.0D0
      ELSE
      DENS=WTPH(I)/VOLPH(I)
      DENS2=WTPH(I)/VOLPH2(I)
      END IF
!10-A-
      IF (DRU) THEN
      WRITE (6,122) STPHNAM(I),NN(I),VOLM(I),VOLPH(I),VPRO, &
      WTM(I),WTPH(I),WPRO,DENS
      WRITE (out,122) STPHNAM(I),NN(I),VOLM(I),VOLPH(I),VPRO, &
      WTM(I),WTPH(I),WPRO,DENS
  122 FORMAT (2X,A16,1X,F10.4,2X,F11.4,2X,F11.4,2X,F8.4,' | ', &
      F10.4,2X,F11.4,2X,F8.4,' | ',F12.6)
!---- und jetzt alles mit dG/dP
!      WRITE (6,123) 'volume check',VOLM2(I),VOLPH2(I),DENS2
!  123 FORMAT (2X,A16,11X,2X,F11.4,2X,F11.4,49X,F12.6)
!----
      END IF
!10-B-
!*****
      IF (PRTLOG(9)) THEN
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
      CH16='mvol_'//CHTXT
      X16=VOLM(I)
      CALL SETTBL(CH16,X16)
      CH16='V_'//CHTXT
      X16=VOLPH(I)
      CALL SETTBL(CH16,X16)
      CH16='rho_'//CHTXT
      X16=DENS
      CALL SETTBL(CH16,X16)
      IF (MGFE(I).NE.0.0D0) THEN
      CH16='Mg#_'//CHTXT
      X16=MGFE(I)
      CALL SETTBL(CH16,X16)
      END IF
      IF (SIPFU(I).NE.0.0D0) THEN
      CH16='Si_pfu_'//CHTXT
      X16=SIPFU(I)
      CALL SETTBL(CH16,X16)
      END IF
      IF (ALPFU(I).NE.0.0D0) THEN
      CH16='Al_pfu_'//CHTXT
      X16=ALPFU(I)
      CALL SETTBL(CH16,X16)
      END IF
      END IF
!*****
      IF (PRTLOG(10)) THEN
!---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
!      CH16='mvol_'//CHTXT
!      X16=VOLM(I)
!      CALL SETMAP(CH16,X16)
      CH16='vol_'//CHTXT
      X16=VOLPH(I)
      CALL SETMAP(CH16,X16)
      CH16='rho_'//CHTXT
      X16=DENS
      CALL SETMAP(CH16,X16)
      IF (MGFE(I).NE.0.0D0) THEN
      CH16='Mg#_'//CHTXT
      X16=MGFE(I)
      CALL SETMAP(CH16,X16)
      END IF
      IF (SIPFU(I).NE.0.0D0) THEN
      CH16='Si_pfu_'//CHTXT
      X16=SIPFU(I)
      CALL SETMAP(CH16,X16)
      END IF
      IF (ALPFU(I).NE.0.0D0) THEN
      CH16='Al_pfu_'//CHTXT
      X16=ALPFU(I)
      CALL SETMAP(CH16,X16)
      END IF
      END IF
!*****
      END IF
  700 CONTINUE
      IF (VOLSOL.EQ.0.0D0) THEN
      F003=0.0D0
      ELSE
      F003=WTSOL/VOLSOL
      END IF
!10-A-
      IF (DRU.AND.WHS) THEN
      WRITE (6,124) VOLSOL,F001,WTSOL,F002,F003
      WRITE (out,124) VOLSOL,F001,WTSOL,F002,F003
  124 FORMAT (45X,'----------',2X,'-------- |',14X, &
      '----------',2X,'-------- |',3X,'----------'/ &
      '  total of solids',27X,F11.4,2X,F8.4,' | ',12X,F11.4, &
      2X,F8.4,' | ',F12.6)
      END IF
!10-B-
      END IF
!=====
!dC   IF (PRTLOG(6).AND.VOLSOL.NE.0.0D0) THEN
      IF (PRTLOG(6)) THEN
!=====
!10-A-
      IF (DRU.AND.WHNS) THEN
      IF (WHS) THEN
      WRITE (UNIT=6,FMT='('' '')')
      WRITE (UNIT=out,FMT='('' '')')
      END IF
      WRITE (6,126)
      WRITE (out,126)
  126 FORMAT (/ &
      '  gases and fluids',7X,'N',7X, &
      'volume/mol',2X,'volume[ccm]',15X,'wt/mol',7X, &
      'wt [g]',14X,'density [g/ccm]'/ &
      '  ----------------',7X,' ',7X, &
      '          ',2X,'           ',15X,'      ',7X, &
      '      ',14X,'               ')
      END IF
!10-B-
      DO 710,I=1,NUN2
      IF (.NOT.ISASOLID(I)) THEN
      IF (VOLPH(I).EQ.0.0D0) THEN
      DENS=0.0D0
      DENS2=0.0D0
      ELSE
      DENS=WTPH(I)/VOLPH(I)
      DENS2=WTPH(I)/VOLPH2(I)
      END IF
!10-A-
      IF (DRU) THEN
      WRITE (6,128) STPHNAM(I),NN(I),VOLM(I),VOLPH(I), &
      WTM(I),WTPH(I),DENS
      WRITE (out,128) STPHNAM(I),NN(I),VOLM(I),VOLPH(I), &
      WTM(I),WTPH(I),DENS
  128 FORMAT (2X,A16,1X,F10.4,2X,F11.4,2X,F11.4,10X,'   ', &
      F10.4,2X,F11.4,10X,'   ',F12.6)
!---- und jetzt alles mit dG/dP
!      WRITE (6,129) 'volume check',VOLM2(I),VOLPH2(I),DENS2
!  129 FORMAT (2X,A16,11X,2X,F11.4,2X,F11.4,49X,F12.6)
!----
      END IF
!10-B-
!*****
      IF (PRTLOG(9)) THEN
!C---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
      CH16='mvol_'//CHTXT
      X16=VOLM(I)
      CALL SETTBL(CH16,X16)
      CH16='V_'//CHTXT
      X16=VOLPH(I)
      CALL SETTBL(CH16,X16)
      CH16='rho_'//CHTXT
      X16=DENS
      CALL SETTBL(CH16,X16)
      END IF
!*****
      IF (PRTLOG(10)) THEN
!C---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
!      CH16='mvol_'//CHTXT
!      X16=VOLM(I)
!      CALL SETMAP(CH16,X16)
      CH16='vol_'//CHTXT
      X16=VOLPH(I)
      CALL SETMAP(CH16,X16)
      CH16='rho_'//CHTXT
      X16=DENS
      CALL SETMAP(CH16,X16)
      END IF
!*****
      END IF
  710 CONTINUE
      END IF
!=====
!      IF (PRTLOG(6).AND.H2OSOL.NE.0.0D0.AND.WTSOL.NE.0.0D0) THEN
      IF (PRTLOG(6)) THEN
!=====
!10-A-
      IF (DRU.AND.WHH2O) THEN
      WRITE (6,130)
      WRITE (out,130)
  130 FORMAT (// &
      ' -----------------------------'/ &
      ' H2O content of stable phases:'/ &
      ' -----------------------------')
      IF (WHSH2O) THEN
      WRITE (6,131)
      WRITE (out,131)
  131 FORMAT ( &
      66X,'|   wt% of',5X,'wt% of',5X,'wt% of' &
      /'  solid phases',11X,'N',6X, &
      'H2O[pfu]',4X,'H2O[mol]',5X,'H2O [g]  |',3X,'phase',6X, &
      'solids',5X,'H2O.solid' &
      /'  ------------',11X,' ',7X, &
      '          ',2X,'          ',4X,'       |' &
      )
      END IF
      END IF
!10-B-
!-----
      DO 750,I=1,NUN2
      IF (ISASOLID(I).AND.(H2OM(I).GT.0.0D0)) THEN
      IF (WTPH(I).EQ.0.0D0) THEN
      F001=0.0D0
      ELSE
      F001=WTH2O(I)/WTPH(I)*100.0D0
      END IF
      F002=WTH2O(I)/WTSOL*100.0D0
      F003=WTH2O(I)/WH2OSOL*100.0D0
!10-A-
      IF (DRU) THEN
      WRITE (6,132) STPHNAM(I),NN(I),H2OM(I),H2OPH(I),WTH2O(I), &
      F001,F002,F003
      WRITE (out,132) STPHNAM(I),NN(I),H2OM(I),H2OPH(I),WTH2O(I), &
      F001,F002,F003
  132 FORMAT (2X,A16,1X,F10.4,2X,F8.3,2X,F11.4,2X,F11.4,' | ', &
      F9.5,2X,F9.5,2X,F9.4)
      END IF
!10-B-
!*****
      IF (PRTLOG(9)) THEN
!C---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
      CH16='n_H2O_'//CHTXT
      X16=H2OPH(I)
      CALL SETTBL(CH16,X16)
      CH16='wt_H2O_'//CHTXT
      X16=WTH2O(I)
      CALL SETTBL(CH16,X16)
      END IF
!*****
      IF (PRTLOG(10)) THEN
!C---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
      CH16='n_H2O_'//CHTXT
      X16=H2OPH(I)
      CALL SETMAP(CH16,X16)
      CH16='wt_H2O_'//CHTXT
      X16=WTH2O(I)
      CALL SETMAP(CH16,X16)
      END IF
!*****
      END IF
  750 CONTINUE
      F004=WH2OSOL/WTSOL*100.0D0
!10-A-
      IF (DRU.AND.WHSH2O) THEN
      WRITE (6,134) H2OSOL,WH2OSOL,F004
      WRITE (out,134) H2OSOL,WH2OSOL,F004
  134 FORMAT (44X,'--------',3X,'---------- |', &
      12X,' --------'/ &
      '  total H2O in solids',20X,F11.4,2X,F11.4,' |', &
      11X,F10.5)
      END IF
!10-B-
      END IF
!=====
!dC   IF (PRTLOG(6).AND.H2OSOL.NE.0.0D0) THEN
      IF (PRTLOG(6)) THEN
!=====
!10-A-
      IF (DRU.AND.WHNSH2O) THEN
      IF (WHSH2O) THEN
      WRITE (UNIT=6,FMT='('' '')')
      WRITE (UNIT=out,FMT='('' '')')
      END IF
      WRITE (6,136)
      WRITE (out,136)
  136 FORMAT ( &
      66X,'|   wt% of' &
      /'  gases and fluids',7X,'N',6X, &
      'H2O[pfu]',4X,'H2O[mol]',5X,'H2O [g]  |',3X,'phase' &
      /'  ----------------',7X,' ',7X, &
      '          ',2X,'          ',4X,'       |' &
      )
      END IF
!10-B-
!-----
      DO 752,I=1,NUN2
      IF (.NOT.ISASOLID(I).AND.(H2OM(I).GT.0.0D0)) THEN
      IF (WTPH(I).EQ.0.0D0) THEN
      F001=0.0D0
      ELSE
      F001=WTH2O(I)/WTPH(I)*100.0D0
      END IF
!10-A-
      IF (DRU) THEN
      WRITE (6,138) STPHNAM(I),NN(I),H2OM(I),H2OPH(I),WTH2O(I), &
      F001
      WRITE (out,138) STPHNAM(I),NN(I),H2OM(I),H2OPH(I),WTH2O(I), &
      F001
  138 FORMAT (2X,A16,1X,F10.4,2X,F8.3,2X,F11.4,2X,F11.4,' | ', &
      F9.5)
      END IF
!10-B-
!*****
      IF (PRTLOG(9)) THEN
!C---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
      CH16='n_H2O_'//CHTXT
      X16=H2OPH(I)
      CALL SETTBL(CH16,X16)
      CH16='wt_H2O_'//CHTXT
      X16=WTH2O(I)
      CALL SETTBL(CH16,X16)
      END IF
!*****
      IF (PRTLOG(10)) THEN
!---- next line added 040606
!      CHTXT=TEXT(I)
!      IF (NUMMER(I).NE.0) THEN
!      IF (EMSOL(NUMMER(I)).NE.0) THEN
!      CHTXT=SOLNAM(EMSOL(NUMMER(I)))
!      ELSE
!      CHTXT=TEXT(I)
!      END IF
!      END IF
!wien09      CHTXT=STPHNAM(I)
      CHTXT=SHORTNAM(I)
      CH16='n_H2O_'//CHTXT
      X16=H2OPH(I)
      CALL SETMAP(CH16,X16)
      CH16='wt_H2O_'//CHTXT
      X16=WTH2O(I)
      CALL SETMAP(CH16,X16)
      END IF
!*****
      END IF
  752 CONTINUE
!-----
      END IF
!=====
      IF (PRTLOG(7)) THEN
!=====
      WRITE (UNIT=scr,FMT=140)
      WRITE (UNIT=out,FMT=140)
  140 FORMAT (// &
      ' ---------------------------------------'/ &
      ' compositions of stable phases [ mol% ]:'/ &
      ' ---------------------------------------')
      WRITE (UNIT=scr,FMT='('' '')')
      WRITE (UNIT=out,FMT='('' '')')
      CH001=' '
      DO 512,I001=1,NUN,10
      DO 511,I=I001,MIN0(I001+9,NUN)
      I002=23+MOD(I-1,10)*11
      WRITE (UNIT=CH001(I002:),FMT='(A5)') CHNAME(I)
  511 CONTINUE
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
  512 CH001=' '
      DO 513,I001=1,COMAX
  513 SUMM(I001)=0.0D0
      DO 520,I=1,NUN2
      WRITE (UNIT=CH001,FMT='(1X,A16)') STPHNAM(I)
      SUMME=0.0D0
      DO 514,II=1,NUN
      SUMME=SUMME+DABS(X(I,II))
  514 SUMM(II)=SUMM(II)+X(I,II)*NN(I)
      DO 516,I001=1,NUN,10
      DO 515,II=I001,MIN0(I001+9,NUN)
      I002=19+MOD(II-1,10)*11
      F001=X(I,II)/SUMME*100.0D0
      WRITE (UNIT=CH001(I002:),FMT='(F11.6)') F001
  515 CONTINUE
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
  516 CH001=' '
  520 CONTINUE
      WRITE (UNIT=CH001,FMT='('' TOTAL:'')')
      SUMME=0.0D0
      DO 521,I=1,NUN
  521 SUMME=SUMME+DABS(SUMM(I))
      DO 523,I001=1,NUN,10
      DO 522,I=I001,MIN0(I001+9,NUN)
      I002=19+MOD(I-1,10)*11
      F001=SUMM(I)/SUMME*100.0D0
      WRITE (UNIT=CH001(I002:),FMT='(F11.6)') F001
  522 CONTINUE
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
  523 CH001=' '
!=====
      WRITE (UNIT=scr,FMT=141)
      WRITE (UNIT=out,FMT=141)
  141 FORMAT (// &
      ' --------------------------'/ &
      ' elements in stable phases:'/ &
      ' --------------------------')
!      WRITE (UNIT=scr,FMT='('' '')')
!      WRITE (UNIT=out,FMT='('' '')')
      DO I=1,NUN
      SUMM(I)=0.0D0
      END DO
      WRITE (UNIT=scr,FMT='(10(:/16X,10(6X,A5)))') &
      (CHNAME(II),II=1,NUN)
      WRITE (UNIT=out,FMT='(10(:/16X,10(6X,A5)))') &
      (CHNAME(II),II=1,NUN)
      DO I=1,NUN2
      WRITE (UNIT=scr,FMT= &
      '(1X,A16,1X,10(F11.6),:10(/18X,10(F11.6)))') &
      STPHNAM(I),(X(I,II)*NN(I),II=1,NUN)
      WRITE (UNIT=out,FMT= &
      '(1X,A16,1X,10(F11.6),:10(/18X,10(F11.6)))') &
      STPHNAM(I),(X(I,II)*NN(I),II=1,NUN)
      DO II=1,NUN
      SUMM(II)=SUMM(II)+X(I,II)*NN(I)
      END DO
      END DO
      WRITE (UNIT=scr,FMT= &
      '(1X,''total: '',10X,10(F11.6),:10(/18X,10(F11.6)))') &
      (SUMM(II),II=1,NUN)
      WRITE (UNIT=out,FMT= &
      '(1X,''total: '',10X,10(F11.6),:10(/18X,10(F11.6)))') &
      (SUMM(II),II=1,NUN)
!
      END IF
!=====
      IF (PRTLOG(8)) THEN
!=====
      WRITE (UNIT=scr,FMT=142)
      WRITE (UNIT=out,FMT=142)
  142 FORMAT (// &
      ' -------------------------'/ &
      ' activities of all phases:'/ &
      ' -------------------------'/ &
      /9X,'phase',19X,'N',13X,'G',9X,'activity'/)
!CCCC      CALL PRTSTR(1,NMAX)
      CALL FINCLEAN
      END IF
!=====
  999 RETURN
      END
!-----
!******************************
      SUBROUTINE FINCLEAN
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----END OF COMMON VARIABLES
      INTEGER*4 K,II,IS,I,I1,I2,N
      REAL*8 FF
      CHARACTER*15 OSTR(PHMAX)
!-----
      K=NUN
    1 K=K+1
      IF (K.GT.NMAX) GOTO 88
      IF (NUMMER(K).EQ.0) THEN
      IS=EMCODE(K)
      IF (SUGG(K).NE.MINISUG(IS)) THEN
      I1=K
      I2=NMAX
      CALL COLCHG(I1,I2)
      NMAX=NMAX-1
      K=K-1
      END IF
      END IF
      GOTO 1
   88 CONTINUE
!+++++
      N=0
      DO 500,K=NUN+1,NMAX
      N=N+1
      WRITE (UNIT=OSTR(N),FMT='(3I5)') EMCODE(K),NUMMER(K),K
  500 CONTINUE
      CALL SORTIER(OSTR,N)
!-----
      I2=NUN
      CALL PRTSTR(1,I2)
      WRITE (UNIT=scr,FMT='(68A1)') ('-',I=1,68)
      WRITE (UNIT=out,FMT='(68A1)') ('-',I=1,68)
      N=0
      DO 510,K=NUN+1,NMAX
      N=N+1
      READ (UNIT=OSTR(N),FMT='(10X,I5)') II
      I2=II
      CALL PRTSTR(II,I2)
  510 CONTINUE
!+++++
      RETURN
      END
!-----
!******************************
      SUBROUTINE MULCHK
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!
!-----END OF COMMON VARIABLES
      INTEGER*4 I,II,III,K,I001,I002,IS
      REAL*8 SUMME,X001(EMAX),G001
!-----
      NUN2=NUN
      NUN3=NUN
      I=1
   10 IF (I.GT.NUN2) GO TO 11
      IF (DABS(NN(I)/BLKSUM).LT.1D-10) THEN
      DO 501,K=I,(NUN2-1)
      I001=K+1
  501 CALL COLCHG(K,I001)
      NUN2=NUN2-1
      I=I-1
      GO TO 999
      END IF
!====
      IF (EMCODE(I).GT.0) THEN
      DO 510,II=(I+1),NUN2
!--1
      IF (EMCODE(II).EQ.EMCODE(I)) THEN
      SUMME=0.0D0
      DO 502,III=1,NEND(EMCODE(I))
  502 SUMME=SUMME+DABS(XEM(I,III)-XEM(II,III))
!--2
      IF (SUMME.LT.EQUALX) THEN
      DO 503,III=1,NEND(EMCODE(I))
  503 XEM(I,III)=(NN(I)*XEM(I,III)+NN(II)*XEM(II,III))/(NN(I)+NN(II))
      NN(I)=NN(I)+NN(II)
      NN(II)=0.0D0
      I001=I
      CALL XSOL(I001)
      DO 504,K=II,(NUN2-1)
      I001=K
      I002=K+1
  504 CALL COLCHG(I001,I002)
      NUN2=NUN2-1
      NUN3=NUN3-1
      I=I-1
      GO TO 999
!--2else
!----- does not work in some complex solutions
!C      ELSE
!C      IS=EMCODE(I)
!C      DO 520,III=1,IS
!C  520 X001(III)=(XEM(I,III)+XEM(II,III))/2.0D0
!C      CALL GNONID(IS,X001,G001)
!CC--3
!C      IF (G001.LE.0.0D0) THEN
!C      DO 523,III=1,NEND(EMCODE(I))
!C  523 XEM(I,III)=(NN(I)*XEM(I,III)+NN(II)*XEM(II,III))/(NN(I)+NN(II))
!C      NN(I)=NN(I)+NN(II)
!C      NN(II)=0.0D0
!C      I001=I
!C      CALL XSOL(I001)
!C      DO 524,K=II,(NUN2-1)
!C      I001=K
!C      I002=K+1
!C  524 CALL COLCHG(I001,I002)
!C      NUN2=NUN2-1
!C      I=I-1
!C      GO TO 999
!C      END IF
!CC--3
      END IF
!--2
      END IF
!--1
  510 CONTINUE
      END IF
!=====
  999 I=I+1
      GO TO 10
   11 RETURN
      END
!-----
!******************************
!      SUBROUTINE PRPRPR(NROW,NCOL,RNR,CNR,ARR)
!!----- only used to test NAMESTPH
!      IMPLICIT NONE
!      INCLUDE 'theriak.cmn'
!      include 'files.cmn'
!      INTEGER*4 I,J,I1,I2,NROW,NCOL,RNR(0:COMAX),CNR(0:COMAX), &
!      IR,IC,IPIV,IRM,ICM,I001,IS,II
!      REAL*8 ARR(0:COMAX,0:EMAX),VALMAX
!      WRITE (6,1000) (CNR(IC),IC=1,NCOL)
! 1000 FORMAT (12X,100I12)
!      DO 500,IR=1,NROW
!      WRITE (6,1010) RNR(IR),(ARR(IR,IC),IC=1,NCOL)
! 1010 FORMAT (I12,100F12.5)
!  500 CONTINUE
!      RETURN
!      END
!-----
!******************************
      SUBROUTINE NAMESTPH
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!
!-----END OF COMMON VARIABLES
      INTEGER*4 I,J,I1,NROW,NCOL,RNR(0:COMAX),CNR(0:COMAX), &
      IR,IC,IPIV,IRM,ICM,I001,I002,IS,II
      REAL*8 ARR(0:COMAX,0:EMAX),VALMAX
!-----
!      STPHNAM: extended name of stable phase
!      SHORTNAM: short name of stable phase (=ABK if non-solution phase)
!                (= [ABK] (dominamt endmember) if solution phase)
!      STSOLCOD: number of dominant endmember in solution
!----- make STPHCOD:
!      0: non-solution phase,
!      1: single solution phase
!      n: exsolution to n coexisting phases
      DO 500,I=1,NUN2
      IF (NUMMER(I).GT.0) THEN
      STPHCOD(I)=0
      STSOLCOD(I)=0
      ELSE
      STPHCOD(I)=1
      IF (I.GT.1) THEN
      IF (EMCODE(I).EQ.EMCODE(I-1)) THEN
      I1=STPHCOD(I-1)
      STPHCOD(I)=I1
      DO 505,J=I-I1,I
  505 STPHCOD(J)=STPHCOD(J)+1
      END IF
      END IF
      END IF
  500 CONTINUE
!=====
      I1=1
    1 IF (I1.GT.NUN2) GOTO 11
!**
      IF (STPHCOD(I1).EQ.0) THEN
      STPHNAM(I1)=NAME(NUMMER(I1))
      SHORTNAM(I1)=ABK(NUMMER(I1))
!**
      ELSE
      NROW=STPHCOD(I1)
      NCOL=NEND(EMCODE(I1))
!----- make matrix
      DO 601,IC=1,NCOL
  601 CNR(IC)=IC
      DO 600,IR=1,NROW
      RNR(IR)=I1+IR-1
      DO 605,IC=1,NCOL
      ARR(IR,IC)=XEM(RNR(IR),IC)
  605 CONTINUE
  600 CONTINUE
!      WRITE (6,2000) SOLNAM(EMCODE(I1))
! 2000 FORMAT (/'start solution: ',A16)
!      CALL PRPRPR(NROW,NCOL,RNR,CNR,ARR)
!----- find maximum value
      IPIV=1
    2 IF (IPIV.GT.NROW) GOTO 22
      VALMAX=ARR(IPIV,IPIV)
      IRM=IPIV
      ICM=IPIV
      DO 610,IR=IPIV,NROW
      DO 610,IC=IPIV,NCOL
!cdcmar08 1d-6 added to avoid problems with equal compositions
      IF (ARR(IR,IC).GT.VALMAX+1D-6) THEN
      VALMAX=ARR(IR,IC)
      IRM=IR
      ICM=IC
      END IF
  610 CONTINUE
!----- switch maximum to ipiv,ipiv
      IF (IRM.NE.IPIV) THEN
      I001=RNR(IPIV)
      RNR(IPIV)=RNR(IRM)
      RNR(IRM)=I001
      DO 620,IC=1,NCOL
  620 ARR(0,IC)=ARR(IPIV,IC)
      DO 621,IC=1,NCOL
  621 ARR(IPIV,IC)=ARR(IRM,IC)
      DO 622,IC=1,NCOL
  622 ARR(IRM,IC)=ARR(0,IC)
      END IF
      IF (ICM.NE.IPIV) THEN
      I001=CNR(IPIV)
      CNR(IPIV)=CNR(ICM)
      CNR(ICM)=I001
      DO 630,IR=1,NROW
  630 ARR(IR,0)=ARR(IR,IPIV)
      DO 631,IR=1,NROW
  631 ARR(IR,IPIV)=ARR(IR,ICM)
      DO 632,IR=1,NROW
  632 ARR(IR,ICM)=ARR(IR,0)
      END IF
!--
      IPIV=IPIV+1
      GOTO 2
   22 CONTINUE
!=====
!      WRITE (6,2002) SOLNAM(EMCODE(I1))
! 2002 FORMAT (/'end solution  : ',A16)
!      CALL PRPRPR(NROW,NCOL,RNR,CNR,ARR)
!=====
      IS=EMCODE(I1)
      DO 640,J=1,NROW
      IR=RNR(J)
      II=CNR(J)
      CALL LABLA(SOLNAM(IS),I001)
      CALL LABLA(ABK(EM(IS,II)),I002)
      STPHNAM(IR)=SOLNAM(IS)(1:I001)//'_'//ABK(EM(IS,II))
      SHORTNAM(IR)='['//ABK(EM(IS,II))(1:I002)//']'
      STSOLCOD(IR)=II
  640 CONTINUE
!**
      END IF
      I1=I1+MAX(1,STPHCOD(I1))
      GOTO 1
   11 CONTINUE
      DO 650,I=1,NUN2
      CALL LABLA(STPHNAM(I),I1)
      DO 648,J=1,I1
      IF (STPHNAM(I)(J:J).EQ.' ') STPHNAM(I)(J:J)='_'
  648 CONTINUE
      CALL LABLA(SHORTNAM(I),I1)
      DO 649,J=1,I1
      IF (SHORTNAM(I)(J:J).EQ.' ') SHORTNAM(I)(J:J)='_'
  649 CONTINUE
  650 CONTINUE
!=====
!-----
      RETURN
      END
!-----
!******************************
      SUBROUTINE PRTSTR(N1,N2)
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----END OF COMMON VARIABLES
      INTEGER*4 I,II,N1,N2,I001,I002
      REAL*8 EXPO,ACT
      CHARACTER*16 TEXT
      CHARACTER*133 CH001
!-----
      DO 510,I=N1,N2
      IF (SUGG(I).LE.NPHA) THEN
      CH001=' P'
      ELSE
      CH001=' S'
      END IF
      WRITE (UNIT=CH001(3:),FMT='(I6)') SUGG(I)
      IF (NUMMER(I).LE.0) THEN
      TEXT=SOLNAM(EMCODE(I))
      ELSE
      TEXT=NAME(NUMMER(I))
      END IF
      EXPO=-G(I)/RT
      IF (EXPO.LT.-150.0D0) THEN
      ACT=0.0D0
      ELSE
      ACT=DEXP(DMIN1(150.0D0,EXPO))
      END IF
      WRITE (UNIT=CH001(9:),FMT=100) TEXT,NN(I),G(I),ACT
! 100 FORMAT (2X,A16,2X,1PE12.5,2X,0P,F12.2,2X,1PE12.5)
  100 FORMAT (2X,A16,2X,1PE12.5,2X,1PE12.5,2X,1PE12.5)
      IF (EMCODE(I).GT.0) THEN
      DO 502,I001=1,NEND(EMCODE(I)),5
      DO 501,II=I001,MIN0(I001+4,NEND(EMCODE(I)))
      I002=71+MOD(II-1,5)*12
  501 WRITE (UNIT=CH001(I002:),FMT='(1PE11.4)') XEM(I,II)
      IF (II.LT.NEND(EMCODE(I)).OR.TEST.GT.0.0D0) THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      ELSE
      WRITE (UNIT=scr,FMT='(A133,5X,A16)') CH001,SUGCOD(I)
      WRITE (UNIT=out,FMT='(A133,5X,A16)') CH001,SUGCOD(I)
      END IF
  502 CH001=' '
      ELSE
      IF (TEST.GT.0.0D0) THEN
      WRITE (UNIT=scr,FMT='(A133)') CH001
      WRITE (UNIT=out,FMT='(A133)') CH001
      ELSE
      WRITE (UNIT=scr,FMT='(A133,5X,A16)') CH001,SUGCOD(I)
      WRITE (UNIT=out,FMT='(A133,5X,A16)') CH001,SUGCOD(I)
      END IF
      END IF
  510 CONTINUE
      RETURN
      END
!-----
!******************************
      SUBROUTINE VOLCALC
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
      LOGICAL*4 ISASOLID(COMAX)
      COMMON /LOSOLID/ ISASOLID
!-----END OF COMMON VARIABLES
      INTEGER*4 I,II,IS,N,IELO,IELH,IELFE,IELMG,IELSI,IELAL,I2,IPH
      REAL*8 XM,SJ,X16,FFE,FMG,FF,DG1,DG2,PVOR,DXP
      CHARACTER*16 TEXT(COMAX)
      CHARACTER*32 CH16
!-----
      DXP=P/1D5
      IELO=0
      IELH=0
      IELFE=0
      IELMG=0
      IELSI=0
      IELAL=0
      DO 400,I=1,NUN
      IF (CHNAME(I).EQ.'O') IELO=I
      IF (CHNAME(I).EQ.'H') IELH=I
      IF (CHNAME(I).EQ.'FE'.OR.CHNAME(I).EQ.'Fe') IELFE=I
      IF (CHNAME(I).EQ.'MG'.OR.CHNAME(I).EQ.'Mg') IELMG=I
      IF (VERGL(CHNAME(I),'SI')) IELSI=I
      IF (VERGL(CHNAME(I),'AL')) IELAL=I
  400 CONTINUE
!-----
      DO 500,I=1,NUN2
        ISASOLID(I)=.TRUE.
        IF (NUMMER(I).LE.0) THEN
          TEXT(I)=SOLNAM(EMCODE(I))
          IS=EMCODE(I)
          DO 510,II=1,NEND(IS)
            IF (PHASID(EM(IS,II)).NE.'MIN') ISASOLID(I)=.FALSE.
  510     CONTINUE
        ELSE
          TEXT(I)=NAME(NUMMER(I))
            IF (PHASID(NUMMER(I)).NE.'MIN') ISASOLID(I)=.FALSE.
        END IF
  500 CONTINUE
      VOLSOL=0.0D0
      WTSOL=0.0D0
      H2OSOL=0.0D0
      WH2OSOL=0.0D0
      FFE=0.0D0
      FMG=0.0D0
!*****
      DO 600,I=1,NUN2
!-----
!===== volumes for non-solution phases
      IF (NUMMER(I).NE.0) THEN
        VOLM(I)=VV(NUMMER(I))*10.0D0
        VOLPH(I)=VOLM(I)*NN(I)
      END IF
!-----
!===== volumes for solution phases 1. linear
      IF (EMCODE(I).GT.0) THEN
        IS=EMCODE(I)
        VOLM(I)=0.0D0
        DO 610,II=1,NEND(IS)
  610   VOLM(I)=VOLM(I)+XEM(I,II)*VV(EM(IS,II))*10.0D0
        VOLPH(I)=VOLM(I)*NN(I)
!-----
!===== volumes for solution phases 2. Margules excess volume
        DO 504,N=1,NMARG(IS)
          XM=1.0D0
          DO 503,II=1,POLY(IS,N)
  503     XM=XM*XEM(I,INDX(IS,N,II))
          SJ=0.0D0
          DO 505,II=1,RANGE(IS,N)
  505     SJ=SJ+XEM(I,SJIND(IS,N,II))
          IF (SJ.LE.0.0D0.OR.WK(IS,N).LE.0.0D0) THEN
            VOLM(I)=VOLM(I)+WV(IS,N)*XM*10.0D0
          ELSE
            VOLM(I)=VOLM(I)+WV(IS,N)*XM*10.0D0/(SJ**WK(IS,N))
          END IF
  504   CONTINUE
        VOLPH(I)=VOLM(I)*NN(I)
!-----
!===== volumes for solution phases 3. dG/dP fuer komische Phasen
!===== note: Endglieder in GCALC
        IF (LAAR(IS).OR.MODELL(IS).EQ.'F') THEN
          IPH=I
          CALL SORTOFNURVONPT
          CALL RECHG2(IPH,DG1)
          PVOR=P
          P=P+DXP
          CALL SORTOFNURVONPT
          CALL RECHG2(IPH,DG2)
          VOLPH(I)=(DG2-DG1)/DXP*10.0D0
          VOLM(I)=VOLPH(I)/NN(I)
          P=PVOR
          CALL SORTOFNURVONPT
        END IF
!-----
      END IF
!-----
      WTM(I)=0.0D0
      DO 620,II=1,NUN
        WTM(I)=WTM(I)+X(I,II)*MOLWT(II)
  620 CONTINUE
      WTPH(I)=WTM(I)*NN(I)
!-----
      IF (IELO.NE.0.AND.IELH.NE.0) THEN
        H2OM(I)=X(I,IELH)/2.0D0
        H2OPH(I)=H2OM(I)*NN(I)
        WTH2O(I)=H2OPH(I)*(MOLWT(IELH)*2.0D0+MOLWT(IELO))
      END IF
!-----
      IF (IELFE.NE.0) FFE=X(I,IELFE)
      IF (IELMG.NE.0) FMG=X(I,IELMG)
      IF ((FFE+FMG).NE.0.0D0) THEN
        MGFE(I)=FMG/(FFE+FMG)
      ELSE
        MGFE(I)=0.0D0
      END IF
!+++++
      SIPFU(I)=0.0D0
      IF (EMCODE(I).GT.0.AND.IELSI.NE.0) THEN
       SIPFU(I)=X(I,IELSI)
       I2=0
       IS=EMCODE(I)
       DO II=1,NEND(IS)
         FF=XX(EM(IS,II),IELSI)
!!!!         WRITE (scr,fmt='(''sipfu '',i3,f10.4)') ii,ff
         IF (DABS(FF-SIPFU(I)).GT.1D-10) I2=1
       END DO
       IF (I2.EQ.0) SIPFU(I)=0.0D0
      END IF
!+++++
      ALPFU(I)=0.0D0
      IF (EMCODE(I).GT.0.AND.IELAL.NE.0) THEN
       ALPFU(I)=X(I,IELAL)
       I2=0
       IS=EMCODE(I)
       DO II=1,NEND(IS)
         FF=XX(EM(IS,II),IELAL)
         IF (DABS(FF-ALPFU(I)).GT.1D-10) I2=1
       END DO
       IF (I2.EQ.0) ALPFU(I)=0.0D0
      END IF
!+++++
!-----
      IF (ISASOLID(I)) THEN
        VOLSOL=VOLSOL+VOLPH(I)
        WTSOL=WTSOL+WTPH(I)
        H2OSOL=H2OSOL+H2OPH(I)
        WH2OSOL=WH2OSOL+WTH2O(I)
      END IF
  600 CONTINUE
!*****
!---- next line added 040606
      IF (VOLSOL.NE.0.0D0) THEN
      IF (PRTLOG(9)) THEN
      CH16='V_solids'
      X16=VOLSOL
      CALL SETTBL(CH16,X16)
      CH16='rho_solids'
      X16=WTSOL/VOLSOL
      CALL SETTBL(CH16,X16)
      CH16='n_H2O_solids'
      X16=H2OSOL
      CALL SETTBL(CH16,X16)
      CH16='wt_H2O_solids'
      X16=WH2OSOL
      CALL SETTBL(CH16,X16)
      CH16='pcH2O_solids'
      X16=WH2OSOL/WTSOL*100.0D0
      CALL SETTBL(CH16,X16)
      END IF
!*****
      IF (PRTLOG(10)) THEN
      CH16='V_solids'
      X16=VOLSOL
      CALL SETMAP(CH16,X16)
      CH16='rho_solids'
      X16=WTSOL/VOLSOL
      CALL SETMAP(CH16,X16)
      CH16='n_H2O_solids'
      X16=H2OSOL
      CALL SETMAP(CH16,X16)
      CH16='wt_H2O_solids'
      X16=WH2OSOL
      CALL SETMAP(CH16,X16)
      CH16='pcH2O_solids'
      X16=WH2OSOL/WTSOL*100.0D0
      CALL SETMAP(CH16,X16)
      END IF
!---- next line added 040606
      END IF
!*****
      RETURN
      END
!-----
!******************************
      SUBROUTINE RECHG2(I,DGX)
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
!
!      LOGICAL*4 ISASOLID(COMAX)
!      COMMON /LOSOLID/ ISASOLID
!-----
      REAL*8 DGX,XXX(EMAX),GGG
      INTEGER*4 I,II,IS
!-----
      DGX=0.0D0
!++++
!      IF (ISASOLID(I)) THEN
!++++
       IF (NUMMER(I).GT.0) THEN
        DGX=DGX+NN(I)*GGK(NUMMER(I))
       ELSE
        IS=EMCODE(I)
        DO II=1,NEND(IS)
         XXX(II)=XEM(I,II)
        END DO
        CALL GNONID(IS,XXX,GGG)
        DO II=1,NEND(IS)
         GGG=GGG-XXX(II)*GG(EM(IS,II))+XXX(II)*GGK(EM(IS,II))
        END DO
        DGX=DGX+NN(I)*GGG
!++++
!       END IF
!++++
       END IF
!*****
      RETURN
      END
!-----
!******************************
      SUBROUTINE RECHG(DGX)
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
!
      LOGICAL*4 ISASOLID(COMAX)
      COMMON /LOSOLID/ ISASOLID
!-----
      REAL*8 DGX,XXX(EMAX),GGG
      INTEGER*4 I,II,IS
!-----
      DGX=0.0D0
      DO I=1,NUN2
!++++
!      IF (ISASOLID(I)) THEN
!++++
       IF (NUMMER(I).GT.0) THEN
        DGX=DGX+NN(I)*GGK(NUMMER(I))
       ELSE
        IS=EMCODE(I)
        DO II=1,NEND(IS)
         XXX(II)=XEM(I,II)
        END DO
        CALL GNONID(IS,XXX,GGG)
        DO II=1,NEND(IS)
        GGG=GGG-XXX(II)*GG(EM(IS,II))+XXX(II)*GGK(EM(IS,II))
        END DO
        DGX=DGX+NN(I)*GGG
!++++
!       END IF
!++++
       END IF
      END DO
!*****
      RETURN
      END
!-----
!******************************
      SUBROUTINE DSDV
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----
      CHARACTER*32 CH16
      REAL*8 X16,DG1,DG2,TVOR,PVOR,DXT,DXP,HHH,KUH,PW,OU
!-----
      DXT=1D-5
      DXP=1D-4
      DXP=P/1D5
      DXT=TC/1D5
!-----
      CALL RECHG(DG1)
      CH16='G_tot'
      X16=DG1
      CALL SETTBL(CH16,X16)
      HHH=DG1
      OU=DG1
!=====
      TVOR=TC
      TC=TC+DXT
      CALL SORTOFNURVONPT
!=====
      CALL RECHG(DG2)
      CH16='S_tot'
      X16=-(DG2-DG1)/DXT
      CALL SETTBL(CH16,X16)
      HHH=HHH+X16*T
      KUH=X16*T
      OU=OU+X16*T
!=====
      TC=TVOR
      PVOR=P
      P=P+DXP
      CALL SORTOFNURVONPT
!=====
      CALL RECHG(DG2)
      CH16='V_tot'
      X16=(DG2-DG1)/DXP*10.0D0
      CALL SETTBL(CH16,X16)
      PW=-X16/10.0D0*P
      OU=OU-X16/10.0D0*P
!=====
      TC=TVOR
      P=PVOR
      CALL SORTOFNURVONPT
!=====
      CH16='H_tot'
      X16=HHH
      CALL SETTBL(CH16,X16)
!=====
      CH16='TS_tot'
      X16=KUH
      CALL SETTBL(CH16,X16)
!=====
      CH16='PV-_tot'
      X16=PW
      CALL SETTBL(CH16,X16)
!=====
      CH16='U_tot'
      X16=OU
      CALL SETTBL(CH16,X16)
!*****
      RETURN
      END
!-----
!******************************
      SUBROUTINE DSDV10
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----
      CHARACTER*32 CH16
      REAL*8 X16,DG1,DG2,TVOR,PVOR,DXT,DXP,HHH,KUH,PW,OU
!-----
      DXT=1D-5
      DXP=1D-4
!-----
      CALL RECHG(DG1)
      CH16='G_tot'
      X16=DG1
      CALL SETMAP(CH16,X16)
      HHH=DG1
      OU=DG1
!=====
      TVOR=TC
      TC=TC+DXT
      CALL SORTOFNURVONPT
!=====
      CALL RECHG(DG2)
      CH16='S_tot'
      X16=-(DG2-DG1)/DXT
      CALL SETMAP(CH16,X16)
      HHH=HHH+X16*T
      KUH=X16*T
      OU=OU+X16*T
!=====
      TC=TVOR
      PVOR=P
      P=P+DXP
      CALL SORTOFNURVONPT
!=====
      CALL RECHG(DG2)
      CH16='V_tot'
      X16=(DG2-DG1)/DXP*10.0D0
      CALL SETMAP(CH16,X16)
      PW=-X16/10.0D0*P
      OU=OU-X16/10.0D0*P
!=====
      TC=TVOR
      P=PVOR
      CALL SORTOFNURVONPT
!=====
      CH16='H_tot'
      X16=HHH
      CALL SETMAP(CH16,X16)
!=====
      CH16='TS_tot'
      X16=KUH
      CALL SETMAP(CH16,X16)
!=====
      CH16='PV-_tot'
      X16=PW
      CALL SETMAP(CH16,X16)
!=====
      CH16='U_tot'
      X16=OU
      CALL SETMAP(CH16,X16)
!*****
      RETURN
      END
!-----
!******************************
      SUBROUTINE SORTOFNURVONPT
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
!-----END OF COMMON VARIABLES
      INTEGER*4 I001,I,II,IS
!-----
      T=TC+273.15D0
!-----
      PGAS=P*PRAT
      RT=R*T
      TT=T*T
      SQT=DSQRT(T)
      GR=0.0D0
      VOLUM=0.0D0
      DO 601,II=1,NUN
!      GG(II)=0.0D0
  601 GGK(II)=0.0D0
!+++++
      DO 610,IS=1,NSOL
!+++++
      IF (LAAR(IS)) THEN
      DO 604,II=1,NEND(IS)
  604 VLAA(IS,II)=VLAA0(IS,II)+VLAAT(IS,II)*T+VLAAP(IS,II)*P
      END IF
!+++++
      DO 610,I=1,NMARG(IS)
      WG(IS,I)=WH(IS,I)+WCP(IS,I)*(T-T0) &
      -(WS(IS,I)+DLOG(T/T0)*WCP(IS,I))*T+WV(IS,I)*P
!
      DO II=1,NSMARG(IS)
      SWG(IS,II)=SWH(IS,II)-SWS(IS,II)*T+SWV(IS,II)*P
      END DO
!
  610 CONTINUE
!+++++
      DO 600,II=(NUN+1),NPHA
      I001=II
      CALL DAREST(I001)
      NAM=NAME(II)
      IF (SPC) THEN
      CALL GSPEC(NAM,P,PGAS,T,FALL,GR,VOLUM)
      ELSE
      LIQ=.FALSE.
      CALL GCALC(I001)
      END IF
      IF (COM) THEN
      DO 650,I=1,NCOM
      GR=GR+FFCOM(I)*GGK(ICOM(I))
  650 VOLUM=VOLUM+FFCOM(I)*VV(ICOM(I))
      END IF
      GGK(II)=GR
!      GG(II)=GR
      VV(I001)=VOLUM
  600 CONTINUE
      RETURN
      END
!-----
!********************************
      SUBROUTINE SETTBL(CH16,X16)
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----
      CHARACTER*32 CH16
      REAL*8 X16
!-----END OF VARIABLES FOR MEGAMAT
      INTEGER*4 I
      LOGICAL*4 NEW
!-----
      NEW=.TRUE.
      DO 500,I=1,NVARTBL
      IF (CH16.EQ.VARTBL(I)) THEN
!DC      OUTTBL(NROWTBL,I)=OUTTBL(NROWTBL,I)+X16
      OUTTBL(NROWTBL,I)=X16
!
      NEW=.FALSE.
      GOTO 501
      END IF
  500 CONTINUE
  501 CONTINUE
      IF (NEW) THEN
      NVARTBL=NVARTBL+1
      IF (NVARTBL.GT.MAXVARTBL) THEN
      CALL SHOUTD
      WRITE (6,1000) NVARTBL
      WRITE (out,1000) NVARTBL
 1000 FORMAT (// &
      ' The number of variables reached: ',I5/ &
      ' possible action:'/ &
      '   a) Increase the maximum value'/ &
      '   b) dont store all variables')
      PRTLOG(9)=.FALSE.
      PRTLOG(11)=.FALSE.
      NVARTBL=NVARTBL-1
      RETURN
!C      STOP
      END IF
!
      VARTBL(NVARTBL)=CH16
      OUTTBL(NROWTBL,NVARTBL)=X16
!
      DO 510,I=1,NROWTBL-1
  510 OUTTBL(I,NVARTBL)=0.0D0
      END IF
      RETURN
      END
!-----
!********************************
      SUBROUTINE SETMAP(CH16,X16)
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----
      CHARACTER*32 CH16
      REAL*8 X16
      INTEGER*4 I,j,ierr
      LOGICAL*4 NEW
!-----
      NEW=.TRUE.
      DO 500,I=1,NVARTBL
      IF (CH16.EQ.VARTBL(I)) THEN
      NEW=.FALSE.
      GOTO 501
      END IF
  500 CONTINUE
  501 CONTINUE
!---
      CALL LABLA(CH16,I)
      IF (NEW) THEN
      NVARTBL=NVARTBL+1
      IF (NVARTBL.GT.MAXVARTBL) THEN
      CALL SHOUTD
      WRITE (6,1000) NVARTBL
      WRITE (out,1000) NVARTBL
 1000 FORMAT (// &
      ' The number of variables reached: ',I5/ &
      ' possible action:'/ &
      '   a) Increase the maximum value'/ &
      '   b) dont store all variables')
      PRTLOG(10)=.FALSE.
!C      STOP
      END IF
      VARTBL(NVARTBL)=CH16
!------------------
!     Open UNIT=fig
!------------------
      j=fig
      line=filename(fig)(1:fnl(fig))//CH16
!      line='pixelmaps/'//CH16
      path=wpath
      akzess=' '
      state=' '
      ierr=0
      call openfile(j,ierr)
      if(ierr.ne.0) STOP
!
      WRITE (UNIT=fig,FMT='(I6,2X,1PE20.12)') NROWTBL,X16
      CLOSE (UNIT=fig)
      ELSE
!------------------
!     Open UNIT=fig
!------------------
      j=fig
      line=filename(fig)(1:fnl(fig))//CH16
!      line='pixelmaps/'//CH16
      path=wpath
      akzess='append'
      state='old'
      ierr=0
      call openfile(j,ierr)
      if(ierr.ne.0) STOP
!
      WRITE (UNIT=fig,FMT='(I6,2X,1PE20.12)') NROWTBL,X16
      CLOSE (UNIT=fig)
      END IF
      RETURN
      END
!********************************
      SUBROUTINE PRTTBL
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!
!-----
      INTEGER*4 II,IB,I0,I1,I2,ierr,j
      CHARACTER*500 CH500
!     CHARACTER*1 TCH
!-----TCH is the tab character
!     CH=CHAR(9)
!------------------
!     Open UNIT=tab
!------------------
      j=tab
      line=filename(j)(1:fnl(j))//ext(j)
      path=wpath
      akzess=' '
      state=' '
      ierr=0
      call openfile(j,ierr)
      if(ierr.ne.0) STOP
!-----
      WRITE (tab,1000) (VARTBL(II),II=1,NVARTBL)
 1000 FORMAT (500(A32,:,','))
!-
      WRITE (6,1002) NVARTBL,NROWTBL
      WRITE (out,1002) NVARTBL,NROWTBL
 1002 FORMAT (' columns =',I5,2X,'rows =',I5)
!-
      DO 500,IB=1,NROWTBL
      WRITE (tab,1010) (OUTTBL(IB,II),II=1,NVARTBL)
 1010 FORMAT (500(1PE14.7,:,','))
  500 CONTINUE
      CLOSE (UNIT=tab)
!------------------
!     Open UNIT=tcp
!------------------
      j=tcp
      line=filename(j)(1:fnl(j))//ext(j)
      path=wpath
      akzess=' '
      state=' '
      ierr=0
      call openfile(j,ierr)
      if(ierr.ne.0) STOP
!-----
      WRITE (tcp, '(a)') 'TITLE = "PT LOOP"'
      CH500='VARIABLES = '
      I0=13
      DO 502 I1=1,NVARTBL
      CALL LABLA(VARTBL(I1),I2)
      CH500(I0:)='"'//VARTBL(I1)(1:I2)//'",'
      I0=I0+I2+3
      IF (I0.GT.200) THEN
      CALL PUST(tcp,CH500)
      CH500=' '
      I0=1
      END IF
  502 CONTINUE
      IF (I0.GT.1) CH500(I0-1:)=' '
      CALL PUST(tcp,CH500)
      WRITE (tcp,*) 'ZONE I=',NROWTBL,', F=POINT'
      DO 501,IB=1,NROWTBL
      WRITE (tcp,1011) (OUTTBL(IB,II),II=1,NVARTBL)
 1011 FORMAT (501(1PE16.8))
  501 CONTINUE
      CLOSE (UNIT=tcp)
!-----
      RETURN
      END
!-----
!******************************
      SUBROUTINE MINIREA(NP)
      IMPLICIT NONE
      INCLUDE 'theriak.cmn'
      include 'files.cmn'
!-----END OF COMMON VARIABLES
      INTEGER*4 K,I,II,NP,NCOL,NROW,IC,IR,RANG,I1,IP,IE,IS,SCHON
      REAL*8 F,AR(COMAX),COEF(COMAX),HUCH
      INTEGER*4 IIX,PIV,COLNR(COMAX),CONR(50)
      REAL*8 COLSUM(COMAX),FX,FF,AA(50,40)
      CHARACTER*16 TEXT,HEAD(50)
!-----
      NCOL=0
      NROW=NUN
      DO IP=1,NUN2
        IF (NUMMER(IP).GT.0) THEN
          SCHON=0
          TEXT=NAME(NUMMER(IP))
          DO I1=1,NCOL
            IF (TEXT.EQ.HEAD(I1)) SCHON=1
          END DO
          IF (SCHON.EQ.0) THEN
            NCOL=NCOL+1
            HEAD(NCOL)=NAME(NUMMER(IP))
            COLNR(NCOL)=NCOL
            CONR(NCOL)=NCOL
            DO IR=1,NROW
              AA(IR,NCOL)=XX(NUMMER(IP),IR)
            END DO
          END IF
        ELSE
          IS=EMCODE(IP)
          DO IE=1,NEND(IS)
            SCHON=0
            TEXT=NAME(EM(IS,IE))
            DO I1=1,NCOL
              IF (TEXT.EQ.HEAD(I1)) SCHON=1
            END DO
            IF (SCHON.EQ.0) THEN
              NCOL=NCOL+1
              HEAD(NCOL)=NAME(EM(IS,IE))
              COLNR(NCOL)=NCOL
              CONR(NCOL)=NCOL
              DO IR=1,NUN
                AA(IR,NCOL)=XX(EM(IS,IE),IR)
              END DO
            END IF
          END DO
        END IF
      END DO
!-----
      NCOL=NCOL+1
      HEAD(NCOL)='PHASE_X'
      COLNR(NCOL)=NCOL
      DO IR=1,NROW
       AA(IR,NCOL)=X(NP,IR)
      END DO
!-----
      CALL MINIMAT2(AA,NCOL,NROW,CONR,RANG,HEAD)
!.....
!..... cdc test
!      WRITE (scr,2012) (HEAD(IC),IC=1,NCOL)
!      WRITE (out,2012) (HEAD(IC),IC=1,NCOL)
! 2012 FORMAT (25A14)
!      DO IR=1,NROW
!        WRITE (scr,2010) (AA(IR,IC),IC=1,NCOL)
!        WRITE (out,2010) (AA(IR,IC),IC=1,NCOL)
! 2010 FORMAT(25F14.4)
!      END DO
!.....
!.....
      I1=0
      DO IR=RANG+1,NROW
       IF (DABS(AA(IR,NCOL)).GT.1D-10) I1=1
      END DO
!.....
!..... cdc test
!      WRITE (UNIT=scr,FMT='(90X,''rank: '',I4)') RANG
!      WRITE (UNIT=out,FMT='(90X,''rank: '',I4)') RANG
!.....
!.....
      IF (I1.EQ.0) THEN
      WRITE (scr,1000) 
      WRITE (out,1000) 
 1000 FORMAT (90X,'check: OK')
      ELSE
      WRITE (scr,2000)
      WRITE (out,2000)
 2000 FORMAT (90X,'check: may not be buffered')
      END IF
!.....
!..... cdc test (eigentlich IP=1,RANG, die letzten sollten=0 sein)
!      DO IP=1,NROW
!      WRITE (UNIT=scr,FMT='(90X,A16,2X,1PE14.7)') HEAD(IP),AA(IP,NCOL)
!      WRITE (UNIT=out,FMT='(90X,A16,2X,1PE14.7)') HEAD(IP),AA(IP,NCOL)
!      END DO
!.....
!.....
!*****
      RETURN
      END
!-----
!******************************
      SUBROUTINE MINIMAT2(AA,NCOL,NROW,CONR,RANG,HEAD)
      IMPLICIT NONE
      include 'files.cmn'
!-----minimat variables 
      REAL*8 AA(50,40)
      INTEGER*4 NCOL,NROW,RANG,CONR(50)
      CHARACTER*16 TEXT,HEAD(50)
!----
      INTEGER*4 PIV
      REAL*8 COLSUM(40),WERT,DET
!----
      INTEGER*4 IR,IC,IX,IY,I,II,I1,I2,IJ
      REAL*8 FF,F1,FFF(50)
      RANG=0
!.....
!      WRITE (scr,1012) (HEAD(IC),IC=1,NCOL)
!      WRITE (out,1012) (HEAD(IC),IC=1,NCOL)
! 1012 FORMAT (25A14)
!      DO IR=1,NROW
!        WRITE (scr,1010) (AA(IR,IC),IC=1,NCOL)
!        WRITE (out,1010) (AA(IR,IC),IC=1,NCOL)
! 1010 FORMAT(25F14.4)
!      END DO
!.....
      DO 600,PIV=1,MIN(NROW,NCOL-1)
      DO 400,IC=PIV,NCOL-1
      COLSUM(IC)=0.0D0
      DO 400,IR=1,NROW
  400 COLSUM(IC)=COLSUM(IC)+DABS(AA(IR,IC))
      IY=0
      IX=0
      WERT=0.0D0
      DO 610,IR=PIV,NROW
      DO 620,IC=PIV,NCOL-1
      IF (COLSUM(IC).LE.0.0D0) GOTO 609
      FF=DABS(AA(IR,IC)/COLSUM(IC))
      IF (FF.GT.WERT) THEN
      WERT=FF
      IX=IC
      IY=IR
      END IF
  609 CONTINUE
  620 CONTINUE
      IF (WERT.NE.0.0D0) GOTO 611
  610 CONTINUE
  611 CONTINUE
      IF (IX.EQ.0.OR.IY.EQ.0) RETURN
      IF (IX.NE.PIV) THEN
!----colchg
!     CALL COLCHG(IX,PIV)
      IJ=CONR(IX)
      TEXT=HEAD(IX)
      HEAD(IX)=HEAD(PIV)
      HEAD(PIV)=TEXT
      DO 750,I=1,NROW
  750 FFF(I)=AA(I,IX)
      CONR(IX)=CONR(PIV)
      DO 760,I=1,NROW
  760 AA(I,IX)=AA(I,PIV)
      CONR(PIV)=IJ
      DO 770,I=1,NROW
  770 AA(I,PIV)=FFF(I)
!----
      END IF
      IF (IY.NE.PIV) THEN
!----rowchg
!     CALL ROWCHG(IY,PIV)
      DO 800,I=1,NCOL
  800 FFF(I)=AA(IY,I)
      DO 810,I=1,NCOL
  810 AA(IY,I)=AA(PIV,I)
      DO 820,I=1,NCOL
  820 AA(PIV,I)=FFF(I)
!----
      END IF
!----
      FF=AA(PIV,PIV)
!     WRITE (UNIT=6,FMT='(''FF= '',F10.4)') FF
      RANG=PIV
      IF (PIV.EQ.1) THEN 
      DET=FF
      ELSE
      DET=DET*FF
      END IF
!----divrow
!     CALL DIVROW(PIV,FF)
      DO 700,I=1,NCOL
  700 AA(PIV,I)=AA(PIV,I)/FF
!----
      DO 500,II=1,NROW
      IF (II.NE.PIV) THEN
      F1=AA(II,PIV)
      I2=II
!----substr
!     CALL SUBSTR(PIV,F1,I2)
      DO 710,I=1,NCOL
      AA(I2,I)=AA(I2,I)-AA(PIV,I)*F1
      IF (DABS(AA(I2,I)).LE.1.0D-10) AA(I2,I)=0.0D0
  710 CONTINUE
!----
      END IF
  500 CONTINUE
  600 CONTINUE
!-----
      RETURN
      END
