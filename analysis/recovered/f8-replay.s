; Music Mix F8 — recovered original SoundTracker replay, relocatable symbols.
; Not linked into Refined yet. Caller owns Paula and 50 Hz scheduling.
; F8ScoreEnvelope must be a writable Chip RAM copy of the exact 64-byte
; length prefix, header, patterns and samples. Init clears sample starts
; as the original did. F8Tick preserves the caller's integer registers.
; Keep the original delays/period handling until emulator A/B verification.
        section f8_replay,code
        xdef F8Init,F8Tick
        xref F8ScoreEnvelope

DMACON       equ $DFF096
AUD0LCH      equ $DFF0A0
AUD0LEN      equ $DFF0A4
AUD0VOL      equ $DFF0A8
AUD1LCH      equ $DFF0B0
AUD1LEN      equ $DFF0B4
AUD1VOL      equ $DFF0B8
AUD2LCH      equ $DFF0C0
AUD2LEN      equ $DFF0C4
AUD2VOL      equ $DFF0C8
AUD3LCH      equ $DFF0D0
AUD3LEN      equ $DFF0D4
AUD3VOL      equ $DFF0D8

F8Init:
        ; Resolve the sample starts once, using the disk's byte-length table.
        LEA F8ScoreEnvelope,A0
        LEA F8ScoreEnvelope+64,A2
        ADDA.L (A0)+,A2
        LEA F8SamplePointers,A1
        MOVE.W #$000e,D7

SetSamplePointer:
        MOVE.L A2,(A1)+
        ADDA.L (A0)+,A2
        DBF D7,SetSamplePointer
        MOVEA.L #F8SamplePointers,A0
        CLR.L D0

ClearSamplePrefix:
        MOVEA.L 0(A0,D0.L),A1
        CLR.L (A1)
        ADDQ.L #4,D0
        CMPI.L #$0000003c,D0
        BNE.W ClearSamplePrefix
        LEA F8ScoreEnvelope+64,A0
        MOVE.B 470(A0),F8OrderLength+1
        MOVE.B 471(A0),F8TempoByte+1
        MOVE.W #$ffff,F8LastPattern
        CLR.L F8TickCounter
        CLR.L F8OrderIndex
        CLR.L F8RowOffset
        MOVE.W #$0000,AUD0VOL
        MOVE.W #$0000,AUD1VOL
        MOVE.W #$0000,AUD2VOL
        MOVE.W #$0000,AUD3VOL
        MOVE.W #$000f,DMACON
        RTS
F8Tick:
        ; Advance one replay tick; every sixth tick decodes a new row.
        MOVEM.L D0-D7/A0-A6,-(A7)
        ADDQ.L #1,F8TickCounter
        CMPI.L #$00000006,F8TickCounter
        BNE.S ApplyEffects
        CLR.L F8TickCounter
        BRA.W DecodeRow

ApplyEffects:
        LEA F8Voice0,A6
        CMPI.B #$00,3(A6)
        BEQ.S ApplyCh1Effect
        MOVEA.L #$00dff0a0,A5
        BSR.S ApplyVoiceEffect

ApplyCh1Effect:
        LEA F8Voice1,A6
        CMPI.B #$00,3(A6)
        BEQ.S ApplyCh2Effect
        MOVEA.L #$00dff0b0,A5
        BSR.S ApplyVoiceEffect

ApplyCh2Effect:
        LEA F8Voice2,A6
        CMPI.B #$00,3(A6)
        BEQ.S ApplyCh3Effect
        MOVEA.L #$00dff0c0,A5
        BSR.S ApplyVoiceEffect

ApplyCh3Effect:
        LEA F8Voice3,A6
        CMPI.B #$00,3(A6)
        BEQ.S EffectsDone
        MOVEA.L #$00dff0d0,A5
        BSR.S ApplyVoiceEffect

EffectsDone:
        BRA.W TickDone

ApplyVoiceEffect:
        ; Voice effects: original arpeggio and period slide.
        MOVE.B 2(A6),D0
        ANDI.B #$0f,D0
        CMPI.B #$01,D0
        BEQ.W Arpeggio
        CMPI.B #$02,D0
        BEQ.W Portamento
        RTS

Arpeggio:
        CMPI.L #$00000001,F8TickCounter
        BEQ.S ArpeggioPhase1
        CMPI.L #$00000002,F8TickCounter
        BEQ.S ArpeggioPhase2
        CMPI.L #$00000003,F8TickCounter
        BEQ.S ArpeggioPhase3
        CMPI.L #$00000004,F8TickCounter
        BEQ.S ArpeggioPhase1
        CMPI.L #$00000005,F8TickCounter
        BEQ.S ArpeggioPhase2
        RTS

ArpeggioPhase1:
        CLR.L D0
        MOVE.B 3(A6),D0
        LSR.B #4,D0
        BRA.S LookupArpeggio

ArpeggioPhase2:
        CLR.L D0
        MOVE.B 3(A6),D0
        ANDI.B #$0f,D0
        BRA.S LookupArpeggio

ArpeggioPhase3:
        MOVE.W 16(A6),D2
        BRA.S WriteArpeggioPeriod

LookupArpeggio:
        LSL.L #1,D0
        CLR.L D1
        MOVE.W 16(A6),D1
        LEA F8Periods,A0

FindArpeggioPeriod:
        MOVE.W 0(A0,D0.L),D2
        CMP.W (A0),D1
        BEQ.S WriteArpeggioPeriod
        ADDQ.L #2,A0
        BRA.S FindArpeggioPeriod

WriteArpeggioPeriod:
        MOVE.W D2,6(A5)
        RTS

Portamento:
        CLR.L D0
        MOVE.B 3(A6),D0
        LSR.B #4,D0
        CMPI.B #$00,D0
        BEQ.S SlideDown
        ADD.W D0,(A6)
        MOVE.W (A6),6(A5)
        RTS

SlideDown:
        CLR.L D0
        MOVE.B 3(A6),D0
        ANDI.B #$0f,D0
        CMPI.B #$00,D0
        BEQ.S WriteSlidePeriod
        SUB.W D0,(A6)
        MOVE.W (A6),6(A5)

WriteSlidePeriod:
        RTS

DecodeRow:
        ; Use the current order entry, then decode a four-voice pattern row.
        LEA F8ScoreEnvelope+64,A0
        MOVEA.L A0,A3
        ADDA.L #$0000000c,A3
        MOVEA.L A0,A2
        ADDA.L #$000001d8,A2
        ADDA.L #$00000258,A0
        MOVE.L F8OrderIndex,D0
        CLR.L D1
        MOVE.B 0(A2,D0.L),D1
        MULU #$0400,D1
        ADD.L F8RowOffset,D1
        CLR.W F8DMAMask
        MOVEA.L #$00dff0a0,A5
        LEA F8Voice0,A6
        BSR.S DecodeVoice
        MOVEA.L #$00dff0b0,A5
        LEA F8Voice1,A6
        BSR.S DecodeVoice
        MOVEA.L #$00dff0c0,A5
        LEA F8Voice2,A6
        BSR.S DecodeVoice
        MOVEA.L #$00dff0d0,A5
        LEA F8Voice3,A6
        BSR.S DecodeVoice
        BRA.W StartDMA

DecodeVoice:
        MOVE.L 0(A0,D1.L),(A6)
        ADDQ.L #4,D1
        CLR.L D2
        MOVE.B 2(A6),D2
        dc.w    $0202,$fff0          ; andi.b #$f0,d2; original ignored upper immediate bits
        LSR.B #4,D2
        CMPI.B #$00,D2
        BEQ.S MaybeStartNote
        CLR.L D3
        LEA F8SamplePointers-4,A1
        MOVE.L D2,D4
        MULU #$0004,D2
        MULU #$001e,D4
        MOVE.L 0(A1,D2.L),4(A6)
        MOVE.W 0(A3,D4.L),8(A6)
        MOVE.W 2(A3,D4.L),18(A6)
        MOVE.W 4(A3,D4.L),D3
        CMPI.W #$0000,D3
        BEQ.S UseUnloopedSample
        MOVE.L 4(A6),D2
        ADD.L D3,D2
        MOVE.L D2,4(A6)
        MOVE.L D2,10(A6)
        MOVE.W 6(A3,D4.L),8(A6)
        MOVE.W 6(A3,D4.L),14(A6)
        MOVE.W 18(A6),8(A5)
        BRA.S MaybeStartNote

UseUnloopedSample:
        MOVE.L 4(A6),D2
        ADD.L D3,D2
        MOVE.L D2,10(A6)
        MOVE.W 6(A3,D4.L),14(A6)
        MOVE.W 18(A6),8(A5)

MaybeStartNote:
        CMPI.W #$0000,(A6)
        BEQ.S VoiceDone
        MOVE.W (A6),16(A6)
        MOVE.W 20(A6),DMACON
        MOVE.L 4(A6),0(A5)
        MOVE.W 8(A6),4(A5)
        MOVE.W 0(A6),6(A5)
        MOVE.W 20(A6),D0
        OR.W D0,F8DMAMask

VoiceDone:
        RTS

StartDMA:
        ; Original CPU-counted DMA settle delay; keep for stock PAL tests.
        MOVE.L #$0000012c,D0

DMADelay:
        DBF D0,DMADelay
        MOVE.L #$00008000,D0
        ADD.W F8DMAMask,D0
        MOVE.W D0,DMACON
        MOVEA.L #F8Voice3,A6
        CMPI.W #$0001,14(A6)
        BNE.S SetCh2Loop
        MOVE.L 10(A6),AUD3LCH
        MOVE.W 14(A6),AUD3LEN

SetCh2Loop:
        MOVEA.L #F8Voice2,A6
        CMPI.W #$0001,14(A6)
        BNE.S SetCh1Loop
        MOVE.L 10(A6),AUD2LCH
        MOVE.W 14(A6),AUD2LEN

SetCh1Loop:
        MOVEA.L #F8Voice1,A6
        CMPI.W #$0001,14(A6)
        BNE.S SetCh0Loop
        MOVE.L 10(A6),AUD1LCH
        MOVE.W 14(A6),AUD1LEN

SetCh0Loop:
        MOVEA.L #F8Voice0,A6
        CMPI.W #$0001,14(A6)
        BNE.S AdvanceRow
        MOVE.L 10(A6),AUD0LCH
        MOVE.W 14(A6),AUD0LEN

AdvanceRow:
        ADDI.L #$00000010,F8RowOffset
        CMPI.L #$00000400,F8RowOffset
        BNE.S TickDone
        CLR.L F8RowOffset
        ADDQ.L #1,F8OrderIndex
        CLR.L D0
        MOVE.W F8OrderLength,D0
        MOVE.L F8OrderIndex,D1
        CMP.L D0,D1
        BNE.S TickDone
        CLR.L F8OrderIndex

TickDone:
        MOVEM.L (A7)+,D0-D7/A0-A6
        RTS

        ; Historical period table, reproduced by the loader's score replay.
F8Periods:
        dc.w    856,808,762,720,678,640,604,570,538,508,480,453
        dc.w    428,404,381,360,339,320,302,285,269,254,240,226
        dc.w    214,202,190,180,170,160,151,143,135,127,120,113

        section f8_voice_state,data
        ; Instrument fields are written by DecodeVoice; DMA channel masks
        ; are the only intentional static channel configuration.
F8Voice0:       dcb.b 20,0
                dc.w 1
F8Voice1:       dcb.b 20,0
                dc.w 2
F8Voice2:       dcb.b 20,0
                dc.w 4
F8Voice3:       dcb.b 20,0
                dc.w 8

        section f8_replay_state,bss
F8RowOffset:    ds.l 1
F8OrderIndex:   ds.l 1
F8TickCounter:  ds.l 1
F8OrderLength:  ds.w 1
F8LastPattern:  ds.w 1
F8TempoByte:    ds.w 1
F8DMAMask:      ds.w 1
F8SamplePointers: ds.l 15
