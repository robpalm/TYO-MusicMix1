; TYO Music Mix 1 — relocatable splash and animated menu.
        include "src/hardware.i"
        section refined,code
        xdef Start,SplashVisible

Start:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  ExecBase.w,a6
        lea     GraphicsName(pc),a1
        moveq   #0,d0
        jsr     OpenLibrary(a6)
        move.l  d0,GraphicsBase
        beq.w   NoLibrary
        move.l  #DisplayChipBytes,d0
        move.l  #MEMF_CHIP_CLEAR,d1
        jsr     AllocMem(a6)
        move.l  d0,CopperBase
        beq.w   NoChip
        move.l  d0,a5
        bsr.w   BuildSplashCopper
        bsr.w   OpenTrackPack
        bsr.w   OpenMenuDevices

        move.l  GraphicsBase,a6
        jsr     OwnBlitter(a6)
        jsr     WaitBlit(a6)
        move.w  DMACONR,d0
        andi.w  #DisplayOwned+DMA_SPRITE+DMA_BLITTER,d0
        move.w  d0,SavedDisplayDMA
        move.l  GfxView(a6),SavedView
        move.l  GfxLOF(a6),SavedLOF
        suba.l  a1,a1
        jsr     LoadView(a6)
        jsr     WaitTOF(a6)
        jsr     WaitTOF(a6)
        move.l  GraphicsBase,a6
        move.w  #DisplayDMA+DMA_BLITTER,DMACON
        move.l  a5,GfxLOF(a6)
        move.l  a5,COP1LC
        clr.w   COPJMP1
        move.w  #$8000+DisplayOwned,DMACON

SplashVisible:
        ; Do not treat a mouse button already held on launch as our click.
.waitRelease:
        btst    #6,CIAA_PRA
        beq.s   .waitRelease
.waitClick:
        btst    #6,CIAA_PRA
        bne.s   .waitClick

        bsr.w   InitMenu
        bsr.w   WaitMenuTick
        move.l  GraphicsBase,a6
        move.w  #DisplayDMA+DMA_BLITTER,DMACON
        lea     MenuCopperOffset(a5),a0
        move.l  a0,GfxLOF(a6)
        move.l  a0,COP1LC
        clr.w   COPJMP1
        move.w  #$8000+DisplayOwned+DMA_BLITTER,DMACON

MenuVisible:
.waitRelease:
        bsr.w   WaitMenuTick
        bsr.w   TickMenu
        btst    #6,CIAA_PRA
        beq.s   .waitRelease
.loop:
        bsr.w   WaitMenuTick
        bsr.w   TickMusic
        bsr.w   TickMenu
        bsr.w   PollMenuKeys
        tst.l   d0
        bmi.s   .leave
        btst    #6,CIAA_PRA
        bne.s   .loop
.leave:
        bsr.w   CloseMenuDevices
        bsr.w   CloseTrackPack

        ; No Copper path to freed memory. Restore OS view and DMA ownership.
        move.w  #DisplayDMA+DMA_BLITTER,DMACON
        move.l  GraphicsBase,a6
        move.l  SavedLOF,GfxLOF(a6)
        move.l  GfxCopInit(a6),d0
        move.l  d0,COP1LC
        move.l  d0,COP2LC
        clr.w   COPJMP1
        move.l  SavedView,a1
        jsr     LoadView(a6)
        move.w  SavedDisplayDMA,d0
        btst    #9,d0
        bne.s   .restore
        move.w  #DMA_MASTER,DMACON
.restore:
        ori.w   #$8000,d0
        move.w  d0,DMACON
        move.l  GraphicsBase,a6
        jsr     WaitTOF(a6)
        jsr     WaitTOF(a6)
        jsr     DisownBlitter(a6)
        move.l  ExecBase.w,a6
        move.l  CopperBase,a1
        move.l  #DisplayChipBytes,d0
        jsr     FreeMem(a6)
        moveq   #0,d7
        bra.s   CloseGraphics
NoChip:
        moveq   #20,d7
CloseGraphics:
        move.l  ExecBase.w,a6
        move.l  GraphicsBase,a1
        jsr     CloseLibrary(a6)
        move.l  d7,d0
        bra.s   Return
NoLibrary:
        moveq   #20,d0
Return:
        movem.l (sp)+,d2-d7/a2-a6
        rts

GraphicsName:
        dc.b    "graphics.library",0
        even
        include "src/splash.s"
        section refined,code
        include "src/menu.s"
        section refined,code
        include "src/devices.s"
        include "src/replay-f2.s"
        include "src/replay-f4.s"
        include "src/replay-f5.s"
        include "src/replay-f6.s"
        include "src/replay-f7.s"
        include "src/replay-f8.s"

        section refined,code
        include "src/music-disk.s"
        include "src/replay-compat.s"

        section state,bss
GraphicsBase:    ds.l 1
CopperBase:      ds.l 1
SavedView:       ds.l 1
SavedLOF:        ds.l 1
SavedDisplayDMA: ds.w 1
