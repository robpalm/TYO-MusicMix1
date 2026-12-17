; Sanxion (F7), original playback engine recovered from $425A8–$427E5.
; Loader calls init at $40168 and tick at $40180 once per PAL frame.
; Own Paula externally; no IRQ vector or CIA changes. Exported calls preserve
; registers, and Stop clears Paula DMA/volumes for track switching.
; F7EventData keeps its original engine-relative layout, including order,
; pattern, period and descriptor tables. Caller provides ten packed sample
; records in Chip RAM via TrackBuffer; no graphics or embedded credits required.
        section f7_replay,code
        xdef F7Init,F7Tick,F7Stop
HARDBASE equ $dff000

F7SilencePointer: dc.l F7Silence

F7Init:
        movem.l d0-d7/a0-a6,-(sp)
        lea F7StateBase(pc),a0
        lea 582(a0),a1
        moveq #27,d0
.reset:
        clr.l (a1)+
        dbf d0,.reset
        movea.l TrackBuffer,a1
        move.l a1,(a0)
        moveq #0,d0
        bsr.w F7InitCore
        movem.l (sp)+,d0-d7/a0-a6
        rts
F7Tick:
        movem.l d0-d7/a0-a6,-(sp)
        bsr.w F7TickCore
        movem.l (sp)+,d0-d7/a0-a6
        rts
F7Stop:
        movem.l a3,-(sp)
        bsr.w F7StopCore
        clr.w $dff0a8
        clr.w $dff0b8
        clr.w $dff0c8
        clr.w $dff0d8
        movea.l (sp)+,a3
        rts

F7StateBase:
        dc.l 0
F7InitCore:
	LEA	F7StateBase(PC),A3
	BSR.W	F7StopCore
	MOVEQ	#16,D7
	MOVEA.L	0(A3),A0
	LEA	F7SampleDescriptors(PC),A5
	MOVEQ	#9,D1
InitSamples:
	MOVE.L	(A0)+,D2
	MOVE.W	(A0)+,D3
	MOVE.L	A0,0(A5)
	ADDA.L	D2,A0
	LSR.L	#1,D2
	MOVE.W	D2,8(A5)
	MOVE.L	#$00369e99,D2
	DIVU	D3,D2
	MOVE.W	D2,12(A5)
	ADDA.L	D7,A5
	DBF	D1,InitSamples
	LEA	582(A3),A1
	ANDI.W	#$00ff,D0
	MULU	#$0012,D0
	LEA	1462(A3),A0
	MOVE.B	1(A0,D0.W),580(A3)
	MOVEQ	#0,D7
InitVoices:
	MOVE.W	#$0001,16(A1)
	SF	0(A1)
	LEA	1462(A3),A0
	MOVEA.L	2(A0,D0.W),A0
	ADDA.L	A3,A0
	MOVE.L	A0,8(A1)
	MOVE.L	#$00000004,12(A1)
	MOVEA.L	(A0),A0
	ADDA.L	A3,A0
	MOVE.L	A0,4(A1)
	ADDA.W	#$001c,A1
	ADDQ.W	#4,D0
	ADDQ.W	#1,D7
	CMP.W	#$0004,D7
	BNE.S	InitVoices
	rept 5
	nop
	endr ; no private level-4 vector installation
	ST	578(A3)
	RTS
F7StopCore:
	LEA	F7StateBase(PC),A3
	SF	578(A3)
	MOVE.W	#$000f,DMACON
	NOP
	NOP
	NOP
	NOP
TickDone:
	RTS
F7TickCore:
	LEA	F7StateBase(PC),A3
	TST.B	578(A3)
	BEQ.S	TickDone
	MOVEQ	#3,D7
VoiceLoop:
	MOVEQ	#0,D0
	LEA	HARDBASE,A6
	MOVE.W	#$001c,D0
	MULU	D7,D0
	LEA	582(A3),A0
	ADDA.L	D0,A0
	MOVE.W	D7,D0
	LSL.W	#4,D0
	ADDA.L	D0,A6
	MOVEA.L	4(A0),A1
	MOVEA.L	24(A0),A5
	TST.B	22(A0)
	BNE.S	AdvanceVoice
	ST	22(A0)
	MOVE.L	4(A5),D0
	BEQ.S	UseSilence
	MOVEA.L	0(A5),A2
	ADDA.L	D0,A2
	LSR.W	#1,D0
	MOVE.W	8(A5),D1
	SUB.W	D0,D1
	MOVE.L	A2,160(A6)
	MOVE.W	D1,164(A6)
	BRA.S	AdvanceVoice
UseSilence:
	MOVEA.L F7SilencePointer(pc),A2
	MOVE.L	A2,160(A6)
	MOVE.W	#$0100,164(A6)
AdvanceVoice:
	SUBQ.W	#1,16(A0)
	BEQ.S	ReadEvent
	CMPI.W	#$0001,16(A0)
	BNE.W	ApplySlide
	CLR.W	D1
	BSET	D7,D1
	MOVE.W	D1,DMACON
	BRA.W	ApplySlide
ReadEvent:
	CLR.W	0(A0)
NextCommand:
	MOVEQ	#0,D0
	MOVE.B	(A1)+,D0
	BPL.W	NoteEvent
	CMP.B	#$84,D0
	BEQ.S	NextPattern
	CMP.B	#$80,D0
	BEQ.S	SetInstrument
	CMP.B	#$81,D0
	BEQ.S	SlideEvent
	CMP.B	#$82,D0
	BEQ.S	RestEvent
	CMP.B	#$83,D0
	BEQ.S	SkipCommand
	BRA.S	NextCommand
SetInstrument:
	MOVE.B	(A1)+,D0
	LEA	F7SampleDescriptors(PC),A5
	LSL.W	#4,D0
	ADDA.L	D0,A5
	MOVE.L	A5,24(A0)
	BRA.S	NextCommand
RestEvent:
	MOVEQ	#0,D1
	MOVE.B	(A1)+,D0
	MOVE.B	580(A3),D1
	MULU	D1,D0
	MOVE.W	D0,16(A0)
	MOVE.L	A1,4(A0)
	MOVEA.L F7SilencePointer(pc),A2
	MOVE.L	A2,160(A6)
	MOVE.W	#$0100,164(A6)
	BRA.W	FinishVoice
SkipCommand:
	BRA.S	NextCommand
SlideEvent:
	MOVE.B	(A1)+,20(A0)
	BSET	#1,0(A0)
	BRA.S	NextCommand
NextPattern:
	MOVE.L	12(A0),D0
	MOVEA.L	8(A0),A2
	ADDA.L	D0,A2
	ADDQ.L	#4,D0
	TST.L	(A2)
	BNE.S	StartPattern
	MOVEA.L	8(A0),A2
	MOVEQ	#4,D0
StartPattern:
	MOVEA.L	(A2),A1
	ADDA.L	A3,A1
	MOVE.L	D0,12(A0)
	BRA.W	NextCommand
NoteEvent:
	MOVEQ	#0,D1
	MOVE.B	580(A3),D1
	MULU	D1,D0
	MOVE.W	D0,16(A0)
	MOVE.B	(A1)+,2(A0)
	MOVE.L	A1,4(A0)
	MOVE.L	0(A5),160(A6)
	MOVE.W	8(A5),164(A6)
	MOVE.W	14(A5),168(A6)
	CLR.W	D0
	LEA	F7Periods(PC),A2
	MOVE.W	12(A5),D1
	MOVEQ	#10,D2
	MOVE.B	2(A0),D0
	LSL.W	#1,D0
	MOVE.W	0(A2,D0.W),D0
	MULU	D1,D0
	LSR.L	D2,D0
	MOVE.W	D0,166(A6)
	MOVE.W	D0,18(A0)
	MOVE.W	#$8200,D1
	BSET	D7,D1
	MOVE.W	D1,DMACON
	SF	22(A0)
FinishVoice:
	DBF	D7,VoiceLoop
	RTS
ApplySlide:
	MOVEQ	#0,D0
	BTST	#1,0(A0)
	BEQ.W	FinishVoice
	MOVE.B	20(A0),D0
	EXT.W	D0
	ADD.W	18(A0),D0
	MOVE.W	D0,18(A0)
	MOVE.W	D0,166(A6)
	BRA.S	FinishVoice

F7EventData:
        incbin "analysis/generated/musicmix/f7-event-data.bin"
F7Periods           equ F7StateBase+$4b6
F7SampleDescriptors equ F7StateBase+$516
        ifne F7EventData-F7StateBase-$242
        fail "F7 replay layout drift"
        endc

        section f7_silence,bss_c
F7Silence: ds.b 512
