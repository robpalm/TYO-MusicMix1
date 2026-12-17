; Open Exec devices in task context; no interrupt vector is replaced.
AllocSignal    equ -330
FreeSignal     equ -336
FindTask       equ -294
OpenDevice     equ -444
CloseDevice    equ -450
DoIO           equ -456
MsgReplyPort   equ 14
MsgLength      equ 18
IOUnit         equ 24
IOCommand      equ 28
IOFlags        equ 30
IOStdLength    equ 36
IOStdData      equ 40
IOStdBytes     equ 48
AudioKey       equ 32
AudioData      equ 34
AudioLength    equ 38
AudioReqBytes  equ 68
ReadMatrix     equ 10
MatrixBytes    equ 13
AudioNowait    equ $40
AudioDMA       equ $000f
AudioINT       equ $0780
AudioADK       equ $00ff
INTENAR        equ $dff01c
INTENA         equ $dff09a
INTREQ         equ $dff09c
ADKCONR        equ $dff010
ADKCON         equ $dff09e
PaulaAudBase   equ $dff0a0

OpenMenuDevices:
        move.l  ExecBase.w,a6
        moveq   #-1,d0
        jsr     AllocSignal(a6)
        tst.l   d0
        bmi.w   .done
        move.b  #1,PortOpen
        lea     MenuPort,a0
        move.b  #4,8(a0)               ; NT_MSGPORT, PA_SIGNAL (flags zero)
        move.b  d0,15(a0)
        lea     20(a0),a1
        lea     4(a1),a2
        move.l  a2,(a1)
        clr.l   4(a1)
        move.l  a1,8(a1)
        suba.l  a1,a1
        jsr     FindTask(a6)
        move.l  d0,MenuPort+16

        lea     KeyboardRequest,a1
        lea     MenuPort,a0
        move.l  a0,MsgReplyPort(a1)
        move.w  #IOStdBytes,MsgLength(a1)
        lea     KeyboardName(pc),a0
        moveq   #0,d0
        moveq   #0,d1
        jsr     OpenDevice(a6)
        tst.l   d0
        bne.s   .audio
        move.b  #1,KeyboardOpen
.audio:
        move.w  DMACONR,d0
        andi.w  #AudioDMA,d0
        bne.s   .done                  ; never trample active legacy DMA
        lea     AudioRequest,a1
        lea     MenuPort,a0
        move.l  a0,MsgReplyPort(a1)
        move.w  #AudioReqBytes,MsgLength(a1)
        move.b  #$80,9(a1)             ; lowest precedence
        move.b  #AudioNowait,IOFlags(a1)
        lea     ChannelMask(pc),a0
        move.l  a0,AudioData(a1)
        move.l  #1,AudioLength(a1)
        lea     AudioName(pc),a0
        moveq   #0,d0
        moveq   #0,d1
        jsr     OpenDevice(a6)
        tst.l   d0
        bne.s   .done
        move.b  #1,AudioOpen
        move.w  INTENAR,d0
        andi.w  #AudioINT,d0
        move.w  d0,SavedAudioINT
        move.w  ADKCONR,d0
        andi.w  #AudioADK,d0
        move.w  d0,SavedAudioADK
        move.w  #AudioINT,INTENA
        move.w  #AudioADK,ADKCON
.done:
        rts

TickMusic:
        move.l  ActiveTick,d0
        beq.s   .idle
        movea.l d0,a0
        jmp     (a0)
.idle:
        rts

; Return d0=-1 to exit, zero otherwise.
PollMenuKeys:
        tst.b   KeyboardOpen
        beq.w   .continue
        lea     KeyboardRequest,a1
        move.w  #ReadMatrix,IOCommand(a1)
        move.l  #MatrixBytes,IOStdLength(a1)
        lea     KeyMatrix,a0
        move.l  a0,IOStdData(a1)
        move.l  ExecBase.w,a6
        jsr     DoIO(a6)
        tst.l   d0
        bne.w   .continue
        btst    #5,KeyMatrix+8          ; Escape, raw $45
        bne.s   .exit
        move.b  KeyMatrix+10,d0         ; F1-F8, raw $50-$57
        move.b  HeldFKeys,d1
        move.b  d0,HeldFKeys
        not.b   d1
        and.b   d1,d0
        tst.b   AudioOpen
        beq.w   .continue
        moveq   #0,d4
        lea     ReplayTable(pc),a4
.scan:
        btst    d4,d0
        beq.s   .next
        tst.l   (a4)
        bne.s   .select
.next:
        addq.l  #8,a4
        addq.w  #1,d4
        cmp.w   #8,d4
        blo.s   .scan
        bra.s   .continue
.select:
        move.l  a4,-(sp)               ; retain the replay entry across DOS I/O
        bsr.s   SilenceMusic
        bsr.w   FreeTrack
        ; DOS/Intuition may need the blitter during a floppy read/requester.
        move.l  GraphicsBase,a6
        jsr     DisownBlitter(a6)
        moveq   #1,d0
        add.w   d4,d0
        bsr.w   LoadTrack
        move.l  d0,-(sp)
        move.l  GraphicsBase,a6
        jsr     OwnBlitter(a6)
        jsr     WaitBlit(a6)
        move.l  (sp)+,d0
        movea.l (sp)+,a4
        tst.l   d0
        bne.w   .continue
        move.l  4(a4),ActiveTick
        movea.l (a4),a0
        jsr     (a0)
.continue:
        moveq   #0,d0
        rts
.exit:
        moveq   #-1,d0
        rts

SilenceMusic:
        clr.l   ActiveTick
        move.w  #AudioDMA,DMACON
        clr.w   PaulaAudBase+$08
        clr.w   PaulaAudBase+$18
        clr.w   PaulaAudBase+$28
        clr.w   PaulaAudBase+$38
        move.w  #AudioINT,INTREQ
        move.w  #AudioINT,INTREQ
        rts

CloseMenuDevices:
        move.l  ExecBase.w,a6
        tst.b   AudioOpen
        beq.s   .keyboard
        bsr.s   SilenceMusic
        move.w  SavedAudioADK,d0
        ori.w   #$8000,d0
        move.w  d0,ADKCON
        lea     AudioRequest,a1
        jsr     CloseDevice(a6)
        move.w  SavedAudioINT,d0
        ori.w   #$8000,d0
        move.w  d0,INTENA
.keyboard:
        tst.b   KeyboardOpen
        beq.s   .port
        lea     KeyboardRequest,a1
        jsr     CloseDevice(a6)
.port:
        tst.b   PortOpen
        beq.s   .done
        moveq   #0,d0
        move.b  MenuPort+15,d0
        jsr     FreeSignal(a6)
.done:
        rts

KeyboardName: dc.b "keyboard.device",0
AudioName:    dc.b "audio.device",0
ChannelMask:  dc.b AudioDMA
        even
ReplayTable:
        dc.l F1Init,0
        dc.l F2Init,F2Tick
        dc.l F3Init,0
        dc.l F4Init,F4Tick
        dc.l F5Init,F5Tick
        dc.l F6Init,F6Tick
        dc.l F7Init,F7Tick
        dc.l StartF8,F8Tick
StartF8:
        jsr     F8ResetVoices
        jmp     F8Init

        section menu_devices,bss
ActiveTick:       ds.l 1
MenuPort:         ds.b 34
KeyboardRequest:  ds.b IOStdBytes
AudioRequest:     ds.b AudioReqBytes
SavedAudioINT:    ds.w 1
SavedAudioADK:    ds.w 1
KeyMatrix:        ds.b MatrixBytes
PortOpen:         ds.b 1
AudioOpen:        ds.b 1
KeyboardOpen:     ds.b 1
HeldFKeys:        ds.b 1
        even
