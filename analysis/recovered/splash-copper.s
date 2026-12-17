; Recovered boot splash Copper list, raw disk offsets $035c..$03b3.
; Standalone reference only: Refined will relocate the three bitplane pointers.
        org     $35c
COLOR00         equ $180
BPLCON0         equ $100
BPLCON1         equ $102
BPLCON2         equ $104
DIWSTRT         equ $08e
DIWSTOP         equ $090
DDFSTRT         equ $092
DDFSTOP         equ $094
BPL1PTH         equ $0e0
BPL1PTL         equ $0e2
BPL2PTH         equ $0e4
BPL2PTL         equ $0e6
BPL3PTH         equ $0e8
BPL3PTL         equ $0ea

SplashCopper:
        dc.w    BPLCON0,$3200           ; 3 low-resolution bitplanes
        dc.w    BPLCON1,$00aa           ; original fine-delay value
        dc.w    BPLCON2,$0000
        dc.w    DIWSTRT,$2c81,DIWSTOP,$2cc1
        dc.w    DDFSTRT,$0038,DDFSTOP,$00d0
        dc.w    BPL1PTH,$0004,BPL1PTL,$0002
        dc.w    BPL2PTH,$0004,BPL2PTL,$2802
        dc.w    BPL3PTH,$0004,BPL3PTL,$5002
Palette:
        ; Initial words on disk; boot code replaces values from RAM $47800.
        dc.w    COLOR00+0,$001e,COLOR00+2,$000a
        dc.w    COLOR00+4,$0154,COLOR00+6,$00f0
        dc.w    COLOR00+8,$0230,COLOR00+10,$0078
        dc.w    COLOR00+12,$0154,COLOR00+14,$002b
        dc.l    $fffffffe
