; HQC and MCP (F4). The chosen disk path is the explicit raster-tick
; player, not the standalone CIA-B/vector install or cleanup.
        section f4_replay,code
F4Init:
        movem.l d0-d7/a0-a6,-(sp)
        jsr     RelocateTrackDirectory
        tst.l   d0
        beq.s   F4InitVoices
        movem.l (sp)+,d0-d7/a0-a6
        rts
F4InitVoices:
        LEA F4Voice0,A0
        lea     $6284(a4),a2
        move.l  a2,10(a0)
        lea     $62ac(a4),a2
        move.l  a2,14(a0)
        CLR.W 22(A0)
        MOVEA.L 10(A0),A1
        MOVE.L (A1),6(A0)
        MOVE.L 4(A1),18(A0)
        MOVE.W #$0001,4(A0)
        MOVE.L #$00000001,32(A0)
        LEA F4Voice1,A0
        lea     $62bc(a4),a2
        move.l  a2,10(a0)
        lea     $631c(a4),a2
        move.l  a2,14(a0)
        CLR.W 22(A0)
        MOVEA.L 10(A0),A1
        MOVE.L (A1),6(A0)
        MOVE.L 4(A1),18(A0)
        MOVE.W #$0001,4(A0)
        MOVE.L #$00000002,32(A0)
        LEA F4Voice2,A0
        lea     $6334(a4),a2
        move.l  a2,10(a0)
        lea     $6394(a4),a2
        move.l  a2,14(a0)
        CLR.W 22(A0)
        MOVEA.L 10(A0),A1
        MOVE.L (A1),6(A0)
        MOVE.L 4(A1),18(A0)
        MOVE.W #$0001,4(A0)
        MOVE.L #$00000004,32(A0)
        LEA F4Voice3,A0
        lea     $6494(a4),a2
        move.l  a2,10(a0)
        lea     $64f4(a4),a2
        move.l  a2,14(a0)
        CLR.W 22(A0)
        MOVEA.L 10(A0),A1
        MOVE.L (A1),6(A0)
        MOVE.L 4(A1),18(A0)
        MOVE.W #$0001,4(A0)
        MOVE.L #$00000008,32(A0)
        movem.l (sp)+,d0-d7/a0-a6
        rts
F4Tick:
        MOVEM.L D0-D7/A0-A6,-(A7)
        LEA AUD0LCH,A6
        MOVE.W #$0001,4(A6)
        MOVE.L #F4Silence,(A6)
        LEA AUD1LCH,A6
        MOVE.W #$0001,4(A6)
        MOVE.L #F4Silence,(A6)
        LEA AUD2LCH,A6
        MOVE.W #$0001,4(A6)
        MOVE.L #F4Silence,(A6)
        LEA AUD3LCH,A6
        MOVE.W #$0001,4(A6)
        MOVE.L #F4Silence,(A6)
        MOVE.L #$fffffffc,D7
        LEA F4Voice0,A0
        BSR.W F4Voice
        MOVE.L #$fffffffc,D7
        LEA F4Voice1,A0
        BSR.W F4Voice
        MOVE.L #$fffffffc,D7
        LEA F4Voice2,A0
        BSR.W F4Voice
        MOVE.L #$fffffffc,D7
        LEA F4Voice3,A0
        BSR.W F4Voice
        MOVEM.L (A7)+,D0-D7/A0-A6
        RTS
F4Voice:
        SUBQ.W #1,4(A0)
        BNE.W F4CyclePitch
        CLR.W 22(A0)
F4NextEvent:
        MOVEA.L 6(A0),A1
        TST.W (A1)
        BNE.W F4ReadInstrument
        ADDI.L #$00000008,10(A0)
F4NextOrder:
        MOVEA.L 10(A0),A1
        TST.L (A1)
        BNE.W F4TakeOrder
        MOVE.L 14(A0),10(A0)
        BRA.W F4NextOrder
F4TakeOrder:
        MOVE.L (A1),6(A0)
        MOVE.L 4(A1),18(A0)
        BRA.W F4NextEvent
F4ReadInstrument:
        CMPI.W #$0080,(A1)
        BNE.W F4CheckCycle
        MOVE.L 2(A1),0(A0)
        ADDI.L #$00000006,6(A0)
        BRA.W F4NextEvent
F4CheckCycle:
        CMPI.W #$0081,(A1)
        BNE.W F4CheckRest
        ADDQ.W #1,22(A0)
        MOVE.W 4(A1),24(A0)
        CLR.W 28(A0)
        MOVE.W 2(A1),4(A0)
        LEA 6(A1),A2
        MOVE.L A2,28(A0)
        CLR.L D0
        MOVE.W 24(A0),D0
        ADDI.L #$00000003,D0
        MULU #$0002,D0
        ADD.L D0,6(A0)
        LEA F4Command,A2
        MOVE.L 32(A0),24(A2)
        MOVE.W #$0001,28(A2)
        CLR.B 30(A2)
        MOVEM.L A0-A1,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,A0-A1
        LEA F4Command,A2
        MOVE.L 32(A0),24(A2)
        MOVE.W #$0003,28(A2)
        CLR.B 30(A2)
        MOVEA.L 0(A0),A3
        MOVE.L 2(A3),38(A2)
        MOVE.L 6(A3),34(A2)
        MOVE.W 10(A3),46(A2)
        MOVEM.L D1/A0-A3,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,D1/A0-A3
        BRA.W F4CyclePitch
F4CheckRest:
        CMPI.W #$0082,(A1)
        BNE.W F4StartNote
        MOVE.W 2(A1),4(A0)
        ADDI.L #$00000004,6(A0)
        LEA F4Command,A2
        MOVE.L 32(A0),24(A2)
        MOVE.W #$0001,28(A2)
        CLR.B 30(A2)
        MOVEM.L A0-A1,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,A0-A1
        BRA.W F4CyclePitch
F4StartNote:
        LEA F4Command,A2
        MOVE.L 32(A0),24(A2)
        MOVE.W #$0001,28(A2)
        CLR.B 30(A2)
        MOVEM.L A0-A1,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,A0-A1
        CLR.L D0
        MOVE.W 2(A1),4(A0)
        MOVE.W (A1),D0
        CLR.L D1
        LEA F4Periods,A2
        ADD.L 18(A0),D0
        ADD.L D7,D0
        SUBI.L #$00000001,D0
        MULU #$0002,D0
        MOVE.W 0(A2,D0.L),D1
        LEA F4Command,A2
        MOVE.L 32(A0),24(A2)
        MOVE.W #$0003,28(A2)
        CLR.B 30(A2)
        MOVEA.L 0(A0),A3
        MOVE.L 2(A3),38(A2)
        MOVE.L 6(A3),34(A2)
        MOVE.W 10(A3),46(A2)
        MOVEM.L D1/A0-A3,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,D1/A0-A3
        MOVE.L 32(A0),24(A2)
        MOVE.W #$000c,28(A2)
        CLR.B 30(A2)
        MOVE.W D1,42(A2)
        MOVE.W 0(A3),44(A2)
        MOVEM.L D1/A0-A3,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,D1/A0-A3
        ADDI.L #$00000004,6(A0)
F4CyclePitch:
        TST.W 22(A0)
        BEQ.W F4VoiceDone
        CLR.L D0
        MOVE.W 26(A0),D0
        MULU #$0002,D0
        CLR.L D1
        MOVEA.L 28(A0),A3
        MOVE.W 0(A3,D0.L),D1
        CLR.L D0
        LEA F4Periods,A3
        ADD.L 18(A0),D1
        ADD.L D7,D1
        SUBI.L #$00000001,D1
        MULU #$0002,D1
        MOVE.W 0(A3,D1.L),D0
        MOVEA.L 0(A0),A3
        LEA F4Command,A2
        MOVE.L 32(A0),24(A2)
        MOVE.W #$000c,28(A2)
        CLR.B 30(A2)
        MOVE.W D0,42(A2)
        MOVE.W 0(A3),44(A2)
        MOVEM.L A0-A3,-(A7)
        bsr.w   F4ApplyCommand
        MOVEM.L (A7)+,A0-A3
        CLR.L D0
        MOVE.W 26(A0),D0
        ADDQ.W #1,D0
        CMP.W 24(A0),D0
        BNE.W F4SavePhase
        CLR.L D0
F4SavePhase:
        MOVE.W D0,26(A0)
F4VoiceDone:
        RTS
F4ApplyCommand:
        LEA F4Command,A1
        JSR F4SelectChannel
        CMPI.W #$0003,28(A1)
        BEQ.W F4ProgramSample
        CMPI.W #$000c,28(A1)
        BEQ.W F4SetPitch
        CMPI.W #$0001,28(A1)
        BEQ.W F4SilenceChannel
        RTS
F4SilenceChannel:
        MOVE.L 24(A1),D0
        MOVE.W D0,DMACON
        MOVE.L #$00000096,D1
F4Settle:
        CLR.W 10(A6)
        DBF D1,F4Settle
        RTS
F4ProgramSample:
        MOVE.L 24(A1),D0
        ORI.W #$8000,D0
        MOVE.L 38(A1),D1
        LSR.L #1,D1
        MOVE.W D1,4(A6)
        MOVE.L 34(A1),(A6)
        MOVE.W D0,DMACON
        RTS
F4SetPitch:
        MOVE.W 44(A1),8(A6)
        MOVE.W 42(A1),6(A6)
        RTS
F4SelectChannel:
        LEA AUD0LCH,A6
        CMPI.L #$00000001,24(A1)
        BEQ.W F4Selected
        LEA AUD1LCH,A6
        CMPI.L #$00000002,24(A1)
        BEQ.W F4Selected
        LEA AUD2LCH,A6
        CMPI.L #$00000004,24(A1)
        BEQ.W F4Selected
        LEA AUD3LCH,A6
F4Selected:
        RTS

        section f4_state,bss
F4Command: ds.b 76
F4Voice0: ds.b 60
F4Voice1: ds.b 60
F4Voice2: ds.b 60
F4Voice3: ds.b 60
        section f4_sample,bss_c
F4Silence: ds.w 1
        section f4_music_tables,data
F4Periods:
        incbin "analysis/generated/musicmix/f4-periods.bin"
