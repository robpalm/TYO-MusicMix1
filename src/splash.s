; The three bitplanes are placed by AmigaDOS in a Chip RAM HUNK; only
; the Copper list is private writable DMA memory. Never patch the assets.
BuildSplashCopper:
        lea     SplashTemplate(pc),a0
        move.l  a5,a1
        moveq   #CopperBytes/4-1,d0
.copy:
        move.l  (a0)+,(a1)+
        dbra    d0,.copy

        lea     Ptr1-SplashTemplate(a5),a1
        lea     SplashPlanes,a0
        moveq   #2,d0
.ptr:
        move.l  a0,d1
        move.w  d1,6(a1)
        swap    d1
        move.w  d1,2(a1)
        adda.w  #PlaneBytes,a0
        addq.l  #8,a1
        dbra    d0,.ptr

        lea     PaletteMoves-SplashTemplate(a5),a1
        lea     SplashPalette(pc),a0
        moveq   #7,d0
.palette:
        move.w  (a0)+,2(a1)
        addq.l  #4,a1
        dbra    d0,.palette
        rts

SplashTemplate:
        dc.w    $0100,$3200,$0102,$00aa,$0104,$0000
        dc.w    $008e,$2c81,$0090,$2cc1,$0092,$0038,$0094,$00d0
        dc.w    $0108,0,$010a,0          ; explicit zero bitplane row modulo
Ptr1:   dc.w    $00e0,0,$00e2,0
        dc.w    $00e4,0,$00e6,0
        dc.w    $00e8,0,$00ea,0
PaletteMoves:
        dc.w    $0180,0,$0182,0,$0184,0,$0186,0
        dc.w    $0188,0,$018a,0,$018c,0,$018e,0
        dc.l    $fffffffe
CopperBytes equ *-SplashTemplate
SplashPalette:
        incbin  "assets/display/splash-palette-rgb12.bin"
        even

        section splash_media,data_c
PlaneBytes equ 40*256
SplashPlanes:
        incbin  "assets/display/splash-plane-0.bin"
        incbin  "assets/display/splash-plane-1.bin"
        incbin  "assets/display/splash-plane-2.bin"
        ifne    *-SplashPlanes-3*PlaneBytes
        fail    "Wrong splash plane size"
        endc
