; Refined rendering of the original logo, animated copper and blitter
; scroller. The only absolute addresses here are chipset registers.
MenuCopperOffset equ 96
MenuCopperSize   equ $107c
MenuPlanesOffset equ MenuCopperOffset+MenuCopperSize
MenuPlaneSize    equ $1f40
MenuLabelBytes   equ $0b18
DisplayChipBytes equ MenuPlanesOffset+2*MenuPlaneSize
MenuWideRows     equ $e30
MenuLabelsPart   equ $101c
MenuWaveCursor   equ $e04

InitMenu:
        move.l  CopperBase,a5
        lea     MenuCopperOffset(a5),a4
        lea     MenuCopperTemplate,a0
        move.l  a4,a1
        move.w  #MenuCopperSize/4-1,d0
.copyList:
        move.l  (a0)+,(a1)+
        dbra    d0,.copyList

        lea     MenuPlanesOffset(a5),a2
        lea     MenuPlaneTemplate,a0
        move.l  a2,a1
        move.w  #2*MenuPlaneSize/4-1,d0
.copyPlanes:
        move.l  (a0)+,(a1)+
        dbra    d0,.copyPlanes

        lea     16(a4),a0
        move.l  a2,d0
        bsr.w   MenuCopperPointer
        lea     24(a4),a0
        lea     MenuPlaneSize(a2),a1
        move.l  a1,d0
        bsr.w   MenuCopperPointer
        lea     MenuWideRows+4(a4),a0
        lea     $16a6(a2),a1
        move.l  a1,d0
        bsr.w   MenuCopperPointer
        lea     MenuWideRows+12(a4),a0
        lea     $35e6(a2),a1
        move.l  a1,d0
        bsr.w   MenuCopperPointer

        lea     MenuLabelsPart+$24(a4),a0
        lea     MenuLabels,a1
        moveq   #2,d1
.labelPointers:
        move.l  a1,d0
        bsr.w   MenuCopperPointer
        adda.w  #MenuLabelBytes,a1
        addq.l  #8,a0
        dbra    d1,.labelPointers

        lea     OriginalScrollText,a0
        move.l  a0,ScrollTextCursor
        move.w  #1,ScrollCharTick
        clr.w   WavePhase
        bsr.w   InsertScrollGlyph
        lea     MenuWaveCursor(a4),a0
        lea     MenuWaveTable,a1
        move.w  #145,d7
.initialWave:
        bsr.w   WriteWaveRow           ; initial fill uses the first sine value
        suba.w  #24,a0
        dbra    d7,.initialWave
        rts

MenuCopperPointer:
        move.w  d0,6(a0)
        swap    d0
        move.w  d0,2(a0)
        rts

; Start after PAL line 275, as the disk's player does. On a shorter
; field fall through at wrap rather than waiting for a nonexistent line.
WaitMenuTick:
.high:
        btst    #0,VPOSR+1
        bne.s   .high
.low:
        btst    #0,VPOSR+1
        beq.s   .low
.target:
        cmp.b   #20,VHPOSR
        bhs.s   .ready
        btst    #0,VPOSR+1
        bne.s   .target
.ready:
        rts

TickMenu:
        move.l  CopperBase,a5
        lea     MenuCopperOffset+MenuWaveCursor(a5),a0
        move.w  #145,d7
.shiftWave:
        suba.w  #24,a0
        move.w  2(a0),26(a0)
        move.w  6(a0),30(a0)
        move.w  10(a0),34(a0)
        dbra    d7,.shiftWave
        lea     MenuWaveTable,a1
        adda.w  WavePhase,a1
        bsr.w   WriteWaveRow
        addq.w  #1,WavePhase
        cmp.w   #100,WavePhase
        blo.s   .waveReady
        clr.w   WavePhase
.waveReady:
        move.l  GraphicsBase,a6
        move.w  #$c9f0,BLTCON0
        clr.w   BLTCON1
        move.l  #$ffffffff,BLTAFWM
        clr.w   BLTAMOD
        clr.w   BLTDMOD
        lea     MenuPlanesOffset+$1700(a5),a0
        bsr.s   ShiftPlane
        lea     MenuPlanesOffset+$3640(a5),a0
        bsr.s   ShiftPlane
        addq.w  #1,ScrollCharTick
        cmp.w   #8,ScrollCharTick
        blo.s   .done
        clr.w   ScrollCharTick
        bsr.s   InsertScrollGlyph
.done:
        rts

ShiftPlane:
        move.l  a0,BLTAPTH
        subq.l  #2,a0
        move.l  a0,BLTDPTH
        move.w  #$0719,BLTSIZE
        jmp     WaitBlit(a6)

WriteWaveRow:
        moveq   #0,d1
        move.b  (a1),d1
        lsr.w   #1,d1
        move.w  d1,d0
        andi.w  #15,d1
        mulu    #17,d1
        move.w  d1,2(a0)
        lsr.w   #1,d0
        andi.w  #$18,d0
        ; Keep the fetch window on the 8-CCK low-resolution word grid.
        ; The original $32/$3a pair produces traveling seams at coarse
        ; scroll transitions in Copperline; $30/$38 keeps the same wave.
        addi.w  #$30,d0
        move.w  d0,6(a0)
        addi.w  #$98,d0
        move.w  d0,10(a0)
        rts

InsertScrollGlyph:
        move.l  ScrollTextCursor,a0
        moveq   #0,d0
        move.b  (a0)+,d0
        cmp.b   #$ff,(a0)
        bne.s   .notEnd
        lea     OriginalScrollText,a0
.notEnd:
        move.l  a0,ScrollTextCursor
        subi.w  #$20,d0
        divu    #10,d0
        move.w  d0,d1
        mulu    #$460,d1
        swap    d0
        lsl.w   #2,d0
        lea     MenuFont,a0
        adda.l  d1,a0
        adda.w  d0,a0
        lea     MenuPlanesOffset+$172e(a5),a1
        bsr.s   CopyGlyphPlane
        adda.w  #$1a40,a0
        lea     MenuPlanesOffset+$366e(a5),a1
CopyGlyphPlane:
        move.l  a0,a2
        moveq   #27,d1
.row:
        move.l  (a2),(a1)
        adda.w  #40,a2
        adda.w  #48,a1
        dbra    d1,.row
        rts

        section menu_static,data
MenuCopperTemplate:
        incbin  "assets/display/menu-copper-template.bin"
MenuPlaneTemplate:
        incbin  "assets/display/menu-logo-and-scroll-planes.bin"
MenuWaveTable:
        incbin  "assets/display/menu-wave-table.bin"
MenuFont:
        incbin  "assets/display/menu-font-planes.bin"
OriginalScrollText:
        incbin  "build/scrolltext.bin"  ; prepared from assets/scrolltext.txt
        even

        section menu_media,data_c
MenuLabels:
        incbin  "assets/display/menu-labels-plane-0.bin"
        incbin  "assets/display/menu-labels-plane-1.bin"
        incbin  "assets/display/menu-labels-plane-2.bin"

        section menu_state,bss
ScrollTextCursor: ds.l 1
ScrollCharTick:   ds.w 1
WavePhase:        ds.w 1
