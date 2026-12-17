; Tristar 2 (F5). Caller owns Paula 0-3 and supplies one PAL replay tick.
; F5Data is the relocated local track data in Chip RAM. The original handler
; grabbed level 3 and chained the old vector. This port does not touch INTENA
; or the vector; it provides an ordinary call for the host-owned VBlank.
        section f5_replay,code
        xdef F5Init,F5Tick,F5Stop
F5Init:
        movem.l d0-d7/a0-a6,-(sp)
        move.w #$000f,DMACON
        lea F5Ch0,a0
        moveq #49,d0
.clearState:
        clr.l (a0)+
        dbf d0,.clearState
        jsr RelocateTrackDirectory
        tst.l d0
        bne.s F5Return
        bsr.w F5Setup
        move.w #$800f,DMACON
        bra.s F5Return
F5Tick:
        movem.l d0-d7/a0-a6,-(sp)
        lea F5Ch0,a0
        bsr.w F5Channel
        lea F5Ch1,a0
        bsr.w F5Channel
        lea F5Ch2,a0
        bsr.w F5Channel
        lea F5Ch3,a0
        bsr.w F5Channel
F5Return:
        movem.l (sp)+,d0-d7/a0-a6
        rts
F5Stop:
        movem.l d0-d7/a0-a6,-(sp)
        bsr.w F5Mute
        move.w #$000f,DMACON
        bra.s F5Return
F5Setup:
	LEA	F5Ch0,A0
	MOVE.L	#$00dff0a0,0(A0)
        move.l a4,a2
        adda.l #$8dc8,a2
        move.l a2,4(a0)
        move.l a2,8(a0)
	MOVE.W	#$0001,12(A0)
	BSR.S	LAB_0047
	LEA	F5Ch1,A0
	MOVE.L	#$00dff0b0,0(A0)
        move.l a4,a2
        adda.l #$8db8,a2
        move.l a2,4(a0)
        move.l a2,8(a0)
	MOVE.W	#$0002,12(A0)
	BSR.S	LAB_0047
	LEA	F5Ch2,A0
	MOVE.L	#$00dff0c0,0(A0)
        move.l a4,a2
        adda.l #$8dd8,a2
        move.l a2,4(a0)
        move.l a2,8(a0)
	MOVE.W	#$0004,12(A0)
	BSR.S	LAB_0047
	LEA	F5Ch3,A0
	MOVE.L	#$00dff0d0,0(A0)
        move.l a4,a2
        adda.l #$8df8,a2
        move.l a2,4(a0)
        move.l a2,8(a0)
	MOVE.W	#$0008,12(A0)
	BSR.S	LAB_0047
	RTS
LAB_0047:
	CLR.W	14(A0)
	MOVE.W	#$0001,16(A0)
	MOVEA.L	0(A0),A1
	CLR.W	8(A1)
	MOVEA.L	4(A0),A1
	MOVE.L	(A1),18(A0)
	MOVE.W	6(A1),22(A0)
	RTS
F5Mute:
	LEA	F5StopPeriods,A2
	LEA	F5Ch0,A0
	BSR.S	LAB_0049
	LEA	F5Ch1,A0
	BSR.S	LAB_0049
	LEA	F5Ch2,A0
	BSR.S	LAB_0049
	LEA	F5Ch3,A0
LAB_0049:
	MOVEA.L	0(A0),A1
	CLR.W	8(A1)
	MOVE.W	(A2)+,4(A1)
	RTS
F5Channel:
	CLR.B	D2
	MOVE.B	14(A0),D0
	ANDI.B	#$0c,D0
	BNE.S	LAB_0053
	MOVEA.L	0(A0),A1
	MOVE.W	36(A0),D0
	EXT.L	D0
	ADD.L	32(A0),D0
	MOVE.L	D0,0(A1)
	MOVE.W	38(A0),D1
	EXT.L	D1
	ADD.L	32(A0),D1
	SUB.L	D0,D1
	LSR.L	#1,D1
	MOVE.W	D1,4(A1)
	BRA.S	LAB_0054
LAB_0053:
	MOVEA.L	0(A0),A1
	MOVE.L	#F5Silence,0(A1)
	MOVE.W	#$0001,4(A1)
LAB_0054:
	SUBQ.W	#1,16(A0)
	BNE.W	LAB_0069
	MOVE.B	14(A0),D0
	ANDI.B	#$03,D0
	NOP
LAB_0055:
	BCLR	#3,14(A0)
	MOVEA.L	18(A0),A1
	TST.W	(A1)
	BNE.S	LAB_0058
	ADDI.L	#$00000008,4(A0)
	MOVEA.L	4(A0),A1
	TST.L	(A1)
	BEQ.S	LAB_0057
LAB_0056:
	MOVE.L	(A1),18(A0)
	MOVE.W	6(A1),22(A0)
	BRA.S	LAB_0055
LAB_0057:
	MOVEA.L	8(A0),A1
	MOVE.L	A1,4(A0)
	BRA.S	LAB_0056
LAB_0058:
	MOVE.W	(A1),D0
	CMPI.W	#$0083,D0
	BEQ.S	LAB_0059
	BCLR	#4,14(A0)
	MOVE.W	12(A0),DMACON
	DC.W	$143c
	DC.W	$ffff
LAB_0059:
	CMPI.W	#$0080,D0
	BNE.S	LAB_005D
	MOVEA.L	2(A1),A2
	BSET	#2,14(A0)
	TST.W	12(A2)
	BNE.S	LAB_005A
	BCLR	#2,14(A0)
LAB_005A:
	MOVEA.L	0(A0),A3
	MOVE.W	0(A2),8(A3)
	BTST	#2,14(A0)
	BNE.S	LAB_005B
	MOVE.W	4(A2),D0
	BRA.S	LAB_005C
LAB_005B:
	MOVE.W	2(A2),D0
LAB_005C:
	LSR.W	#1,D0
	MOVE.W	D0,4(A3)
	MOVE.W	D0,30(A0)
	MOVE.L	8(A2),D0
	MOVE.L	D0,0(A3)
	MOVE.L	D0,32(A0)
	MOVE.W	4(A2),36(A0)
	MOVE.W	6(A2),38(A0)
	MOVE.W	2(A2),40(A0)
	ADDQ.L	#6,18(A0)
	BRA.W	LAB_0055
LAB_005D:
	CMPI.W	#$0081,D0
	BNE.S	LAB_0060
	MOVE.W	2(A1),28(A0)
	BEQ.S	LAB_005E
	BSET	#0,14(A0)
	MOVE.W	12(A0),D0
	ORI.W	#$8000,D0
	MOVE.W	D0,DMACON
	BRA.S	LAB_005F
LAB_005E:
	BCLR	#0,14(A0)
LAB_005F:
	ADDQ.L	#4,18(A0)
	BRA.W	LAB_0055
LAB_0060:
	CMPI.W	#$0082,D0
	BNE.S	LAB_0063
	TST.W	2(A1)
	BEQ.S	LAB_0061
	BSET	#1,14(A0)
	MOVE.W	12(A0),D0
	ORI.W	#$8000,D0
	MOVE.W	D0,DMACON
	BRA.S	LAB_0062
LAB_0061:
	BCLR	#1,14(A0)
LAB_0062:
	ADDQ.L	#4,18(A0)
	BRA.W	LAB_0055
LAB_0063:
	CMPI.W	#$0083,D0
	BNE.S	LAB_0065
	BSET	#3,14(A0)
	BTST	#2,14(A0)
	BNE.S	LAB_0064
	MOVE.W	12(A0),DMACON
	DC.W	$143c
	DC.W	$ffff
	MOVEA.L	0(A0),A2
	MOVE.W	38(A0),D0
	EXT.L	D0
	ADD.L	32(A0),D0
	MOVE.L	D0,0(A2)
	MOVE.W	40(A0),D0
	SUB.W	38(A0),D0
	LSR.W	#1,D0
	MOVE.W	D0,4(A2)
LAB_0064:
	MOVE.W	2(A1),D0
	MULU	#$0003,D0
	MOVE.W	D0,16(A0)
	ADDQ.L	#4,18(A0)
	BRA.W	LAB_0069
LAB_0065:
	CMPI.W	#$0084,D0
	BNE.S	LAB_0066
	BSET	#4,14(A0)
	MOVE.W	2(A1),D0
	MULU	#$0003,D0
	MOVE.W	D0,16(A0)
	MOVE.W	4(A1),42(A0)
	LEA	6(A1),A2
	MOVE.L	A2,44(A0)
	CLR.W	48(A0)
	MOVE.W	42(A0),D0
	LSL.W	#1,D0
	ADDI.W	#$0006,D0
	EXT.L	D0
	ADD.L	D0,18(A0)
	BRA.S	LAB_0068
LAB_0066:
	SUBQ.W	#1,D0
	ADD.W	22(A0),D0
LAB_0067:
	ADDI.W	#$0004,D0
	LSL.W	#1,D0
	LEA	F5Periods,A2
	MOVE.W	0(A2,D0.W),24(A0)
	MOVE.W	2(A1),D0
	MULU	#$0003,D0
	MOVE.W	D0,16(A0)
	ADDQ.L	#4,18(A0)
LAB_0068:
	MOVE.B	14(A0),D0
	ANDI.B	#$03,D0
	BNE.S	LAB_0069
	MOVEA.L	0(A0),A2
	MOVE.L	32(A0),0(A2)
	MOVE.W	30(A0),4(A2)
LAB_0069:
	BTST	#4,14(A0)
	BEQ.S	LAB_006B
	MOVE.W	48(A0),D0
	EXT.L	D0
	LSL.L	#1,D0
	MOVEA.L	44(A0),A2
	MOVE.W	0(A2,D0.L),D0
	SUBQ.W	#1,D0
	ADD.W	22(A0),D0
	ADDI.W	#$0004,D0
	LSL.W	#1,D0
	LEA	F5Periods,A2
	MOVE.W	0(A2,D0.W),24(A0)
	MOVE.W	48(A0),D0
	ADDQ.W	#1,D0
	CMP.W	42(A0),D0
	BNE.S	LAB_006A
	CLR.W	D0
LAB_006A:
	MOVE.W	D0,48(A0)
	BRA.S	LAB_006F
LAB_006B:
	BTST	#0,14(A0)
	BEQ.S	LAB_006F
	MOVE.W	26(A0),D0
	CMP.W	24(A0),D0
	BEQ.S	LAB_0070
	BHI.S	LAB_006D
	ADD.W	28(A0),D0
	CMP.W	24(A0),D0
	BCS.S	LAB_006E
LAB_006C:
	MOVE.W	24(A0),D0
	BRA.S	LAB_006E
LAB_006D:
	SUB.W	28(A0),D0
	CMP.W	24(A0),D0
	BCS.S	LAB_006C
LAB_006E:
	MOVE.W	D0,26(A0)
	BRA.S	LAB_0070
LAB_006F:
	MOVE.W	24(A0),D0
	MOVE.W	D0,26(A0)
LAB_0070:
	MOVEA.L	0(A0),A2
	MOVE.W	26(A0),6(A2)
	TST.B	D2
	BNE.S	LAB_0071
	MOVE.B	14(A0),D0
	ANDI.B	#$03,D0
	BNE.S	LAB_0073
LAB_0071:
	MOVE.W	#$00c0,D0
LAB_0072:
	NOP
	DBF	D0,LAB_0072
	MOVE.W	12(A0),D0
	ORI.W	#$8000,D0
	MOVE.W	D0,DMACON
LAB_0073:
	RTS
F5StopPeriods:
        dc.w $5a31,$5b26,$3a5c,$3e5c
F5Periods:
        dc.w $021a,$01fc,$01e0,$01c5,$01ac,$0194,$017d,$0168
        dc.w $0153,$0140,$012e,$011d,$010d,$00fe,$00f0,$00e2
        dc.w $00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f
        dc.w $0087,$007f,$0078
        section f5_silence,data_c
F5Silence:
        dc.w 0
        section f5_state,bss
F5Ch0:  ds.b 50
F5Ch1:  ds.b 50
F5Ch2:  ds.b 50
F5Ch3:  ds.b 50
