        section harness,code
        xref F8Init,F8Tick
        xdef F8ScoreEnvelope
        jsr F8Init
.frame:
        cmp.b #$14,$dff006
        bne.s .frame
        btst #0,$dff005
        beq.s .frame
        jsr F8Tick
.wait:
        cmp.b #$14,$dff006
        beq.s .wait
        bra.s .frame

        section replay_media,data_c
F8ScoreEnvelope:
        incbin "analysis/generated/musicmix/f8-load2.bin"
        even
