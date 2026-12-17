; Detonator Highscore (F2), three-voice disk-loader replay.
; Main loader calls $41B0E once per PAL frame; not the unused CIA-B wrapper.
; Copy exact original channel snapshot, with data relocations prepared by caller.
        section f2_replay,code
        xdef F2Init,F2Tick,F2Stop
F2Init:
        movem.l d0-d2/a0-a2/a4,-(sp)
        move.w #$000f,DMACON
        jsr RelocateTrackDirectory
        tst.l d0
        bne.s .done
        move.l a4,F2TrackImage
        lea $912(a4),a0
        lea F2Ch0,a1
        moveq #44,d0
.copy:
        move.l (a0)+,(a1)+
        dbf d0,.copy
.done:
        movem.l (sp)+,d0-d2/a0-a2/a4
        rts
F2Stop:
        move.w #$000f,DMACON
        clr.w $dff0a8
        clr.w $dff0b8
        clr.w $dff0c8
        rts
F2Label_0004:
	LEA	F2Hardware,A1
	JSR	F2Label_000A
	CMPI.W	#$0003,28(A1)
	BEQ.W	F2Label_0007
	CMPI.W	#$000c,28(A1)
	BEQ.W	F2Label_0009
	CMPI.W	#$0001,28(A1)
	BEQ.W	F2Label_0005
	RTS
F2Label_0005:
	MOVE.L	24(A1),D0
	MOVE.W	D0,DMACON
	MOVE.L	#$00000100,D0
F2Label_0006:
	CLR.W	10(A6)
	DBF	D0,F2Label_0006
	RTS
F2Label_0007:
	MOVE.L	24(A1),D0
	ORI.W	#$8000,D0
	MOVE.L	38(A1),D1
	LSR.L	#1,D1
	MOVE.W	D1,4(A6)
	MOVE.L	34(A1),(A6)
	MOVE.W	D0,DMACON
	MOVE.L	#$00000020,D0
F2Label_0008:
	NOP
	DBF	D0,F2Label_0008
	MOVE.W	#$0001,4(A6)
	MOVE.L	#F2Silence,(A6)
	RTS
F2Label_0009:
	MOVE.W	44(A1),8(A6)
	MOVE.W	42(A1),6(A6)
	RTS
F2Label_000A:
	LEA	AUD0LCH,A6
	CMPI.L	#$00000001,24(A1)
	BEQ.W	F2Label_000C
	LEA	AUD1LCH,A6
	CMPI.L	#$00000002,24(A1)
	BEQ.W	F2Label_000C
	LEA	AUD2LCH,A6
	CMPI.L	#$00000004,24(A1)
	BEQ.W	F2Label_000C
	LEA	AUD3LCH,A6
F2Label_000C:
	RTS
F2Tick:
	MOVEM.L	D0-D7/A0-A6,-(A7)
	LEA	F2Ch0,A0
	BSR.W	F2Label_0015
	LEA	F2Ch1,A0
	BSR.W	F2Label_0015
	LEA	F2Ch2,A0
	BSR.W	F2Label_0015
	MOVEM.L	(A7)+,D0-D7/A0-A6
	RTS
F2Label_0015:
	SUBQ.W	#1,4(A0)
	BNE.W	F2Label_001D
	CLR.W	22(A0)
F2Label_0016:
	MOVEA.L	6(A0),A1
	TST.W	(A1)
	BNE.W	F2Label_0019
	ADDI.L	#$00000008,10(A0)
F2Label_0017:
	MOVEA.L	10(A0),A1
	TST.L	(A1)
	BNE.W	F2Label_0018
	MOVE.L	14(A0),10(A0)
	BRA.W	F2Label_0017
F2Label_0018:
	MOVE.L	(A1),6(A0)
	MOVE.L	4(A1),18(A0)
	BRA.W	F2Label_0016
F2Label_0019:
	CMPI.W	#$0080,(A1)
	BNE.W	F2Label_001A
	MOVE.L	2(A1),0(A0)
	ADDI.L	#$00000006,6(A0)
	BRA.W	F2Label_0016
F2Label_001A:
	CMPI.W	#$0081,(A1)
	BNE.W	F2Label_001B
	ADDQ.W	#1,22(A0)
	MOVE.W	4(A1),24(A0)
	CLR.W	28(A0)
	MOVE.W	2(A1),4(A0)
	LEA	6(A1),A2
	MOVE.L	A2,28(A0)
	CLR.L	D0
	MOVE.W	24(A0),D0
	ADDI.L	#$00000003,D0
	MULU	#$0002,D0
	ADD.L	D0,6(A0)
	LEA	F2Hardware,A2
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$0001,28(A2)
	CLR.B	30(A2)
	MOVEM.L	A0-A1,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,A0-A1
	LEA	F2Hardware,A2
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$0003,28(A2)
	CLR.B	30(A2)
	MOVEA.L	0(A0),A3
	MOVE.L	2(A3),38(A2)
	MOVE.L	6(A3),34(A2)
	MOVE.W	10(A3),46(A2)
	MOVEM.L	D1/A0-A3,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,D1/A0-A3
	BRA.W	F2Label_001D
F2Label_001B:
	CMPI.W	#$0082,(A1)
	BNE.W	F2Label_001C
	MOVE.W	2(A1),4(A0)
	ADDI.L	#$00000004,6(A0)
	LEA	F2Hardware,A2
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$0001,28(A2)
	CLR.B	30(A2)
	MOVEM.L	A0-A1,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,A0-A1
	BRA.W	F2Label_001D
F2Label_001C:
	LEA	F2Hardware,A2
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$0001,28(A2)
	CLR.B	30(A2)
	MOVEM.L	A0-A1,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,A0-A1
	CLR.L	D0
	MOVE.W	2(A1),4(A0)
	MOVE.W	(A1),D0
	CLR.L	D1
	MOVEA.L F2TrackImage,A2
        LEA $a02(A2),A2
	ADD.L	18(A0),D0
	SUBI.L	#$00000001,D0
	MULU	#$0002,D0
	MOVE.W	0(A2,D0.L),D1
	LEA	F2Hardware,A2
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$0003,28(A2)
	CLR.B	30(A2)
	MOVEA.L	0(A0),A3
	MOVE.L	2(A3),38(A2)
	MOVE.L	6(A3),34(A2)
	MOVE.W	10(A3),46(A2)
	MOVEM.L	D1/A0-A3,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,D1/A0-A3
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$000c,28(A2)
	CLR.B	30(A2)
	MOVE.W	D1,42(A2)
	MOVE.W	0(A3),44(A2)
	MOVEM.L	D1/A0-A3,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,D1/A0-A3
	ADDI.L	#$00000004,6(A0)
F2Label_001D:
	TST.W	22(A0)
	BEQ.W	F2Label_001F
	CLR.L	D0
	MOVE.W	26(A0),D0
	MULU	#$0002,D0
	CLR.L	D1
	MOVEA.L	28(A0),A3
	MOVE.W	0(A3,D0.L),D1
	CLR.L	D0
	MOVEA.L F2TrackImage,A3
        LEA $a02(A3),A3
	ADD.L	18(A0),D1
	SUBI.L	#$00000001,D1
	MULU	#$0002,D1
	MOVE.W	0(A3,D1.L),D0
	MOVEA.L	0(A0),A3
	LEA	F2Hardware,A2
	MOVE.L	32(A0),24(A2)
	MOVE.W	#$000c,28(A2)
	CLR.B	30(A2)
	MOVE.W	D0,42(A2)
	MOVE.W	0(A3),44(A2)
	MOVEM.L	A0-A3,-(A7)
	BSR.W	F2Label_0004
	MOVEM.L	(A7)+,A0-A3
	CLR.L	D0
	MOVE.W	26(A0),D0
	ADDQ.W	#1,D0
	CMP.W	24(A0),D0
	BNE.W	F2Label_001E
	CLR.L	D0
F2Label_001E:
	MOVE.W	D0,26(A0)
F2Label_001F:
	RTS
        section f2_silence,data_c
F2Silence:
        dc.w 0
        section f2_state,bss
F2TrackImage: ds.l 1
F2Ch0:  ds.b 60
F2Ch1:  ds.b 60
F2Ch2:  ds.b 60
F2Hardware: ds.b 60
