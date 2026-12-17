; Mark II (F6), recovered from original $58000-$58104.
; F6ImageData is the exact original block [$58104,$5F8C6), resident in Chip RAM.
; The sample descriptors still contain original absolute pointers; translate
; each to the corresponding byte within F6ImageData without modifying the data.
; Caller owns Paula channels 0-3 and calls F6Tick once at each original raster tick.
        section f6_replay,code
        xdef F6Init,F6Tick,F6Stop
        xref F6ImageData

F6Dma       equ $dff096
F6Aud       equ $dff0a0
F6PatOfs    equ $59146-$58104
F6DescOfs   equ $5ac7c-$58104
F6PeriodOfs equ $5acb4-$58104

F6Init:
        movem.l d0-d7/a0-a4,-(sp)
        clr.w F6Phase
        lea F6ImageData,a4
        bra.s F6Reset

F6Tick:
        movem.l d0-d7/a0-a4,-(sp)
        lea F6ImageData,a4
        movea.l F6Row,a0
        movea.l F6Order,a1
        tst.w F6Phase
        bne.s F6Advance
        move.w #1,F6Phase
        move.w F6Retrigger,F6Dma
        bra.w F6Return

F6Advance:
        clr.w F6Phase
        addq.l #8,a0
        lea -16(a1),a1
        cmpi.w #$ffff,(a0)
        bne.s F6Program
        lea F6PatOfs(a4),a0
        lea 16(a1),a1
        cmpi.w #$ffff,(a1)
        bne.s F6Program
F6Reset:
        movea.l a4,a1
        lea F6PatOfs(a4),a0
F6Program:
        moveq #3,d6
        moveq #0,d5
        moveq #1,d4
        lea F6Aud,a3
F6Channel:
        move.w (a1),d2
        move.w 2(a1),d3
        mulu #$0102,d2
        move.w d2,d0
        adda.w d0,a0
        move.w (a0),d2
        mulu #8,d2
        lea F6DescOfs(a4),a2
        adda.w d2,a2
        move.l (a2),d2
        subi.l #$58104,d2
        add.l a4,d2
        move.l d2,(a3)
        move.w 6(a2),4(a3)
        move.w 2(a0),d2
        add.w d3,d2
        add.w d2,d2
        lea F6PeriodOfs(a4),a2
        move.w 0(a2,d2.w),6(a3)
        move.w 4(a0),8(a3)
        lea 16(a3),a3
        addq.l #4,a1
        tst.w 6(a0)
        bne.s F6KeepDma
        add.w d4,d5
F6KeepDma:
        suba.w d0,a0
        add.w d4,d4
        dbf d6,F6Channel
        move.w #$820f,F6Dma
        move.l a0,F6Row
        move.l a1,F6Order
        move.w d5,F6Retrigger
F6Return:
        movem.l (sp)+,d0-d7/a0-a4
        rts

F6Stop:
        move.w #$000f,F6Dma
        clr.w F6Aud+8
        clr.w F6Aud+$18
        clr.w F6Aud+$28
        clr.w F6Aud+$38
        rts

        section f6_state,bss
F6Row:       ds.l 1
F6Order:     ds.l 1
F6Phase:     ds.w 1
F6Retrigger: ds.w 1
