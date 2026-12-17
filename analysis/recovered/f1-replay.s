; F1 Tristar 1: original replay and sequence data with an audited relocation map.
; Unsliced score bytes are not translated/interpreted as instructions.
; Caller owns Paula, starts one F1Tick per PAL raster frame, and stops before freeing memory.
; This track does not program CIA-B Timer B through its selected entry points.
        section f1_dispatch,code
        xdef F1Init,F1Tick,F1Stop
F1Init:
        ; The disk loads pre-seeded voice state; its selected path never calls
        ; the neighboring alternate initializer. Restore the loaded state.
        movem.l d0/a0-a1,-(sp)
        move.w #$000f,$dff096
        lea F1VoiceSeeds,a0
        lea F1Image+$124,a1
        moveq #59,d0
.reset: move.l (a0)+,(a1)+
        dbf d0,.reset
        movem.l (sp)+,d0/a0-a1
        rts
F1Tick:
        jmp F1OriginalTick
F1Stop:
        move.w #$000f,$dff096
        clr.w $dff0a8
        clr.w $dff0b8
        clr.w $dff0c8
        clr.w $dff0d8
        rts
        section f1_image,data_c
F1Image:
        incbin "analysis/generated/musicmix/f1-port/player.bin",$0,$26
        dc.l F1Image+$d8 ; $4de4c → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2a,$2
        dc.l F1Image+$96 ; $4de52 → $4debc
        incbin "analysis/generated/musicmix/f1-port/player.bin",$30,$ca
        dc.l F1Samples+$cb6b ; $4df20 → $3dc3b
        incbin "analysis/generated/musicmix/f1-port/player.bin",$fe,$26
        dc.l F1Image+$ba4 ; $4df4a → $4e9ca
        incbin "analysis/generated/musicmix/f1-port/player.bin",$128,$2
        dc.l F1Image+$882 ; $4df50 → $4e6a8
        dc.l F1Image+$60c ; $4df54 → $4e432
        dc.l F1Image+$654 ; $4df58 → $4e47a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$136,$2a
        dc.l F1Image+$ba4 ; $4df86 → $4e9ca
        incbin "analysis/generated/musicmix/f1-port/player.bin",$164,$2
        dc.l F1Image+$882 ; $4df8c → $4e6a8
        dc.l F1Image+$67c ; $4df90 → $4e4a2
        dc.l F1Image+$6e4 ; $4df94 → $4e50a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$172,$2a
        dc.l F1Image+$ba4 ; $4dfc2 → $4e9ca
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1a0,$2
        dc.l F1Image+$882 ; $4dfc8 → $4e6a8
        dc.l F1Image+$70c ; $4dfcc → $4e532
        dc.l F1Image+$75c ; $4dfd0 → $4e582
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1ae,$2a
        dc.l F1Image+$ba4 ; $4dffe → $4e9ca
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1dc,$2
        dc.l F1Image+$882 ; $4e004 → $4e6a8
        dc.l F1Image+$7ac ; $4e008 → $4e5d2
        dc.l F1Image+$814 ; $4e00c → $4e63a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1ea,$5c
F1OriginalInit:
        incbin "analysis/generated/musicmix/f1-port/player.bin",$246,$2
        dc.l F1Image+$124 ; $4e06e → $4df4a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$24c,$2
        dc.l F1Image+$60c ; $4e074 → $4e432
        incbin "analysis/generated/musicmix/f1-port/player.bin",$252,$4
        dc.l F1Image+$654 ; $4e07c → $4e47a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$25a,$24
        dc.l F1Image+$160 ; $4e0a4 → $4df86
        incbin "analysis/generated/musicmix/f1-port/player.bin",$282,$2
        dc.l F1Image+$67c ; $4e0aa → $4e4a2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$288,$4
        dc.l F1Image+$6e4 ; $4e0b2 → $4e50a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$290,$24
        dc.l F1Image+$19c ; $4e0da → $4dfc2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2b8,$2
        dc.l F1Image+$70c ; $4e0e0 → $4e532
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2be,$4
        dc.l F1Image+$75c ; $4e0e8 → $4e582
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2c6,$24
        dc.l F1Image+$1d8 ; $4e110 → $4dffe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2ee,$2
        dc.l F1Image+$7ac ; $4e116 → $4e5d2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2f4,$4
        dc.l F1Image+$814 ; $4e11e → $4e63a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$2fc,$24
F1OriginalTick:
        incbin "analysis/generated/musicmix/f1-port/player.bin",$320,$12
        dc.l F1Image+$d4 ; $4e158 → $4defa
        incbin "analysis/generated/musicmix/f1-port/player.bin",$336,$e
        dc.l F1Image+$d4 ; $4e16a → $4defa
        incbin "analysis/generated/musicmix/f1-port/player.bin",$348,$e
        dc.l F1Image+$d4 ; $4e17c → $4defa
        incbin "analysis/generated/musicmix/f1-port/player.bin",$35a,$e
        dc.l F1Image+$d4 ; $4e18e → $4defa
        incbin "analysis/generated/musicmix/f1-port/player.bin",$36c,$8
        dc.l F1Image+$124 ; $4e19a → $4df4a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$378,$c
        dc.l F1Image+$160 ; $4e1aa → $4df86
        incbin "analysis/generated/musicmix/f1-port/player.bin",$388,$c
        dc.l F1Image+$19c ; $4e1ba → $4dfc2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$398,$c
        dc.l F1Image+$1d8 ; $4e1ca → $4dffe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$3a8,$9e
        dc.l F1Image+$d8 ; $4e26c → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$44a,$1e
        dc.l F1Image+$d8 ; $4e28e → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$46c,$4e
        dc.l F1Image+$d8 ; $4e2e0 → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$4be,$22
        dc.l F1Image+$d8 ; $4e306 → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$4e4,$2a
        dc.l F1Image+$214 ; $4e334 → $4e03a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$512,$16
        dc.l F1Image+$d8 ; $4e34e → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$52c,$80
        dc.l F1Image+$214 ; $4e3d2 → $4e03a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$5b0,$1a
        dc.l F1Image+$d8 ; $4e3f0 → $4defe
        incbin "analysis/generated/musicmix/f1-port/player.bin",$5ce,$3e
        dc.l F1Image+$878 ; $4e432 → $4e69e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$610,$4
        dc.l F1Image+$886 ; $4e43a → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$618,$4
        dc.l F1Image+$886 ; $4e442 → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$620,$4
        dc.l F1Image+$886 ; $4e44a → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$628,$4
        dc.l F1Image+$886 ; $4e452 → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$630,$4
        dc.l F1Image+$886 ; $4e45a → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$638,$4
        dc.l F1Image+$886 ; $4e462 → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$640,$4
        dc.l F1Image+$886 ; $4e46a → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$648,$4
        dc.l F1Image+$886 ; $4e472 → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$650,$4
        dc.l F1Image+$886 ; $4e47a → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$658,$4
        dc.l F1Image+$886 ; $4e482 → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$660,$4
        dc.l F1Image+$886 ; $4e48a → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$668,$4
        dc.l F1Image+$886 ; $4e492 → $4e6ac
        incbin "analysis/generated/musicmix/f1-port/player.bin",$670,$c
        dc.l F1Image+$878 ; $4e4a2 → $4e69e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$680,$4
        dc.l F1Image+$85c ; $4e4aa → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$688,$4
        dc.l F1Image+$85c ; $4e4b2 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$690,$4
        dc.l F1Image+$85c ; $4e4ba → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$698,$4
        dc.l F1Image+$85c ; $4e4c2 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6a0,$4
        dc.l F1Image+$8b0 ; $4e4ca → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6a8,$4
        dc.l F1Image+$8b0 ; $4e4d2 → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6b0,$4
        dc.l F1Image+$8b0 ; $4e4da → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6b8,$4
        dc.l F1Image+$8fe ; $4e4e2 → $4e724
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6c0,$4
        dc.l F1Image+$8b0 ; $4e4ea → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6c8,$4
        dc.l F1Image+$8b0 ; $4e4f2 → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6d0,$4
        dc.l F1Image+$8b0 ; $4e4fa → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6d8,$4
        dc.l F1Image+$8fe ; $4e502 → $4e724
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6e0,$4
        dc.l F1Image+$8b0 ; $4e50a → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6e8,$4
        dc.l F1Image+$8b0 ; $4e512 → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6f0,$4
        dc.l F1Image+$8b0 ; $4e51a → $4e6d6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$6f8,$4
        dc.l F1Image+$8fe ; $4e522 → $4e724
        incbin "analysis/generated/musicmix/f1-port/player.bin",$700,$c
        dc.l F1Image+$878 ; $4e532 → $4e69e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$710,$4
        dc.l F1Image+$85c ; $4e53a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$718,$4
        dc.l F1Image+$85c ; $4e542 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$720,$4
        dc.l F1Image+$85c ; $4e54a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$728,$4
        dc.l F1Image+$85c ; $4e552 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$730,$4
        dc.l F1Image+$85c ; $4e55a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$738,$4
        dc.l F1Image+$85c ; $4e562 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$740,$4
        dc.l F1Image+$85c ; $4e56a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$748,$4
        dc.l F1Image+$85c ; $4e572 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$750,$4
        dc.l F1Image+$948 ; $4e57a → $4e76e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$758,$4
        dc.l F1Image+$948 ; $4e582 → $4e76e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$760,$4
        dc.l F1Image+$948 ; $4e58a → $4e76e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$768,$4
        dc.l F1Image+$948 ; $4e592 → $4e76e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$770,$4
        dc.l F1Image+$948 ; $4e59a → $4e76e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$778,$4
        dc.l F1Image+$86a ; $4e5a2 → $4e690
        incbin "analysis/generated/musicmix/f1-port/player.bin",$780,$4
        dc.l F1Image+$a98 ; $4e5aa → $4e8be
        incbin "analysis/generated/musicmix/f1-port/player.bin",$788,$4
        dc.l F1Image+$afa ; $4e5b2 → $4e920
        incbin "analysis/generated/musicmix/f1-port/player.bin",$790,$4
        dc.l F1Image+$972 ; $4e5ba → $4e798
        incbin "analysis/generated/musicmix/f1-port/player.bin",$798,$4
        dc.l F1Image+$a36 ; $4e5c2 → $4e85c
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7a0,$c
        dc.l F1Image+$878 ; $4e5d2 → $4e69e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7b0,$4
        dc.l F1Image+$85c ; $4e5da → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7b8,$4
        dc.l F1Image+$85c ; $4e5e2 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7c0,$4
        dc.l F1Image+$85c ; $4e5ea → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7c8,$4
        dc.l F1Image+$85c ; $4e5f2 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7d0,$4
        dc.l F1Image+$85c ; $4e5fa → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7d8,$4
        dc.l F1Image+$85c ; $4e602 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7e0,$4
        dc.l F1Image+$85c ; $4e60a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7e8,$4
        dc.l F1Image+$85c ; $4e612 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7f0,$4
        dc.l F1Image+$85c ; $4e61a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$7f8,$4
        dc.l F1Image+$85c ; $4e622 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$800,$4
        dc.l F1Image+$85c ; $4e62a → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$808,$4
        dc.l F1Image+$85c ; $4e632 → $4e682
        incbin "analysis/generated/musicmix/f1-port/player.bin",$810,$4
        dc.l F1Image+$972 ; $4e63a → $4e798
        incbin "analysis/generated/musicmix/f1-port/player.bin",$818,$4
        dc.l F1Image+$9d4 ; $4e642 → $4e7fa
        incbin "analysis/generated/musicmix/f1-port/player.bin",$820,$4
        dc.l F1Image+$a98 ; $4e64a → $4e8be
        incbin "analysis/generated/musicmix/f1-port/player.bin",$828,$4
        dc.l F1Image+$afa ; $4e652 → $4e920
        incbin "analysis/generated/musicmix/f1-port/player.bin",$830,$4
        dc.l F1Image+$a98 ; $4e65a → $4e8be
        incbin "analysis/generated/musicmix/f1-port/player.bin",$838,$4
        dc.l F1Image+$afa ; $4e662 → $4e920
        incbin "analysis/generated/musicmix/f1-port/player.bin",$840,$4
        dc.l F1Image+$972 ; $4e66a → $4e798
        incbin "analysis/generated/musicmix/f1-port/player.bin",$848,$4
        dc.l F1Image+$9d4 ; $4e672 → $4e7fa
        incbin "analysis/generated/musicmix/f1-port/player.bin",$850,$e
        dc.l F1Image+$b8c ; $4e684 → $4e9b2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$862,$a
        dc.l F1Image+$b8c ; $4e692 → $4e9b2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$870,$a
        dc.l F1Image+$ba4 ; $4e6a0 → $4e9ca
        incbin "analysis/generated/musicmix/f1-port/player.bin",$87e,$a
        dc.l F1Image+$b5c ; $4e6ae → $4e982
        incbin "analysis/generated/musicmix/f1-port/player.bin",$88c,$26
        dc.l F1Image+$b74 ; $4e6d8 → $4e99a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8b6,$6
        dc.l F1Image+$b8c ; $4e6e2 → $4e9b2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8c0,$6
        dc.l F1Image+$b80 ; $4e6ec → $4e9a6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8ca,$6
        dc.l F1Image+$b8c ; $4e6f6 → $4e9b2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8d4,$6
        dc.l F1Image+$b74 ; $4e700 → $4e99a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8de,$a
        dc.l F1Image+$b80 ; $4e70e → $4e9a6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8ec,$6
        dc.l F1Image+$b8c ; $4e718 → $4e9b2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$8f6,$a
        dc.l F1Image+$b74 ; $4e726 → $4e99a
        incbin "analysis/generated/musicmix/f1-port/player.bin",$904,$6
        dc.l F1Image+$b8c ; $4e730 → $4e9b2
        incbin "analysis/generated/musicmix/f1-port/player.bin",$90e,$6
        dc.l F1Image+$b80 ; $4e73a → $4e9a6
        incbin "analysis/generated/musicmix/f1-port/player.bin",$918,$32
        dc.l F1Image+$b68 ; $4e770 → $4e98e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$94e,$26
        dc.l F1Image+$b68 ; $4e79a → $4e98e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$978,$5e
        dc.l F1Image+$b68 ; $4e7fc → $4e98e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$9da,$5e
        dc.l F1Image+$b68 ; $4e85e → $4e98e
        incbin "analysis/generated/musicmix/f1-port/player.bin",$a3c,$5e
        dc.l F1Image+$b98 ; $4e8c0 → $4e9be
        incbin "analysis/generated/musicmix/f1-port/player.bin",$a9e,$5e
        dc.l F1Image+$b98 ; $4e922 → $4e9be
        incbin "analysis/generated/musicmix/f1-port/player.bin",$b00,$62
        dc.l F1Samples-4 ; first sample starts four bytes before the disk read
        incbin "analysis/generated/musicmix/f1-port/player.bin",$b66,$8
        dc.l F1Samples+$4682 ; $4e994 → $35752
        incbin "analysis/generated/musicmix/f1-port/player.bin",$b72,$8
        dc.l F1Samples+$63b8 ; $4e9a0 → $37488
        incbin "analysis/generated/musicmix/f1-port/player.bin",$b7e,$8
        dc.l F1Samples+$7618 ; $4e9ac → $386e8
        incbin "analysis/generated/musicmix/f1-port/player.bin",$b8a,$8
        dc.l F1Samples+$9b5c ; $4e9b8 → $3ac2c
        incbin "analysis/generated/musicmix/f1-port/player.bin",$b96,$8
        dc.l F1Samples+$abcb ; $4e9c4 → $3bc9b
        incbin "analysis/generated/musicmix/f1-port/player.bin",$ba2,$36
        dc.l F1Samples-4 ; duplicate descriptor
        incbin "analysis/generated/musicmix/f1-port/player.bin",$bdc,$8
        dc.l F1Samples+$4682 ; $4ea0a → $35752
        incbin "analysis/generated/musicmix/f1-port/player.bin",$be8,$8
        dc.l F1Samples+$63b8 ; $4ea16 → $37488
        incbin "analysis/generated/musicmix/f1-port/player.bin",$bf4,$8
        dc.l F1Samples+$7618 ; $4ea22 → $386e8
        incbin "analysis/generated/musicmix/f1-port/player.bin",$c00,$8
        dc.l F1Samples+$9b5c ; $4ea2e → $3ac2c
        incbin "analysis/generated/musicmix/f1-port/player.bin",$c0c,$8
        dc.l F1Samples+$abcb ; $4ea3a → $3bc9b
        incbin "analysis/generated/musicmix/f1-port/player.bin",$c18,$8
        dc.l F1Samples+$cb6b ; $4ea46 → $3dc3b
        incbin "analysis/generated/musicmix/f1-port/player.bin",$c24,$2
        even
        dc.l 0 ; cleared original RAM preceding the first disk read
F1Samples:
        incbin "analysis/generated/musicmix/f1-load1.bin"

        section f1_seeds,data
F1VoiceSeeds:
        dc.l F1Image+$ba4
        incbin "analysis/generated/musicmix/f1-port/player.bin",$128,$2
        dc.l F1Image+$882
        dc.l F1Image+$60c
        dc.l F1Image+$654
        incbin "analysis/generated/musicmix/f1-port/player.bin",$136,$2a
        dc.l F1Image+$ba4
        incbin "analysis/generated/musicmix/f1-port/player.bin",$164,$2
        dc.l F1Image+$882
        dc.l F1Image+$67c
        dc.l F1Image+$6e4
        incbin "analysis/generated/musicmix/f1-port/player.bin",$172,$2a
        dc.l F1Image+$ba4
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1a0,$2
        dc.l F1Image+$882
        dc.l F1Image+$70c
        dc.l F1Image+$75c
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1ae,$2a
        dc.l F1Image+$ba4
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1dc,$2
        dc.l F1Image+$882
        dc.l F1Image+$7ac
        dc.l F1Image+$814
        incbin "analysis/generated/musicmix/f1-port/player.bin",$1ea,$2a
