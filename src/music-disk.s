; Only the selected track is resident in Chip RAM. The 512 KiB version
; must not retain all eight scores/samples while the menu is displayed.
DosOpen        equ -30
DosClose       equ -36
DosRead        equ -42
DosSeek        equ -66
ModeOldFile    equ 1005
OffsetStart    equ -1
PackHeaderSize equ 72
MaxTrackBytes  equ $30000

OpenTrackPack:
        move.l  ExecBase.w,a6
        lea     DosName(pc),a1
        moveq   #0,d0
        jsr     OpenLibrary(a6)
        move.l  d0,TrackDos
        beq.s   .done
        move.l  d0,a6
        lea     PackName(pc),a0
        bsr.s   TryPackName
        tst.l   d0
        bne.s   .open
        lea     PackDirect(pc),a0      ; Copperline host-volume direct launch
        bsr.s   TryPackName
        tst.l   d0
        bne.s   .open
        lea     PackProgramDir(pc),a0  ; newer DOS, where PROGDIR: is available
        bsr.s   TryPackName
        tst.l   d0
        beq.s   .done
.open:
        move.l  d0,TrackFile
        move.l  d0,d1
        lea     TrackDirectory,a0
        move.l  a0,d2
        moveq   #PackHeaderSize,d3
        jsr     DosRead(a6)
        cmp.l   #PackHeaderSize,d0
        bne.s   .bad
        cmp.l   #'TYOM',TrackDirectory
        bne.s   .bad
        cmp.l   #1,TrackDirectory+4
        beq.s   .done
.bad:
        move.l  TrackFile,d1
        jsr     DosClose(a6)
        clr.l   TrackFile
.done:
        rts

TryPackName:
        move.l  a0,d1
        move.l  #ModeOldFile,d2
        jmp     DosOpen(a6)

; Load a verified directory entry, one-based track number in d0.
; Returns d0=0 on success; d0=-1 if absent, truncated, or out of memory.
LoadTrack:
        move.l  TrackFile,d1
        beq.w   .failed
        subq.w  #1,d0
        cmp.w   #7,d0
        bhi.w   .failed
        lsl.w   #3,d0
        lea     TrackDirectory+8,a0
        adda.w  d0,a0
        move.l  (a0)+,d2
        move.l  (a0),d7
        beq.w   .failed
        cmp.l   #PackHeaderSize,d2
        blo.w   .failed
        cmp.l   #MaxTrackBytes,d7
        bhi.w   .failed
        move.l  TrackDos,a6
        moveq   #OffsetStart,d3
        jsr     DosSeek(a6)
        tst.l   d0
        bmi.s   .failed
        move.l  ExecBase.w,a6
        move.l  d7,d0
        move.l  #MEMF_CHIP_CLEAR,d1
        jsr     AllocMem(a6)
        tst.l   d0
        beq.s   .failed
        move.l  d0,TrackBuffer
        move.l  d7,TrackBufferSize
        move.l  TrackFile,d1
        move.l  d0,d2
        move.l  d7,d3
        move.l  TrackDos,a6
        jsr     DosRead(a6)
        cmp.l   d7,d0
        bne.s   .short
        moveq   #0,d0
        rts
.short:
        bsr.s   FreeTrack
.failed:
        moveq   #-1,d0
        rts

FreeTrack:
        move.l  TrackBuffer,d0
        beq.s   .done
        move.l  d0,a1
        move.l  TrackBufferSize,d0
        move.l  ExecBase.w,a6
        jsr     FreeMem(a6)
        clr.l   TrackBuffer
        clr.l   TrackBufferSize
.done:
        rts

CloseTrackPack:
        bsr.s   FreeTrack
        move.l  TrackDos,d0
        beq.s   .done
        move.l  d0,a6
        move.l  TrackFile,d1
        beq.s   .library
        jsr     DosClose(a6)
.library:
        move.l  TrackDos,a1
        move.l  ExecBase.w,a6
        jsr     CloseLibrary(a6)
.done:
        rts

RelocateTrackDirectory:
        ; The packer validated the even offset directory. Check it again
        ; against the actual loaded size before every in-place relocation.
        movea.l TrackBuffer,a1
        move.l TrackBufferSize,d2
        cmp.l #4,d2
        blo.s .bad
        moveq #0,d1
        move.w (a1)+,d1
        cmp.w #512,d1
        bhi.s .bad
        move.l d1,d0
        add.l d0,d0
        addq.l #2,d0
        sub.l d0,d2
        bls.s .bad
        move.l a1,a4
        adda.w d1,a4
        adda.w d1,a4
        subq.l #4,d2
        bmi.s .bad
        subq.w #1,d1
        bmi.s .done
.field:
        moveq #0,d0
        move.w (a1)+,d0
        btst #0,d0
        bne.s .bad
        cmp.l d2,d0
        bhi.s .bad
        lea 0(a4,d0.l),a2
        move.l (a2),d0
        cmp.l d2,d0
        bhi.s .bad
        add.l a4,d0
        move.l d0,(a2)
        dbra d1,.field
.done:
        moveq #0,d0
        rts
.bad:
        clr.l ActiveTick
        moveq #-1,d0
        rts

DosName:        dc.b "dos.library",0
PackName:       dc.b "musicmix.dat",0
PackDirect:     dc.b "RunProg:musicmix.dat",0
PackProgramDir: dc.b "PROGDIR:musicmix.dat",0
        even

        section track_disk,bss
TrackDos:        ds.l 1
TrackFile:       ds.l 1
TrackBuffer:     ds.l 1
TrackBufferSize: ds.l 1
TrackDirectory:  ds.b PackHeaderSize
