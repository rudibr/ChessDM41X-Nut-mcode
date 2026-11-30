; =====================================================================
; CHE  -  HP-41 Nut M-code chess engine.  See engine notes in mcbuild.py
; =====================================================================
CHE:
 SET HEX
 SEL P
 CLR ST
 C=0 W
 DADD=C
 C=REG 13
 RCR 3
 A=0 W
 A=C X
 C=0 W
 LDI 145
 C=A+C X
 PT=0
 C=0 P
 M=C
 C=0 W
 LDI 10
 C=A+C X
 RCR 11
 A=C W
 C=M
 C=C|A
 M=C
 A=0 W
 A=C X
 C=0 W
 LDI 16
 C=A+C X
 RCR 4
 A=C W
 C=M
 C=C|A
 M=C
 PGOSUB GETRA
RAAFTER:
 RCR 3
 A=0 W
 PT=3
 A=C WPT
 C=0 W
 LDI (RAAFTER-CHE+TBLD)//2
 A=A-C WPT
 C=0 W
 LDI (RAAFTER-CHE+TBLD)-(RAAFTER-CHE+TBLD)//2
 A=A-C WPT
 AC EX W
 RCR 8
 A=C W
 C=M
 C=C|A
 N=C
; ---- direction table pointers -> block2 REG10..13 ([6:3] ROM address)
 @DIRPTR KNOFS 10
 @DIRPTR ORTHOFS 11
 @DIRPTR DIAGOFS 12
 @DIRPTR ALLOFS 13
; ---- load persistent state
 @SELR 0
 C=DATA
 M=C
 @SEL1
 C=M
 A=0 W
 A=C S
 C=0 W
 C=A+C S
 REG=C 0
 @SELR 2
 C=DATA
 M=C
 @SEL1
 C=M
 A=0 W
 PT=3
 A=C WPT
 C=0 W
 C=A+C WPT
 REG=C 4
 @SELR 1
 C=DATA
 A=0 W
 A=C X
 @SEL1
 C=0 W
 ?A#0 X
 ?NC GOTO EPZ
 C=N
 RCR 3
 C=A+C X
 A=C X
 C=0 W
 C=A+C X
EPZ:
 REG=C 1
; ---- find kings
 C=N
 RCR 3
 A=0 W
 A=C X
 C=0 W
 LDI 21
 C=A+C X
 B=0 W
 BC EX X
 A=0 W
 C=0 W
 PT=12
 LC 6
 PT=12
 A=C P
KSCAN:
 C=B X
 DADD=C
 C=DATA
 ?A#C P
 ?C GOTO KSNK
 ?C#0 S
 ?C GOTO KSB
 @SEL1
 C=0 W
 C=B X
 REG=C 2
 GOTO KSNX
KSB:
 @SEL1
 C=0 W
 C=B X
 REG=C 3
 GOTO KSNX
KSNK:
 C=C-1 P
 C=C-1 P
 ?A#C P
 ?NC GOTO KSEND
KSNX:
 BC EX X
 C=C+1 X
 BC EX X
 GOTO KSCAN
KSEND:
; ---- mode
 @SELR 5
 C=DATA
 B=C W
 PGOSUB F2I
 B=A W
 ?A#0 X
 ?NC PGOTO MVALID
 C=0 W
 LDI 10
 ?A#C X
 ?NC PGOTO MMAKE
 LDI 11
 ?A#C X
 ?NC PGOTO MINIT
 LDI 12
 ?A#C X
 ?NC PGOTO MNEW
 @SEL1
 C=0 W
 BC EX X
 REG=C 6
 C=0 W
 REG=C 8
 PGOTO SEARCH
GETRA:
 C=STK
 STK=C
 RTN
; ===================================================================== EXIT
EXIT:
 @SEL1
 C=REG 0
 M=C
 @SELR 0
 C=M
 DATA=C
 @SEL1
 C=REG 4
 M=C
 @SELR 2
 C=M
 DATA=C
 @SEL1
 C=REG 1
 A=0 W
 A=C X
 ?A#0 X
 ?NC GOTO EXZ
 C=N
 RCR 3
 A=A-C X
EXZ:
 C=0 W
 AC EX X
 M=C
 @SELR 1
 C=M
 DATA=C
 C=0 W
 DADD=C
 SET DEC
 RTN
; ===================================================================== F2I  B=float -> A[2:0]
F2I:
 A=0 W
 C=B W
 ?C#0 W
 ?NC RTN
 RCR 12
 PT=0
 A=C P
 C=B W
 PT=0
 ?C#0 P
 ?NC RTN
 C=0 W
 C=A+C X
 C=C+C X
 C=C+C X
 C=A+C X
 C=C+C X
 AC EX X
 C=B W
 RCR 11
 PT=1
 C=0 P
 PT=2
 C=0 P
 A=A+C X
 C=B W
 PT=0
 C=C-1 P
 ?C#0 P
 ?NC RTN
 C=0 W
 C=A+C X
 C=C+C X
 C=C+C X
 C=A+C X
 C=C+C X
 AC EX X
 C=B W
 RCR 10
 PT=1
 C=0 P
 PT=2
 C=0 P
 A=A+C X
 RTN
; ===================================================================== I2F  A[2:0] -> C float
I2F:
 C=0 W
 ?A#0 X
 ?NC RTN
I2FL:
 A=A-1 X
 SET DEC
 C=C+1 X
 SET HEX
 ?A#0 X
 ?C GOTO I2FL
 PT=2
 ?C#0 P
 ?C GOTO I2F2
 PT=1
 ?C#0 P
 ?C GOTO I2F1
 RCR 2
 RTN
I2F1:
 RCR 3
 PT=0
 LC 1
 RTN
I2F2:
 RCR 4
 PT=0
 LC 2
 RTN
; ===================================================================== Q2ABS A=q -> A=abs
Q2ABS:
 C=N
 RCR 3
 A=A+C X
 C=0 W
 LDI 10
 A=A-C X
 RTN
; ===================================================================== modes
MVALID:
 @SELR 6
 C=DATA
 B=C W
 PGOSUB F2I
 PGOSUB Q2ABS
 C=0 W
 C=A+C X
 RCR 11
 M=C
 @SELR 7
 C=DATA
 B=C W
 PGOSUB F2I
 PGOSUB Q2ABS
 C=M
 C=A+C X
 PT=13
 LC 1
 M=C
 @SEL1
 C=M
 REG=C 8
 C=0 W
 LDI 1
 REG=C 6
 PGOTO SEARCH
MMAKE:
 @SELR 6
 C=DATA
 B=C W
 PGOSUB F2I
 PGOSUB Q2ABS
 C=0 W
 C=A+C X
 RCR 11
 M=C
 @SELR 7
 C=DATA
 B=C W
 PGOSUB F2I
 PGOSUB Q2ABS
 C=M
 C=A+C X
 M=C
 @SEL1
 C=M
 REG=C 12
 PGOSUB MAKE
 PGOTO EXIT
MNEW:
 C=N
 RCR 3
 B=0 W
 BC EX X
 C=0 W
 LDI 120
 A=0 W
 A=C X
 C=0 W
 PT=12
 LC 7
 M=C
MNF:
 C=B X
 DADD=C
 C=M
 DATA=C
 BC EX X
 C=C+1 X
 BC EX X
 A=A-1 X
 ?A#0 X
 ?C GOTO MNF
 C=N
 RCR 3
 B=0 W
 BC EX X
 C=0 W
 LDI 21
 A=0 W
 A=C X
 A=A+B X
 B=0 W
 AB EX X
 C=0 W
 LDI 78
 A=0 W
 A=C X
MNZ:
 C=B X
 DADD=C
 C=0 W
 DATA=C
 BC EX X
 C=C+1 X
 BC EX X
 A=A-1 X
 ?A#0 X
 ?C GOTO MNZ
 C=N
 RCR 3
 B=0 W
 BC EX X
 C=0 W
 LDI 29
 A=0 W
 A=C X
 A=A+B X
 B=0 W
 AB EX X
 C=0 W
 LDI 7
 A=0 W
 A=C X
MNS:
 C=B X
 DADD=C
 C=M
 DATA=C
 BC EX X
 C=C+1 X
 BC EX X
 C=B X
 DADD=C
 C=M
 DATA=C
 BC EX X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 C=C+1 X
 BC EX X
 A=A-1 X
 ?A#0 X
 ?C GOTO MNS
 C=B X
 DADD=C
 C=0 W
 PT=12
 LC 8
 DATA=C
 @DIRPTR BACKOFS 15
 C=N
 RCR 3
 B=0 W
 BC EX X
 C=0 W
 LDI 21
 A=0 W
 A=C X
 A=A+B X
 B=0 W
 AB EX X
MNP:
 @SEL2
 C=REG 15
 CXISA
 C=0 M
 C=0 S
 RCR 3
 M=C
 C=REG 15
 C=C+1 M
 REG=C 15
 A=0 W
 A=A+B X
 C=M
 @WRA
 C=0 W
 LDI 10
 A=A+C X
 C=0 W
 PT=12
 LC 1
 @WRA
 C=0 W
 LDI 50
 A=A+C X
 C=0 W
 PT=13
 LC 9
 LC 1
 @WRA
 C=0 W
 LDI 10
 A=A+C X
 C=M
 PT=13
 LC 9
 @WRA
 BC EX X
 C=C+1 X
 BC EX X
 C=N
 RCR 3
 A=0 W
 A=C X
 C=0 W
 LDI 29
 A=A+C X
 C=B X
 ?A#C X
 ?C PGOTO MNP
MINIT:
 @SEL1
 C=0 W
 REG=C 0
 REG=C 1
 PT=3
 LC 8
 REG=C 4
 C=N
 RCR 3
 A=0 W
 A=C X
 C=0 W
 LDI 21
 C=A+C X
 B=0 W
 BC EX X
MISC:
 C=B X
 DADD=C
 C=DATA
 ?C#0 W
 ?NC GOTO MINX
 M=C
 A=0 W
 C=0 W
 PT=12
 LC 6
 PT=12
 A=C P
 C=M
 ?A<C P
 ?C GOTO MIOFF
 @SEL2
 C=B W
 REG=C 9
 A=0 W
 A=A+B X
 C=M
 B=C W
 S6=1
 PGOSUB SCADJ
 @SEL2
 C=REG 9
 B=C W
MINX:
 BC EX X
 C=C+1 X
 BC EX X
 GOTO MISC
MIOFF:
 C=M
 PT=12
 C=C-1 P
 C=C-1 P
 ?A#C P
 ?C GOTO MINX
 PGOTO EXIT
; ===================================================================== SCADJ
; in: B = piece, A[2:0] = abs square, S6 = 1 add / 0 remove.  destroys A,B?,C
SCADJ:
 C=N
 RCR 3
 A=A-C X
 C=0 W
 LDI 20
 A=A-C X
 C=B W
 RCR 12
 C=0 S
 PT=1
 C=0 P
 C=C-1 X
 ?C#0 X
 ?C GOTO SCNP
 C=B W
 ?C#0 S
 ?C GOTO SCPB
 C=0 W
 GOTO SCIX
SCPB:
 C=0 W
 C=C+1 X
 GOTO SCIX
SCNP:
 C=C+1 X
SCIX:
 M=C
SCL:
 C=M
 ?C#0 X
 ?NC GOTO SCX
 C=C-1 X
 M=C
 C=0 W
 LDI 80
 A=A+C X
 GOTO SCL
SCX:
 C=0 W
 C=A+C X
 RCR 11
 A=C W
 C=N
 RCR 3
 C=A+C M
 CXISA
 A=0 W
 A=C X
 C=B W
 ?C#0 S
 ?C GOTO SCBLK
 ?S6=1
 ?C GOTO SCPLUS
 GOTO SCMIN
SCBLK:
 ?S6=1
 ?C GOTO SCMIN
SCPLUS:
 @SEL1
 C=REG 4
 PT=3
 C=A+C WPT
 REG=C 4
 RTN
SCMIN:
 @SEL1
 C=REG 4
 PT=3
 AC EX WPT
 A=A-C WPT
 AC EX WPT
 REG=C 4
 RTN
; ===================================================================== ATT
; in: B[2:0] = square, B[13] = attacker colour. out: S7. destroys A,C,M,S2,S3
ATT:
 S7=0
 A=0 W
 C=B W
 A=C S
 C=0 W
 PT=12
 LC 1
 PT=12
 A=C P
 C=0 W
 LDI 9
 ?A#0 S
 ?C GOTO ATP1
 C=-C X
ATP1:
 A=0 X
 A=A+C X
 A=A+B X
 @READA
 ?A#C S
 ?C GOTO ATP2
 PT=12
 ?A#C P
 ?NC GOTO ATYP
ATP2:
 C=0 W
 LDI 11
 ?A#0 S
 ?C GOTO ATP3
 C=-C X
ATP3:
 A=0 X
 A=A+C X
 A=A+B X
 @READA
 ?A#C S
 ?C GOTO ATKN
 PT=12
 ?A#C P
 ?NC GOTO ATYP
 GOTO ATKN
ATYP:
 S7=1
 RTN
ATKN:
 C=0 W
 PT=12
 LC 2
 PT=12
 A=C P
 @SEL2
 C=REG 10
 M=C
ATKL:
 C=M
 CXISA
 ?C#0 X
 ?NC GOTO ATRAY
 @SIGNEXT
 M=C
 A=0 X
 A=A+C X
 A=A+B X
 @READA
 ?A#C S
 ?C GOTO ATKNX
 PT=12
 ?A#C P
 ?NC GOTO ATYK
ATKNX:
 C=M
 C=C+1 M
 M=C
 GOTO ATKL
ATYK:
 S7=1
 RTN
ATRAY:
 S2=0
 @SEL2
 C=REG 11
 M=C
ATRL:
 C=M
 CXISA
 ?C#0 X
 ?NC GOTO ATRE
 @SIGNEXT
 M=C
 A=0 X
 A=A+B X
 S3=1
ATRS:
 C=M
 A=A+C X
 @READA
 ?C#0 W
 ?C GOTO ATRH
 S3=0
 GOTO ATRS
ATRH:
 ?A#C S
 ?C GOTO ATRN
 PT=12
 C=C-1 P
 C=C-1 P
 C=C-1 P
 ?C#0 P
 ?NC GOTO ATRB
 C=C-1 P
 ?C#0 P
 ?NC GOTO ATRR
 C=C-1 P
 ?C#0 P
 ?NC GOTO ATYES
 C=C-1 P
 ?C#0 P
 ?C GOTO ATRN
 ?S3=1
 ?C GOTO ATYES
 GOTO ATRN
ATRB:
 ?S2=1
 ?C GOTO ATYES
 GOTO ATRN
ATRR:
 ?S2=1
 ?NC GOTO ATYES
ATRN:
 C=M
 C=C+1 M
 M=C
 GOTO ATRL
ATRE:
 ?S2=1
 ?C RTN
 S2=1
 @SEL2
 C=REG 12
 M=C
 GOTO ATRL
ATYES:
 S7=1
 RTN
; ===================================================================== SETA (GEN constants)
SETA:
 @SEL1
 C=REG 0
 A=0 W
 A=C S
 C=0 W
 PT=12
 LC 6
 PT=12
 A=C P
 RTN
; ===================================================================== ADDMV
; in: A[2:0] = to, B[2:0] = from. preserves A,B,M ; leaves PT=12
ADDMV:
 @SEL2
 AC EX W
 REG=C 7
 AC EX W
 C=0 W
 C=B X
 RCR 12
 PT=4
 C=0 P
 PT=1
 C=A+C WPT
 A=C W
 C=REG 3
 PT=0
 ?C#0 P
 ?NC GOTO AM0
 C=C-1 P
 ?C#0 P
 ?NC GOTO AM1
 A SL W
 A SL W
 A SL W
 A SL W
 A SL W
 A SL W
 A SL W
 A SL W
 C=REG 4
 C=C|A
 REG=C 4
 C=REG 5
 A=0 W
 A=C X
 LDI 0x1FE
 ?A<C X
 ?NC GOTO AMOVF
 C=REG 4
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 @SEL2
 A=A+1 X
 C=0 W
 AC EX X
 REG=C 5
AMOVF:
 C=0 W
 REG=C 4
 REG=C 3
 GOTO AMEND
AM0:
 AC EX W
 REG=C 4
 C=0 W
 C=C+1 X
 REG=C 3
 GOTO AMEND
AM1:
 A SL W
 A SL W
 A SL W
 A SL W
 C=REG 4
 C=C|A
 REG=C 4
 C=REG 3
 C=C+1 X
 REG=C 3
AMEND:
 C=REG 7
 A=C W
 PT=12
 RTN
; ===================================================================== MAKE
MAKE:
 @SEL1
 C=REG 12
 RCR 3
 DADD=C
 C=DATA
 M=C
 @SEL1
 C=M
 REG=C 14
 C=REG 12
 DADD=C
 C=DATA
 M=C
 @SEL1
 C=M
 REG=C 13
 C=REG 3
 RCR 4
 A=C W
 C=REG 2
 RCR 7
 C=C|A
 A=C W
 C=REG 4
 RCR 11
 C=C|A
 A=C W
 C=REG 1
 C=C|A
 REG=C 15
 C=REG 14
 B=C W
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 S6=0
 PGOSUB SCADJ
 @SEL1
 C=REG 13
 ?C#0 W
 ?NC GOTO MKNC
 B=C W
 C=REG 12
 A=0 W
 A=C X
 S6=0
 PGOSUB SCADJ
MKNC:
 @SEL1
 C=REG 14
 PT=11
 C=0 P
 M=C
 @SEL2
 C=M
 REG=C 0
 C=0 W
 REG=C 1
 C=M
 PT=12
 C=C-1 P
 ?C#0 P
 ?NC GOTO MKPAWN
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 ?C#0 P
 ?NC PGOTO MKKING
 PGOTO MKPUT
MKPAWN:
 C=M
 ?C#0 S
 ?C GOTO MKPB
 C=0 W
 LDI 10
 GOTO MKPF
MKPB:
 C=0 W
 LDI 10
 C=-C X
MKPF:
 B=0 W
 BC EX X
 @SEL1
 C=REG 1
 A=0 W
 A=C X
 ?A#0 X
 ?NC GOTO MKNEP
 C=REG 12
 ?A#C X
 ?C GOTO MKNEP
 A=A-B X
 @SEL2
 C=B W
 REG=C 6
 AC EX W
 REG=C 2
 AC EX W
 @READA
 B=C W
 S6=0
 PGOSUB SCADJ
 @SEL2
 C=REG 2
 DADD=C
 C=0 W
 DATA=C
 @SEL2
 C=REG 6
 B=C W
MKNEP:
 @SEL1
 C=REG 12
 A=0 W
 A=C X
 RCR 3
 A=A-C X
 C=0 W
 C=B X
 C=C+C X
 ?A#C X
 ?C GOTO MKNDP
 @SEL1
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 A=A+B X
 @SEL2
 C=0 W
 C=A+C X
 REG=C 1
MKNDP:
 @SEL1
 C=REG 12
 A=0 W
 A=C X
 A=A+B X
 @READA
 B=C W
 A=0 W
 C=0 W
 PT=12
 LC 6
 PT=12
 A=C P
 C=B W
 ?A<C P
 ?NC PGOTO MKPUT
 C=M
 PT=12
 LC 5
 M=C
 @SEL2
 C=M
 REG=C 0
 PGOTO MKPUT
MKKING:
 @SEL1
 C=REG 12
 A=0 W
 A=C X
 @SEL1
 C=REG 0
 ?C#0 S
 ?C GOTO MKKB
 C=0 W
 C=A+C X
 REG=C 2
 GOTO MKKC
MKKB:
 C=0 W
 C=A+C X
 REG=C 3
MKKC:
 C=REG 12
 RCR 3
 A=A-C X
 C=0 W
 LDI 2
 ?A#C X
 ?NC GOTO MKCK
 C=-C X
 ?A#C X
 ?C PGOTO MKPUT
; queen side: rt = from-1 (rook), rf = from-4 (clear)
 @SEL1
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 A=A-1 X
 C=M
 PT=12
 LC 4
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 A=A-1 X
 A=A-1 X
 A=A-1 X
 C=0 W
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 PGOTO MKPUT
MKCK:
 @SEL1
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 A=A+1 X
 C=M
 PT=12
 LC 4
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 A=A+1 X
 A=A+1 X
 C=0 W
 AC EX X
 DADD=C
 AC EX X
 DATA=C
MKPUT:
 @SEL1
 C=REG 12
 A=0 W
 A=C X
 @SEL2
 C=REG 0
 B=C W
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 @SEL1
 C=REG 12
 RCR 3
 DADD=C
 C=0 W
 DATA=C
 S6=1
 PGOSUB SCADJ
 @SEL2
 C=REG 1
 M=C
 @SEL1
 C=M
 REG=C 1
 @SEL1
 C=REG 0
 @FLIP
 REG=C 0
 RTN
; ===================================================================== UNMAKE
UNMAKE:
 @SEL1
 C=REG 14
 M=C
 C=REG 12
 RCR 3
 DADD=C
 C=M
 DATA=C
 @SEL1
 C=REG 13
 M=C
 C=REG 12
 DADD=C
 C=M
 DATA=C
 @SEL1
 C=REG 15
 B=C W
 A=C W
 C=0 W
 C=A+C X
 REG=C 1
 C=B W
 RCR 3
 A=0 W
 PT=3
 A=C WPT
 C=0 W
 C=A+C WPT
 REG=C 4
 C=B W
 RCR 7
 A=0 W
 A=C X
 C=0 W
 C=A+C X
 REG=C 2
 C=B W
 RCR 10
 A=0 W
 A=C X
 C=0 W
 C=A+C X
 REG=C 3
 @SEL1
 C=REG 0
 @FLIP
 REG=C 0
 C=REG 14
 PT=12
 C=C-1 P
 ?C#0 P
 ?NC GOTO UMPAWN
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 ?C#0 P
 ?NC GOTO UMKING
 RTN
UMPAWN:
 C=REG 1
 A=0 W
 A=C X
 ?A#0 X
 ?NC RTN
 C=REG 12
 ?A#C X
 ?C RTN
 C=REG 14
 ?C#0 S
 ?C GOTO UMPB
 C=0 W
 LDI 10
 A=A-C X
 C=0 W
 PT=13
 LC 9
 LC 1
 GOTO UMPW
UMPB:
 C=0 W
 LDI 10
 A=A+C X
 C=0 W
 PT=12
 LC 1
UMPW:
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 RTN
UMKING:
 C=REG 12
 A=0 W
 A=C X
 RCR 3
 A=A-C X
 C=0 W
 LDI 2
 ?A#C X
 ?NC GOTO UMCK
 C=-C X
 ?A#C X
 ?C RTN
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 A=A-1 X
 C=0 W
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 A=A-1 X
 A=A-1 X
 A=A-1 X
 @SEL1
 C=REG 14
 PT=12
 LC 4
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 RTN
UMCK:
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 A=A+1 X
 C=0 W
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 A=A+1 X
 A=A+1 X
 @SEL1
 C=REG 14
 PT=12
 LC 4
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 RTN
; ===================================================================== SEARCH
SEARCH:
 @SEL1
 C=0 W
 REG=C 5
 REG=C 7
 C=N
 RCR 10
 A=0 W
 A=C X
 C=0 W
 LDI 37
 C=A+C X
 REG=C 9
 C=0 W
 PT=7
 LC 15
 LC 15
 LC 15
 LC 15
 LC 0
 LC 0
 LC 0
 LC 1
 REG=C 11
NODE:
 @SEL1
 C=REG 0
 ?C#0 S
 ?C GOTO NDB
 C=REG 2
 PT=13
 LC 9
 B=C W
 GOTO NDA
NDB:
 C=REG 3
 B=C W
NDA:
 PGOSUB ATT
 @SEL1
 C=REG 11
 PT=13
 C=0 P
 ?S7=1
 ?NC GOTO NDN
 LC 1
NDN:
 REG=C 11
 PGOTO GEN
GENDONE:
NEXT:
 @SEL1
 C=REG 10
 DADD=C
 C=DATA
 PT=3
 ?C#0 WPT
 ?NC PGOTO ENDNODE
 A=C W
 C=0 W
 C=A+C WPT
 M=C
 A=0 WPT
 AC EX W
 RCR 4
 DATA=C
 ?C#0 W
 ?C GOTO NXDEC
 @SEL1
 C=REG 10
 C=C+1 X
 REG=C 10
NXDEC:
 C=N
 RCR 3
 B=0 W
 BC EX X
 C=M
 A=0 W
 PT=1
 A=C WPT
 A=A-B WPT
 A=A+B X
 C=M
 RCR 2
 AC EX W
 M=C
 PT=12
 A=0 P
 A=0 S
 PT=1
 A=A-B WPT
 A=A+B X
 C=0 W
 C=A+C X
 RCR 11
 A=C W
 C=M
 C=C|A
 M=C
 @SEL1
 C=M
 REG=C 12
; ---- validate filter
 C=REG 5
 ?C#0 X
 ?C GOTO NXGO
 C=REG 8
 ?C#0 S
 ?NC GOTO NXGO
 A=C W
 C=REG 12
 PT=5
 ?A#C WPT
 ?C PGOTO NEXT
NXGO:
 PGOSUB MAKE
 @SEL1
 C=REG 0
 ?C#0 S
 ?C GOTO LGW
 C=REG 3
 B=C W
 GOTO LGA
LGW:
 C=REG 2
 PT=13
 LC 9
 B=C W
LGA:
 @SEL1
 C=REG 11
 ?C#0 S
 ?C GOTO LGFULL
 C=REG 14
 PT=12
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGPWN
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGFULL
 GOTO LGPIN
LGFULL:
 PGOSUB ATT
 ?S7=1
 ?NC PGOTO NXLEG
 PGOSUB UNMAKE
 PGOTO NEXT
LGPWN:
 C=REG 15
 A=0 W
 A=C X
 ?A#0 X
 ?NC GOTO LGPIN
 C=REG 12
 ?A#C X
 ?NC GOTO LGFULL
LGPIN:
 C=REG 12
 RCR 3
 A=0 W
 A=C X
 C=0 W
 C=B X
 A=A-C X
 C=0 W
 LDI ALGNOFS
 A=A+C X
 C=0 W
 C=A+C X
 RCR 11
 A=C W
 C=N
 RCR 3
 C=A+C M
 CXISA
 ?C#0 X
 ?NC PGOTO NXLEG
 M=C
 C=0 W
 PT=2
 LC 1
 A=0 W
 PT=2
 A=C P
 C=M
 S2=0
 ?A<C P
 ?NC GOTO LGP1
 S2=1
LGP1:
 C=0 M
 C=0 S
 PT=1
 C=0 P
 PT=2
 ?C#0 P
 ?NC GOTO LGPOS
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGNEG
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGPOS
LGNEG:
 C=0 P
 C=-C X
 GOTO LGP2
LGPOS:
 C=0 P
LGP2:
 M=C
 A=0 W
 C=B W
 A=C S
 A=A+B X
LGR:
 C=M
 A=A+C X
 @READA
 ?C#0 W
 ?NC GOTO LGR
 ?A#C S
 ?C GOTO NXLEG
 PT=12
 C=C-1 P
 C=C-1 P
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGB
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGRK
 C=C-1 P
 ?C#0 P
 ?NC GOTO LGBAD
 GOTO NXLEG
LGB:
 ?S2=1
 ?C GOTO LGBAD
 GOTO NXLEG
LGRK:
 ?S2=1
 ?NC GOTO LGBAD
 GOTO NXLEG
LGBAD:
 PGOSUB UNMAKE
 PGOTO NEXT
NXLEG:
 @SEL1
 C=REG 11
 PT=12
 LC 1
 REG=C 11
 C=REG 5
 A=0 W
 A=C X
 A=A+1 X
 C=REG 6
 ?A#C X
 ?C PGOTO DESCEND
 C=REG 4
 A=0 W
 PT=3
 A=C WPT
 @SEL1
 C=REG 0
 ?C#0 S
 ?C GOTO LFW
 C=0 W
 C=A+C WPT
 C=-C WPT
 A=0 W
 A=C WPT
LFW:
 @SEL2
 AC EX W
 REG=C 14
 PGOSUB UNMAKE
 PGOTO SCOREUPD
; ---------------------------------------------------------------- DESCEND
DESCEND:
 @SEL1
 C=REG 5
 A=0 W
 A=C X
 C=0 W
 C=A+C X
 C=C+C X
 C=A+C X
 C=C+C X
 C=A+C X
 AC EX X
 C=N
 RCR 10
 A=A+C X
 C=0 W
 LDI 16
 A=A+C X
 B=0 W
 AB EX X
 @PUSH 9
 @PUSH 10
 @PUSH 11
 @PUSH 12
 @PUSH 13
 @PUSH 14
 @PUSH 15
 @SEL1
 C=REG 5
 C=C+1 X
 REG=C 5
 C=REG 11
 A=0 W
 PT=3
 A=C WPT
 RCR 4
 B=0 W
 BC EX WPT
 C=0 W
 C=B WPT
 C=-C WPT
 M=C
 C=0 W
 C=A+C WPT
 C=-C WPT
 RCR 10
 A=C W
 C=M
 C=C|A
 REG=C 11
 PGOTO NODE
; ---------------------------------------------------------------- ENDNODE
ENDNODE:
 @SEL1
 C=REG 11
 PT=12
 ?C#0 P
 ?NC GOTO ENNL
 RCR 8
 A=0 W
 PT=3
 A=C WPT
 GOTO ENV
ENNL:
 ?C#0 S
 ?C GOTO ENMATE
 C=0 W
 PT=3
 LC 8
 PT=3
 A=0 W
 A=C WPT
 GOTO ENV
ENMATE:
 C=0 W
 PT=3
 LC 3
 LC 1
 LC 14
 LC 0
 A=0 W
 PT=3
 A=C WPT
 C=REG 5
 A=A+C X
ENV:
 C=REG 5
 ?C#0 X
 ?NC PGOTO ROOTDONE
 C=0 W
 PT=3
 C=A+C WPT
 C=-C WPT
 A=C W
 @SEL2
 AC EX W
 REG=C 14
 @SEL1
 C=REG 5
 C=C-1 X
 REG=C 5
 A=0 W
 A=C X
 C=0 W
 C=A+C X
 C=C+C X
 C=A+C X
 C=C+C X
 C=A+C X
 AC EX X
 C=N
 RCR 10
 A=A+C X
 C=0 W
 LDI 16
 A=A+C X
 B=0 W
 AB EX X
 @POP 9
 @POP 10
 @POP 11
 @POP 12
 @POP 13
 @POP 14
 @POP 15
 PGOSUB UNMAKE
; ---------------------------------------------------------------- SCOREUPD (s in block2 REG14)
SCOREUPD:
 @SEL2
 C=REG 14
 M=C
 @SEL1
 C=REG 11
 RCR 8
 A=0 W
 PT=3
 A=C WPT
 C=M
 ?A<C WPT
 ?NC PGOTO NEXT
 A=0 W
 A=C WPT
 C=REG 11
 RCR 8
 PT=3
 C=0 WPT
 C=A+C WPT
 RCR 6
 REG=C 11
 C=REG 5
 ?C#0 X
 ?C GOTO SU2
 C=REG 12
 REG=C 7
SU2:
 C=REG 11
 A=0 W
 PT=3
 A=C WPT
 C=M
 ?A<C WPT
 ?NC PGOTO NEXT
 A=0 W
 A=C WPT
 C=REG 11
 PT=3
 C=0 WPT
 C=A+C WPT
 REG=C 11
 RCR 4
 ?A<C WPT
 ?C PGOTO NEXT
 PGOTO ENDNODE
; ---------------------------------------------------------------- ROOTDONE
ROOTDONE:
 @SEL1
 C=REG 11
 A=0 W
 PT=12
 ?C#0 P
 ?NC GOTO RD1
 A=A+1 X
RD1:
 PGOSUB I2F
 M=C
 @SELR 8
 C=M
 DATA=C
 @SEL1
 C=REG 11
 A=0 W
 ?C#0 S
 ?NC GOTO RD2
 A=A+1 X
RD2:
 PGOSUB I2F
 M=C
 @SELR 9
 C=M
 DATA=C
 @SEL1
 C=REG 7
 RCR 3
 A=0 W
 A=C X
 PGOSUB ABS2Q
 PGOSUB I2F
 M=C
 @SELR 6
 C=M
 DATA=C
 @SEL1
 C=REG 7
 A=0 W
 A=C X
 PGOSUB ABS2Q
 PGOSUB I2F
 M=C
 @SELR 7
 C=M
 DATA=C
 PGOTO EXIT
ABS2Q:
 ?A#0 X
 ?NC RTN
 C=N
 RCR 3
 A=A-C X
 C=0 W
 LDI 10
 A=A+C X
 RTN
; ===================================================================== GEN
GEN:
 @SEL1
 C=REG 9
 REG=C 10
 M=C
 @SEL2
 C=M
 REG=C 5
 C=0 W
 REG=C 4
 REG=C 3
 S1=1
GPASS:
 PGOSUB SETA
 C=0 W
 LDI 21
 A=C X
 C=N
 RCR 3
 B=0 W
 BC EX X
 A=A+B X
 AB EX X
GSCAN:
 C=B X
 DADD=C
 C=DATA
 ?C#0 W
 ?NC GOTO GNEXT
 ?A<C P
 ?C GOTO GOFF
 ?A#C S
 ?C GOTO GNEXT
 C=C-1 P
 ?C#0 P
 ?NC PGOTO GPAWN
 C=C-1 P
 ?C#0 P
 ?NC GOTO GKNI
 C=C-1 P
 ?C#0 P
 ?NC GOTO GBIS
 C=C-1 P
 ?C#0 P
 ?NC GOTO GROO
 C=C-1 P
 ?C#0 P
 ?NC GOTO GQUE
 S3=1
 S2=0
 @SEL2
 C=REG 13
 GOTO GDIRS
GNEXT:
 BC EX X
 C=C+1 X
 BC EX X
 GOTO GSCAN
GOFF:
 C=C-1 P
 C=C-1 P
 ?A#C P
 ?C GOTO GNEXT
 ?S1=1
 ?NC PGOTO GDONE
 S1=0
 GOTO GPASS
GKNI:
 S3=0
 S2=0
 @SEL2
 C=REG 10
 GOTO GDIRS
GBIS:
 S3=0
 S2=1
 @SEL2
 C=REG 12
 GOTO GDIRS
GROO:
 S3=0
 S2=1
 @SEL2
 C=REG 11
 GOTO GDIRS
GQUE:
 S3=0
 S2=1
 @SEL2
 C=REG 13
GDIRS:
 M=C
GDIR:
 C=M
 CXISA
 ?C#0 X
 ?NC GOTO GDEND
 @SIGNEXT
 M=C
 A=0 X
 A=A+B X
GRAY:
 C=M
 A=A+C X
 @READA
 ?C#0 W
 ?C GOTO GOCC
 ?S1=1
 ?C GOTO GEMP
 PGOSUB ADDMV
GEMP:
 ?S2=1
 ?C GOTO GRAY
 GOTO GNXD
GOCC:
 PT=12
 ?A<C P
 ?C GOTO GNXD
 ?A#C S
 ?NC GOTO GNXD
 ?S1=1
 ?NC GOTO GNXD
 PGOSUB ADDMV
GNXD:
 C=M
 C=C+1 M
 M=C
 GOTO GDIR
GDEND:
 PT=12
 ?S3=1
 ?NC PGOTO GNEXT
 ?S1=1
 ?C PGOTO GNEXT
 PGOTO GCASTLE
GNEXTF:
 PT=12
 PGOTO GNEXT
; ---------------------------------------------------------------- pawn
GPAWN:
 ?S1=1
 ?NC GOTO GPQ
 S2=0
GPC0:
 C=0 W
 ?A#0 S
 ?C GOTO GPCB
 LDI 9
 ?S2=1
 ?NC GOTO GPCT
 LDI 11
 GOTO GPCT
GPCB:
 LDI 11
 ?S2=1
 ?NC GOTO GPCN
 LDI 9
GPCN:
 C=-C X
GPCT:
 A=0 X
 A=A+C X
 A=A+B X
 @READA
 ?C#0 W
 ?NC GOTO GPEP
 PT=12
 ?A<C P
 ?C GOTO GPCX
 ?A#C S
 ?NC GOTO GPCX
GPADD:
 PGOSUB ADDMV
 GOTO GPCX
GPEP:
 @SEL1
 C=REG 1
 ?A#C X
 ?NC GOTO GPADD
GPCX:
 PT=12
 ?S2=1
 ?C PGOTO GNEXT
 S2=1
 GOTO GPC0
GPQ:
 C=0 W
 LDI 10
 ?A#0 S
 ?NC GOTO GPQ1
 C=-C X
GPQ1:
 M=C
 A=0 X
 A=A+B X
 A=A+C X
 @READA
 ?C#0 W
 ?C PGOTO GNEXT
 PGOSUB ADDMV
 A=0 X
 A=A+B X
 C=M
 A=A-C X
 A=A-C X
 @READA
 PT=12
 ?A<C P
 ?NC PGOTO GNEXT
 A=0 X
 A=A+B X
 C=M
 A=A+C X
 A=A+C X
 @READA
 ?C#0 W
 ?C PGOTO GNEXT
 PGOSUB ADDMV
 PGOTO GNEXT
; ---------------------------------------------------------------- castling (B = king square)
GCASTLE:
 C=B X
 DADD=C
 C=DATA
 PT=11
 ?C#0 P
 ?NC PGOTO GNEXTF
 @SEL1
 C=REG 11
 ?C#0 S
 ?C PGOTO GNEXTF
 S2=0
GCAS1:
 A=0 X
 A=A+B X
GCW:
 C=0 W
 LDI 1
 ?S2=1
 ?NC GOTO GCW1
 C=-C X
GCW1:
 A=A+C X
 @READA
 ?C#0 W
 ?NC GOTO GCW
 ?A#C S
 ?C PGOTO GCNX
 PT=12
 C=C-1 P
 C=C-1 P
 C=C-1 P
 C=C-1 P
 ?C#0 P
 ?C PGOTO GCNX
 PT=11
 C=C-1 P
 ?C#0 P
 ?C PGOTO GCNX
; transit square king+d not attacked
 @SEL2
 C=B W
 REG=C 9
 C=ST
 REG=C 8
 C=0 W
 LDI 1
 ?S2=1
 ?NC GOTO GCT1
 C=-C X
GCT1:
 A=0 W
 A=A+C X
 A=A+B X
 B=0 W
 AB EX X
 @SEL1
 C=REG 0
 @FLIP
 BC EX S
 PGOSUB ATT
 ?S7=1
 ?C GOTO GCBAD
 @SEL2
 C=REG 8
 ST=C
 C=REG 9
 B=C W
 PGOSUB SETA
 C=0 W
 LDI 2
 ?S2=1
 ?NC GOTO GCT2
 C=-C X
GCT2:
 A=0 X
 A=A+C X
 A=A+B X
 PGOSUB ADDMV
 GOTO GCNX
GCBAD:
 @SEL2
 C=REG 8
 ST=C
 C=REG 9
 B=C W
 PGOSUB SETA
GCNX:
 ?S2=1
 ?C PGOTO GNEXTF
 S2=1
 PGOTO GCAS1
; ---------------------------------------------------------------- list finalize
GDONE:
 @SEL2
 C=REG 4
 M=C
 C=REG 5
 A=0 W
 A=C X
 C=M
 ?C#0 W
 ?NC GOTO GDZ
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 A=A+1 X
GDZ:
 C=0 W
 AC EX X
 DADD=C
 AC EX X
 DATA=C
 A=A+1 X
 @SEL1
 C=0 W
 C=A+C X
 REG=C 9
 PGOTO GENDONE
