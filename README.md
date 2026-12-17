# TYO Music Mix 1

A 1988 The Young Ones music disk, restored from the original `TYO-MusicMix1.dms`.

| Version | What it is |
| --- | --- |
| Original | Unchanged DMS in `original/`. Its decoded ADF is `build/TYO-MusicMix1-original.adf`. |
| Refined | Relocatable AmigaDOS executable and boot floppy. Original start image, animated menu, scroller and all eight tracks. |

**Play Refined:** boot `build/TYO-MusicMix1-2026.adf`. Left-click the splash, then use **F1–F8**. **Esc** or another left click leaves the menu and restores AmigaDOS. A real floppy load can pause the scroller briefly while the selected song is read. The original Copper wave still travels down the logo; Refined aligns the fetch window to remove the moving horizontal seams seen in Copperline. The demo keeps sprite DMA off to prevent stray vertical stripes from leftover system sprite data.

**Compatibility reference:** `build/TYO-MusicMix1-compat.adf` runs the original code with its WaitBlit library-pointer fix and the F3 read-length fix. It is an analysis reference, not a third restoration edition. Its historical logo behavior is intentionally unchanged.

## Build and analyze

- **Amiga: Build (⌘⇧B)** prepares local assets from the pinned DMS, assembles and links `build/TYO-MusicMix1-2026`. The executable and its `musicmix.dat` file must stay together when launching from AmigaDOS. From a standard Amiga shell, make their directory the current directory first. Copperline direct launch also works.
- **Amiga: ADF Refined** builds the executable and packages it with its score file on a bootable disk. The A500 direct and A1000/A500 disk launch configurations use the matching output.
- **Amiga: ADF Original** unpacks the DMS. Do not wrap it with `exe2adf`, which would put the compressed archive on a new filesystem rather than reproduce the original boot disk.
- **Amiga: Analyze Original** validates and extracts the source DMS via xDMS. The usual sibling `../../converters/xdms` is discovered automatically; otherwise configure `XDMS` or put `xdms` on PATH. Bootable Refined packaging also needs Copperline's `copperline-ctl` and `xdftool`.
- **Scrolltext:** edit [`assets/scrolltext.txt`](assets/scrolltext.txt), then build Refined again. Enable word wrap for the original long line. The font supports ASCII `0x20–0x5B` (uppercase, digits and some punctuation). A source line break becomes a space; the final newline is ignored. The build adds the Amiga end marker automatically. This local file is initialized from the DMS, never overwritten by the tools, and excluded from Git because it contains historical contact information.
- **Previews:** the [scroll font sheet](assets/preview/scroll-font.png) is the original 60 glyphs in ASCII order (`$20–$5B`), ten 32×28 cells per row, with the original scanline colors. The first, blank cell is the space. The [splash](assets/preview/splash.png) and [track menu labels](assets/preview/menu-labels.png) come from original bitplanes. The local `analysis/generated/musicmix/audio-previews/` WAVs are emulator captures, not soundtrack releases.

The compatibility reference and Refined were tested with all eight track selections in Copperline on PAL A1000/Kickstart 1.2 and A500/Kickstart 1.3, both with 512 KiB Chip RAM and no expansion RAM. Refined's splash is an exact image match, and its audio matches the original compositions and cadence. Mixer WAVs are not sample-identical; F2 in particular has small retrigger phase differences. The port still uses audited local original replay code for F1 and F3; the other players are recovered assembler routines. Real hardware and NTSC remain unverified.

See [disk layout, playback evidence, and implementation details](analysis/disk-and-replay.md). The disk preserves period credits as part of the production. The DMS, generated music and original scrolltext are local source material, not separate publication assets.
