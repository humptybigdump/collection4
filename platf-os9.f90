!-----Version: 03.01.2012  Mac OS9
! This file contains a collection of subroutines that depend on the operating
! system and the compiler used.
!
!***************************************************************************
!
      SUBROUTINE definitions(os,dir,batext)
      CHARACTER*(*) os,dir,batext
      os='MacOs9, F77'
      dir=':'
      batext=' '
      RETURN
      END
!
!***************************************************************************
!
        SUBROUTINE clearscreen
!---- operating system call to clear the screen.
!       call system ('clear')
        return
        end
!
!****************************************************************
!
      SUBROUTINE getdate (sdate)
!---- gets the current date and time and writes both
!---- into the character string "sdate".
      IMPLICIT NONE
      CHARACTER *(*) sdate
      INTEGER*4 LARRAY(9),NOW,TIME
      NOW=TIME()
      CALL LTIME(NOW,LARRAY)
      WRITE (UNIT=sdate,FMT=200) LARRAY(4),LARRAY(5),LARRAY(6), &
      LARRAY(3),LARRAY(2),LARRAY(1)
  200 FORMAT (I2.2,'.',I2.2,'.',I4.4,' - ',I2.2,':',I2.2,':',I2.2)
!-----
      RETURN
      END
!
!****************************************************************
!
      SUBROUTINE CPUTIME(CH)
!---- gets the used CPU-time and writes it into the character string "sdate".
      IMPLICIT NONE
      CHARACTER*(*) CH
      CH=' '
!      INTEGER*4 EHRS,EMIN,ESEC
!      REAL*4 ETOTAL,EVALUE,ETIME
!      REAL*4 EARRAY(2)
!C-----
!      EVALUE=ETIME(EARRAY)
!      ETOTAL=EARRAY(2)
!      EHRS=DINT(ETOTAL/3600.0D0)
!      ETOTAL=ETOTAL-3600.0D0*EHRS
!      EMIN=INT(ETOTAL/60.0D0)
!      ETOTAL=ETOTAL-60.0D0*EMIN
!      ESEC=INT(ETOTAL)
!C-----
!      IF (ETOTAL.GT.10.0) THEN
!      WRITE(UNIT=CH,FMT=1010) EHRS,EMIN,ETOTAL
! 1010 FORMAT ('CPU time: ',I4,'h ',I2.2,'m ',F5.2,'s')
!      ELSE
!      WRITE(UNIT=CH,FMT=1012) EHRS,EMIN,ETOTAL
! 1012 FORMAT ('CPU time: ',I4, 'h ',I2.2,'m 0',F4.2,'s')
!      END IF
!-----
      RETURN
      END
!
!***********************************************************
!
      SUBROUTINE GetEnvVar(mpath,impath,ierr, dir, ext, os)
!---- This soubroutine determines the program's directory.
!---- In the case of doubble clicking the icon, the 0th argument of
!---- GETARG is: path+programname. From this the path is extracted.
!---- If the program is run from a shell, there is no path attached to
!---- programname, and the environment variable THERDOM is used as path.
!---- dir: (CHARACTER*1) directory delimiter character (UNIX: '/')
!---- ext: (CHARACTER*10) extension of domjob-file
!---- os: (CHARACTER*20) Text that identifies the operating system
!
      CHARACTER *(*) mpath, dir, ext, os
      INTEGER impath, ierr
!
      dir=':'
      ext=' '
      os='MacOs9, F77'
      mpath=' '
      impath=0
      ierr=0
      RETURN
      END
!
!*********************************************************************
!
      SUBROUTINE getwork (wdir,iwdir, ierr, dir)
!---- finds the path of the working directory.
!---- dir: (CHARACTER*1) directory delimiter character (UNIX: '/')
      IMPLICIT NONE
      CHARACTER*(*) wdir, dir
      INTEGER ierr, iwdir
      wdir=' '
      iwdir=0
      ierr=0
      RETURN
      END
!
!*********************************************************************
!
      SUBROUTINE GetLineArgs (i,largum,ierr)
!---- gets the ith argument from the command line
!---- (arg 0 = program name (includes path if program invoked by double clicking))
      IMPLICIT NONE
      INTEGER i, ierr
      CHARACTER*(*) largum
      largum=' '
      ierr=0
      RETURN
      END
!
!*********************************************************************
!
      SUBROUTINE MAKEFOLDER(A001)
!      CHARACTER*(*) A001
!      CHARACTER*(132) A002
!      INTEGER*4 I
!      CALL LABLA(A001,I)
!      IF (I.EQ.0) RETURN
!      A002='mkdir '//A001
!      CALL LABLA(A002,I)
!      CALL SYSTEM (A002(1:I))
!-----
      RETURN
      END
!
!*********************************************************************
!
      SUBROUTINE REMOFOLDER(A001)
!      CHARACTER*(*) A001
!      CHARACTER*(132) A002
!      INTEGER*4 I
!      CALL LABLA(A001,I)
!      IF (I.EQ.0) RETURN
!      A002='rm -r '//A001
!      CALL LABLA(A002,I)
!      CALL SYSTEM (A002(1:I))
!-----
      RETURN
      END
!
!*********************************************************************
!
      SUBROUTINE DIRLIST
!      CALL SYSTEM ('ls -F > dirlist')
      OPEN(UNIT=99, FILE='dirlist')
      WRITE (99,1000)
 1000 FORMAT ('_pixelmaps')
      CLOSE (UNIT=99)
      OPEN (UNIT=99,FILE='dirlist')
!-----
      RETURN
      END
!
!*********************************************************************
!
      SUBROUTINE FILEDELETE
      CLOSE (UNIT=99)
!      CALL SYSTEM ('rm -r dirlist')
!-----
      RETURN
      END
