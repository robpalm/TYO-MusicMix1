; The Champs (Phalanx II), F3 original player with explicit HUNK relocations.
; Disk menu calls $7e292 and $7e36c, never the standalone CIA/vector installer
; at $7e000. Caller owns Paula and schedules one tick per PAL raster frame.
; The image ends at $7f400 (short-read reference); memory-snapshot tail omitted.
        section f3_dispatch,code
        xdef F3Init,F3Tick,F3Stop
        xref F3Samples
F3Init:
        movem.l d0-d7/a0-a6,-(sp)
        bsr.w F3Stop
        jsr F3OriginalInit
        movem.l (sp)+,d0-d7/a0-a6
        rts
F3Tick:
        jmp F3OriginalTick
F3Stop:
        move.w #$000f,$dff096
        clr.w $dff0a8
        clr.w $dff0b8
        clr.w $dff0c8
        clr.w $dff0d8
        rts
        section f3_image,data_c
F3Image:
        incbin "analysis/generated/musicmix/f3-player.bin",$0,$2
        dc.l F3Image+$b4 ; $7e072 to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$6,$2
        dc.l F3Image+$72 ; $7e078 to $7e0e2
        incbin "analysis/generated/musicmix/f3-player.bin",$c,$ca
        dc.l F3Samples+$9fb2 ; $7e146 to $79fb2
        incbin "analysis/generated/musicmix/f3-player.bin",$da,$26
        dc.l F3Image+$8e8 ; $7e170 to $7e958
        incbin "analysis/generated/musicmix/f3-player.bin",$104,$2
        dc.l F3Image+$966 ; $7e176 to $7e9d6
        dc.l F3Image+$648 ; $7e17a to $7e6b8
        dc.l F3Image+$668 ; $7e17e to $7e6d8
        incbin "analysis/generated/musicmix/f3-player.bin",$112,$2a
        dc.l F3Image+$8f4 ; $7e1ac to $7e964
        incbin "analysis/generated/musicmix/f3-player.bin",$140,$2
        dc.l F3Image+$9ca ; $7e1b2 to $7ea3a
        dc.l F3Image+$7d8 ; $7e1b6 to $7e848
        dc.l F3Image+$7d8 ; $7e1ba to $7e848
        incbin "analysis/generated/musicmix/f3-player.bin",$14e,$2a
        dc.l F3Image+$930 ; $7e1e8 to $7e9a0
        incbin "analysis/generated/musicmix/f3-player.bin",$17c,$2
        dc.l F3Image+$a60 ; $7e1ee to $7ead0
        dc.l F3Image+$810 ; $7e1f2 to $7e880
        dc.l F3Image+$818 ; $7e1f6 to $7e888
        incbin "analysis/generated/musicmix/f3-player.bin",$18a,$a
        dc.l F3Image+$a5a ; $7e204 to $7eaca
        incbin "analysis/generated/musicmix/f3-player.bin",$198,$1c
        dc.l F3Image+$900 ; $7e224 to $7e970
        incbin "analysis/generated/musicmix/f3-player.bin",$1b8,$2
        dc.l F3Image+$a0e ; $7e22a to $7ea7e
        dc.l F3Image+$868 ; $7e22e to $7e8d8
        dc.l F3Image+$870 ; $7e232 to $7e8e0
        incbin "analysis/generated/musicmix/f3-player.bin",$1c6,$a
        dc.l F3Image+$fea ; $7e240 to $7f05a
        incbin "analysis/generated/musicmix/f3-player.bin",$1d4,$4e
F3OriginalInit:
        incbin "analysis/generated/musicmix/f3-player.bin",$222,$2
        dc.l F3Image+$100 ; $7e294 to $7e170
        incbin "analysis/generated/musicmix/f3-player.bin",$228,$2
        dc.l F3Image+$5e8 ; $7e29a to $7e658
        incbin "analysis/generated/musicmix/f3-player.bin",$22e,$4
        dc.l F3Image+$668 ; $7e2a2 to $7e6d8
        incbin "analysis/generated/musicmix/f3-player.bin",$236,$24
        dc.l F3Image+$13c ; $7e2ca to $7e1ac
        incbin "analysis/generated/musicmix/f3-player.bin",$25e,$2
        dc.l F3Image+$7d0 ; $7e2d0 to $7e840
        incbin "analysis/generated/musicmix/f3-player.bin",$264,$4
        dc.l F3Image+$7d8 ; $7e2d8 to $7e848
        incbin "analysis/generated/musicmix/f3-player.bin",$26c,$24
        dc.l F3Image+$178 ; $7e300 to $7e1e8
        incbin "analysis/generated/musicmix/f3-player.bin",$294,$2
        dc.l F3Image+$800 ; $7e306 to $7e870
        incbin "analysis/generated/musicmix/f3-player.bin",$29a,$4
        dc.l F3Image+$818 ; $7e30e to $7e888
        incbin "analysis/generated/musicmix/f3-player.bin",$2a2,$24
        dc.l F3Image+$1b4 ; $7e336 to $7e224
        incbin "analysis/generated/musicmix/f3-player.bin",$2ca,$2
        dc.l F3Image+$860 ; $7e33c to $7e8d0
        incbin "analysis/generated/musicmix/f3-player.bin",$2d0,$4
        dc.l F3Image+$870 ; $7e344 to $7e8e0
        incbin "analysis/generated/musicmix/f3-player.bin",$2d8,$24
F3OriginalTick:
        incbin "analysis/generated/musicmix/f3-player.bin",$2fc,$12
        dc.l F3Image+$b0 ; $7e37e to $7e120
        incbin "analysis/generated/musicmix/f3-player.bin",$312,$e
        dc.l F3Image+$b0 ; $7e390 to $7e120
        incbin "analysis/generated/musicmix/f3-player.bin",$324,$e
        dc.l F3Image+$b0 ; $7e3a2 to $7e120
        incbin "analysis/generated/musicmix/f3-player.bin",$336,$e
        dc.l F3Image+$b0 ; $7e3b4 to $7e120
        incbin "analysis/generated/musicmix/f3-player.bin",$348,$8
        dc.l F3Image+$100 ; $7e3c0 to $7e170
        incbin "analysis/generated/musicmix/f3-player.bin",$354,$c
        dc.l F3Image+$13c ; $7e3d0 to $7e1ac
        incbin "analysis/generated/musicmix/f3-player.bin",$364,$c
        dc.l F3Image+$178 ; $7e3e0 to $7e1e8
        incbin "analysis/generated/musicmix/f3-player.bin",$374,$c
        dc.l F3Image+$1b4 ; $7e3f0 to $7e224
        incbin "analysis/generated/musicmix/f3-player.bin",$384,$9e
        dc.l F3Image+$b4 ; $7e492 to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$426,$1e
        dc.l F3Image+$b4 ; $7e4b4 to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$448,$4e
        dc.l F3Image+$b4 ; $7e506 to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$49a,$22
        dc.l F3Image+$b4 ; $7e52c to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$4c0,$2a
        dc.l F3Image+$1f0 ; $7e55a to $7e260
        incbin "analysis/generated/musicmix/f3-player.bin",$4ee,$16
        dc.l F3Image+$b4 ; $7e574 to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$508,$80
        dc.l F3Image+$1f0 ; $7e5f8 to $7e260
        incbin "analysis/generated/musicmix/f3-player.bin",$58c,$1a
        dc.l F3Image+$b4 ; $7e616 to $7e124
        incbin "analysis/generated/musicmix/f3-player.bin",$5aa,$3e
        dc.l F3Image+$93c ; $7e658 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$5ec,$4
        dc.l F3Image+$93c ; $7e660 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$5f4,$4
        dc.l F3Image+$93c ; $7e668 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$5fc,$4
        dc.l F3Image+$93c ; $7e670 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$604,$4
        dc.l F3Image+$93c ; $7e678 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$60c,$4
        dc.l F3Image+$93c ; $7e680 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$614,$4
        dc.l F3Image+$93c ; $7e688 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$61c,$4
        dc.l F3Image+$93c ; $7e690 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$624,$4
        dc.l F3Image+$93c ; $7e698 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$62c,$4
        dc.l F3Image+$93c ; $7e6a0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$634,$4
        dc.l F3Image+$93c ; $7e6a8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$63c,$4
        dc.l F3Image+$93c ; $7e6b0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$644,$4
        dc.l F3Image+$93c ; $7e6b8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$64c,$4
        dc.l F3Image+$93c ; $7e6c0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$654,$4
        dc.l F3Image+$93c ; $7e6c8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$65c,$4
        dc.l F3Image+$93c ; $7e6d0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$664,$4
        dc.l F3Image+$93c ; $7e6d8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$66c,$4
        dc.l F3Image+$93c ; $7e6e0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$674,$4
        dc.l F3Image+$93c ; $7e6e8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$67c,$4
        dc.l F3Image+$93c ; $7e6f0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$684,$4
        dc.l F3Image+$93c ; $7e6f8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$68c,$4
        dc.l F3Image+$93c ; $7e700 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$694,$4
        dc.l F3Image+$93c ; $7e708 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$69c,$4
        dc.l F3Image+$93c ; $7e710 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6a4,$4
        dc.l F3Image+$93c ; $7e718 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6ac,$4
        dc.l F3Image+$93c ; $7e720 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6b4,$4
        dc.l F3Image+$93c ; $7e728 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6bc,$4
        dc.l F3Image+$93c ; $7e730 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6c4,$4
        dc.l F3Image+$93c ; $7e738 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6cc,$4
        dc.l F3Image+$93c ; $7e740 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6d4,$4
        dc.l F3Image+$93c ; $7e748 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6dc,$4
        dc.l F3Image+$93c ; $7e750 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6e4,$4
        dc.l F3Image+$93c ; $7e758 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6ec,$4
        dc.l F3Image+$93c ; $7e760 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6f4,$4
        dc.l F3Image+$93c ; $7e768 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$6fc,$4
        dc.l F3Image+$93c ; $7e770 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$704,$4
        dc.l F3Image+$93c ; $7e778 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$70c,$4
        dc.l F3Image+$93c ; $7e780 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$714,$4
        dc.l F3Image+$93c ; $7e788 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$71c,$4
        dc.l F3Image+$93c ; $7e790 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$724,$4
        dc.l F3Image+$93c ; $7e798 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$72c,$4
        dc.l F3Image+$93c ; $7e7a0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$734,$4
        dc.l F3Image+$93c ; $7e7a8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$73c,$4
        dc.l F3Image+$93c ; $7e7b0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$744,$4
        dc.l F3Image+$93c ; $7e7b8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$74c,$4
        dc.l F3Image+$93c ; $7e7c0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$754,$4
        dc.l F3Image+$93c ; $7e7c8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$75c,$4
        dc.l F3Image+$93c ; $7e7d0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$764,$4
        dc.l F3Image+$93c ; $7e7d8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$76c,$4
        dc.l F3Image+$93c ; $7e7e0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$774,$4
        dc.l F3Image+$93c ; $7e7e8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$77c,$4
        dc.l F3Image+$93c ; $7e7f0 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$784,$4
        dc.l F3Image+$93c ; $7e7f8 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$78c,$4
        dc.l F3Image+$93c ; $7e800 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$794,$4
        dc.l F3Image+$93c ; $7e808 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$79c,$4
        dc.l F3Image+$93c ; $7e810 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$7a4,$4
        dc.l F3Image+$93c ; $7e818 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$7ac,$4
        dc.l F3Image+$93c ; $7e820 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$7b4,$4
        dc.l F3Image+$93c ; $7e828 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$7bc,$4
        dc.l F3Image+$93c ; $7e830 to $7e9ac
        incbin "analysis/generated/musicmix/f3-player.bin",$7c4,$c
        dc.l F3Image+$96e ; $7e840 to $7e9de
        incbin "analysis/generated/musicmix/f3-player.bin",$7d4,$4
        dc.l F3Image+$99a ; $7e848 to $7ea0a
        incbin "analysis/generated/musicmix/f3-player.bin",$7dc,$4
        dc.l F3Image+$99a ; $7e850 to $7ea0a
        incbin "analysis/generated/musicmix/f3-player.bin",$7e4,$4
        dc.l F3Image+$99a ; $7e858 to $7ea0a
        incbin "analysis/generated/musicmix/f3-player.bin",$7ec,$4
        dc.l F3Image+$9ce ; $7e860 to $7ea3e
        incbin "analysis/generated/musicmix/f3-player.bin",$7f4,$c
        dc.l F3Image+$a0a ; $7e870 to $7ea7a
        incbin "analysis/generated/musicmix/f3-player.bin",$804,$4
        dc.l F3Image+$a12 ; $7e878 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$80c,$4
        dc.l F3Image+$a12 ; $7e880 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$814,$4
        dc.l F3Image+$a12 ; $7e888 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$81c,$4
        dc.l F3Image+$a12 ; $7e890 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$824,$4
        dc.l F3Image+$a12 ; $7e898 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$82c,$4
        dc.l F3Image+$bd6 ; $7e8a0 to $7ec46
        incbin "analysis/generated/musicmix/f3-player.bin",$834,$4
        dc.l F3Image+$a12 ; $7e8a8 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$83c,$4
        dc.l F3Image+$a12 ; $7e8b0 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$844,$4
        dc.l F3Image+$a12 ; $7e8b8 to $7ea82
        incbin "analysis/generated/musicmix/f3-player.bin",$84c,$4
        dc.l F3Image+$10a6 ; $7e8c0 to $7f116
        incbin "analysis/generated/musicmix/f3-player.bin",$854,$c
        dc.l F3Image+$a0a ; $7e8d0 to $7ea7a
        incbin "analysis/generated/musicmix/f3-player.bin",$864,$4
        dc.l F3Image+$a0a ; $7e8d8 to $7ea7a
        incbin "analysis/generated/musicmix/f3-player.bin",$86c,$4
        dc.l F3Image+$b3c ; $7e8e0 to $7ebac
        incbin "analysis/generated/musicmix/f3-player.bin",$874,$4
        dc.l F3Image+$1200 ; $7e8e8 to $7f270
        incbin "analysis/generated/musicmix/f3-player.bin",$87c,$4
        dc.l F3Image+$1060 ; $7e8f0 to $7f0d0
        incbin "analysis/generated/musicmix/f3-player.bin",$884,$4
        dc.l F3Image+$bd6 ; $7e8f8 to $7ec46
        incbin "analysis/generated/musicmix/f3-player.bin",$88c,$4
        dc.l F3Image+$1060 ; $7e900 to $7f0d0
        incbin "analysis/generated/musicmix/f3-player.bin",$894,$4
        dc.l F3Image+$1068 ; $7e908 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$89c,$4
        dc.l F3Image+$1068 ; $7e910 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8a4,$4
        dc.l F3Image+$1068 ; $7e918 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8ac,$4
        dc.l F3Image+$1068 ; $7e920 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8b4,$4
        dc.l F3Image+$1068 ; $7e928 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8bc,$4
        dc.l F3Image+$1068 ; $7e930 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8c4,$4
        dc.l F3Image+$1068 ; $7e938 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8cc,$4
        dc.l F3Image+$1068 ; $7e940 to $7f0d8
        incbin "analysis/generated/musicmix/f3-player.bin",$8d4,$4
        dc.l F3Image+$1060 ; $7e948 to $7f0d0
        incbin "analysis/generated/musicmix/f3-player.bin",$8dc,$12
        dc.l F3Samples+$0 ; $7e95e to $70000
        incbin "analysis/generated/musicmix/f3-player.bin",$8f2,$8
        dc.l F3Samples+$206c ; $7e96a to $7206c
        incbin "analysis/generated/musicmix/f3-player.bin",$8fe,$8
        dc.l F3Samples+$5568 ; $7e976 to $75568
        incbin "analysis/generated/musicmix/f3-player.bin",$90a,$8
        dc.l F3Samples+$6cb2 ; $7e982 to $76cb2
        incbin "analysis/generated/musicmix/f3-player.bin",$916,$8
        dc.l F3Samples+$875a ; $7e98e to $7875a
        incbin "analysis/generated/musicmix/f3-player.bin",$922,$8
        dc.l F3Samples+$8f1e ; $7e99a to $78f1e
        incbin "analysis/generated/musicmix/f3-player.bin",$92e,$8
        dc.l F3Samples+$9fb2 ; $7e9a6 to $79fb2
        incbin "analysis/generated/musicmix/f3-player.bin",$93a,$4
        dc.l F3Image+$8e8 ; $7e9ae to $7e958
        incbin "analysis/generated/musicmix/f3-player.bin",$942,$32
        dc.l F3Image+$918 ; $7e9e4 to $7e988
        incbin "analysis/generated/musicmix/f3-player.bin",$978,$e
        dc.l F3Image+$924 ; $7e9f6 to $7e994
        incbin "analysis/generated/musicmix/f3-player.bin",$98a,$12
        dc.l F3Image+$918 ; $7ea0c to $7e988
        incbin "analysis/generated/musicmix/f3-player.bin",$9a0,$6
        dc.l F3Image+$8f4 ; $7ea16 to $7e964
        incbin "analysis/generated/musicmix/f3-player.bin",$9aa,$6
        dc.l F3Image+$918 ; $7ea20 to $7e988
        incbin "analysis/generated/musicmix/f3-player.bin",$9b4,$e
        dc.l F3Image+$8f4 ; $7ea32 to $7e964
        incbin "analysis/generated/musicmix/f3-player.bin",$9c6,$a
        dc.l F3Image+$918 ; $7ea40 to $7e988
        incbin "analysis/generated/musicmix/f3-player.bin",$9d4,$6
        dc.l F3Image+$8f4 ; $7ea4a to $7e964
        incbin "analysis/generated/musicmix/f3-player.bin",$9de,$6
        dc.l F3Image+$918 ; $7ea54 to $7e988
        incbin "analysis/generated/musicmix/f3-player.bin",$9e8,$a
        dc.l F3Image+$8f4 ; $7ea62 to $7e964
        incbin "analysis/generated/musicmix/f3-player.bin",$9f6,$1e
        dc.l F3Image+$930 ; $7ea84 to $7e9a0
        incbin "analysis/generated/musicmix/f3-player.bin",$a18,$126
        dc.l F3Image+$900 ; $7ebae to $7e970
        incbin "analysis/generated/musicmix/f3-player.bin",$b42,$96
        dc.l F3Image+$930 ; $7ec48 to $7e9a0
        incbin "analysis/generated/musicmix/f3-player.bin",$bdc,$48e
        dc.l F3Image+$90c ; $7f0da to $7e97c
        incbin "analysis/generated/musicmix/f3-player.bin",$106e,$3a
        dc.l F3Image+$930 ; $7f118 to $7e9a0
        incbin "analysis/generated/musicmix/f3-player.bin",$10ac,$156
        dc.l F3Image+$900 ; $7f272 to $7e970
        incbin "analysis/generated/musicmix/f3-player.bin",$1206,$18a
