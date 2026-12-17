; Locally extracted compatibility bridges for early replayers. The HUNK
; owns Paula and frame scheduling; each original image is copied freshly
; into Chip RAM and its audited internal operands are relocated in place.
; These are transitional preservation paths, not source decompilations.
        section historical_bridge,code

F1Init:
        jsr     RelocateTrackDirectory
        tst.l   d0
        bne.s   .done
        lea     $320(a4),a0             ; $4e146, already-seeded voice state
        move.l  a0,ActiveTick
.done:
        rts

F3Init:
        jsr     RelocateTrackDirectory
        tst.l   d0
        bne.s   .done
        lea     $2fc(a4),a0             ; $7e36c, raster replay entry
        move.l  a0,ActiveTick
        lea     $222(a4),a0             ; $7e292, reset the loaded player
        jsr     (a0)
.done:
        rts
