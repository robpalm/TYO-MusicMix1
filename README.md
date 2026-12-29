# TYO Music Mix 1

**The Young Ones · Amiga · 1988**

A music disk and a dispatch from The Young Ones’ return to demo-making. Behind a rippling Copper logo and a giant coloured scroller are eight selections from the Amiga scene of 1988 that I chose and extracted. The same scroll announces a demo contest, offers advice on surviving a bootblock virus and reports the result of a badminton match.

![Refined Music Mix 1 menu with the animated The Young Ones logo, scroller and eight F-key selections](assets/preview/refined-menu.png)

*Refined running from ADF in Copperline 1.4.0, A500/Kickstart 1.3, PAL. This is an emulator capture, not an extracted bitmap.*

## Historical Background

In the original scroll I introduce the disk as The Young Ones’ first demo in a long time and declare that we have “started for real.” It is both a music collection and an argument for music made from scores, rather than the long sampled recordings heard in some contemporary productions. I also explain why *Crystal Hammer* and *Rally Master* did not make the cut: Dr. Mabuse had already used them in his own mix.

The scroll records a match against members of The Three Amigos on 20 February and gives 20 April as the demo contest deadline. Neither is a release date. [Janeway’s group catalog](https://janeway.exotica.org.uk/author.php?id=5437) dates *Music Mix* to March 1988. [Planet Emulation’s disk entry](https://www.planetemu.net/en/rom/commodore-amiga-demos-music/music-mix-i-1988-03-the-young-ones-ks1-2) gives the same month and lists ADF CRC-32 `9e998aaf`, which matches this project’s decoded disk. The exact release day and party are not established. This is not the separately cataloged [Whittaker Music-Mix](https://demozoo.org/productions/208802/) by Defjam and The Young Ones.

My first handle in The Young Ones was **Mr Magoo**. I then switched to **Fenzie**, the name on this disk, and continued using it in Defjam.

## The Original Production

The disk starts with a splash screen. A left click loads the music menu: a logo that ripples down the screen, a wide Blitter-driven scroller and a panel of function-key selections. The labels identify the selections as presented on the disk, not necessarily a track title or composer.

| Key | Original menu label | Key | Original menu label |
| --- | --- | --- | --- |
| F1 | Tristar 1 | F5 | Tristar 2 |
| F2 | Detonator Highscore | F6 | Mark II |
| F3 | The Champs (Phalanx II) | F7 | Defjam (Hubbard’s Sanxion) |
| F4 | HQC and MCP | F8 | Rage and Dynamic-Systems |

Original boots from the disk’s own loader; it does not start from a file in an AmigaDOS directory. Select a track with **F1–F8**. In Refined, **Esc** or another left click returns to AmigaDOS.

## Original Scrolltext

[Read the original scrolltext](docs/original-scrolltext.md). This reading edition retains the original wording, spelling and jokes, with sentence casing and sections for the competition, greetings and badminton report. Historical private contact details are marked as omitted.

The editable build input is a different file, `assets/scrolltext.txt`. It is initialized locally from the original DMS and ignored by Git. The README transcription is not assembled into the demo.

## Technical Overview

**A disk without a file directory.** The decoded image has a valid `DOS0` bootblock, but no valid OFS root block. The custom loader calls Exec `DoIO` on a trackdisk request to read raw byte ranges, including the splash, menu and each track’s code and data. It is not a custom MFM decoder. The DMS’s HEAVY2 compression is the archive format, not evidence that the Amiga-side loader decompresses these ranges.

**Copper motion without redrawing the logo.** The logo is planar graphics. As the beam moves down the screen, the Copper changes horizontal fine scroll and the bitplane fetch window for successive raster lines. The palette changes along the raster produce the shaded bands. The main loop shifts the wave phase once per PAL field.

**A separate Blitter scroller.** The font is a two-plane atlas of 60 glyphs in 32 × 28 cells. The Blitter shifts the existing scroll planes; the CPU periodically inserts the next glyph. The eight menu labels have their own planar region, so neither the text crawl nor the logo animation has to redraw the panel.

**Eight scores, several replay implementations.** Each selection brings its own player state and sample data. The loaders and players are not interchangeable. Some original drivers use CIA timers or interrupts; Paula ultimately fetches sample data by DMA. In Refined, each selected track is loaded into Chip RAM before playback instead of being streamed from floppy. The displayed animation can pause briefly while the read finishes.

## Restoration Journey

The original splash still displayed on an A1000 with Kickstart 1.2 and 512 KiB, but the transition to the menu raised `Guru Meditation #00000004.00001978`. A temporary change in Copperline’s RAM confirmed that the program could continue when it used the right library pointer. The disk itself was left untouched.

| Discovery | What changed in Refined |
| --- | --- |
| The Blitter wait called `graphics.library/WaitBlit()` through a hardcoded library base. The original loader had already opened the library and saved its actual address elsewhere. | The verification copy uses that saved pointer. Refined opens the library dynamically and never substitutes another fixed address. |
| F3’s loader read extended 2 KiB past the end of 512 KiB RAM. The extra bytes were padding and a memory-like tail, not required by the working playback path. | The compatibility reference reads only the needed range. Refined loads the selected track’s data into allocated Chip RAM, not the historical fixed address. |
| A number of players assumed their original load addresses or installed their own interrupt handlers. | The six drivers for **F2 and F4–F8** are recovered assembly modules. **F1 and F3** still run audited, relocated original replay code, with 150 and 165 audited internal relocations respectively. They are not fully reconstructed source. |
| Horizontal seams travelled through the Copper logo even when Copperline ran the original code. | Refined aligns the fetch window to the low-resolution word grid while retaining the fetch width, fine scroll values, wave and one-update-per-field cadence. |
| Stray vertical stripes could appear across logo, scroller and labels. | Refined keeps unused sprite DMA off while the demo owns the display and restores saved DMA state on exit. This is separate from the horizontal seam correction. |

The first splash also needs vlink’s `-Z` option (keep trailing zero bytes in initialized hunks). Without it, the linker omits 20 zero bytes at the end of the last splash bitplane. A clean boot happened to supply zeros; loading from the Fenzie Demodisk reused memory and exposed yellow streaks on the last row. The option keeps every bitplane byte explicit and correct without changing the historical artwork.

Refined is a relocatable AmigaDOS executable. It reserves Paula channels through `audio.device` when available, reads keys through `keyboard.device`, and does not install the legacy interrupt vectors. It releases the Blitter around DOS reads, which otherwise stalled floppy playback under Kickstart 1.2. The exit path stops the demo’s DMA, restores the system display and releases its resources.

The [disk and replay notes](analysis/disk-and-replay.md) preserve offsets, comparison results and the two-patch compatibility image. That image is a research reference, not a third release. A byte-identical source reconstruction was not required for Refined.

## Recovered Assets

| Preview | What it shows |
| --- | --- |
| [Splash](assets/preview/splash.png) | Original three-plane start screen and palette, decoded from disk. |
| [Menu labels](assets/preview/menu-labels.png) | Original selection panel decoded from bitplanes, not a screen capture. |
| [Scroll font](assets/preview/scroll-font.png) | Lorien’s 60 original glyphs in ASCII order, in a 10 × 6 grid. The first, blank cell is the space. The preview uses the animated scroll palette. |
| [Refined menu](assets/preview/refined-menu.png) | An emulator capture of the restored logo and scroller together with the original label artwork. |

The score data is reconstructed locally from the disk. Generated WAVs used for comparison are emulator captures, not soundtrack releases. Do not redistribute third-party music or other recovered assets independently without checking rights.

## Project Structure

| Path | Purpose |
| --- | --- |
| `original/` | Unchanged, hash-pinned historical DMS. |
| `src/` | Refined assembly: splash, Copper/Blitter menu, device handling and track replayers. |
| `assets/display/`, `assets/preview/` | Planar assets and human-readable previews. |
| `assets/scrolltext.txt` | Generated local, editable source text for Refined. |
| `docs/` | Publication-ready historical reading material. |
| `analysis/` | Disk map, recovered assembly and verification notes. Generated evidence stays under `analysis/generated/`. |
| `tools/`, `tests/` | Asset extraction, disk packaging and automated checks. |
| `build/` | Generated executables, ADFs and local score data; not tracked. |

## Build & Run

Only two production versions are maintained: **Original** (unchanged) and **Refined** (restored).

- **Original:** run **Amiga: ADF Original** to decode the DMS to `build/TYO-MusicMix1-original.adf`. Do not pass the compressed DMS to `exe2adf`; that would put the archive file on a different disk.
- **Refined:** run **Amiga: ADF Refined** and boot `build/TYO-MusicMix1-2026.adf`. For a quicker iteration, **Amiga: Build** (⌘⇧B on macOS) builds the executable for Copperline direct launch. When running it from an AmigaDOS shell, keep `musicmix.dat` alongside it and use that directory as the current directory.
- **Controls:** left-click the splash, then **F1–F8**. In Refined, **Esc** or a second left click exits.
- **Tooling:** Python 3, xDMS, `vasmm68k_mot` and `vlink`; Refined ADF packaging also uses `copperline-ctl` and `xdftool`. The extractor finds the usual sibling xDMS build under `../../converters/xdms`, or accepts `XDMS`/a binary on PATH. Use a legally obtained Kickstart image. The VS Code launch profiles supply local ROM and media paths. On A1000, load Kickstart from its disk before swapping to the demo ADF.
- **Scrolltext editing:** edit the local `assets/scrolltext.txt` and rebuild. The font accepts ASCII `$20–$5B` (uppercase, digits and supported punctuation). The build adds the terminator; extraction never overwrites an existing edit.

## Compatibility & Validation

| Scope | Setup | Result |
| --- | --- | --- |
| Original | Copperline, A1000, Kickstart 1.2, PAL, 512 KiB Chip | Splash runs; original can crash on the transition to the menu. The preserved disk is unchanged. |
| Refined playback | Copperline, A500, Kickstart 1.3, PAL, 512 KiB Chip, no expansion RAM | All eight selections played in sequence. Repeated track switches tested; Escape returned to AmigaDOS. A500 direct launch and ADF boot were also exercised. |
| Refined playback | Copperline, A1000, Kickstart 1.2, PAL, 512 KiB Chip, no expansion RAM | ADF boot, all eight selections and return to AmigaDOS verified. |
| Visual and audio comparisons | Paired emulator captures | The splash matched the reference image. After correction, the logo matched for 105 phase-aligned frames across the two models. Music comparisons cover selected passages and cadence, not sample-for-sample identity; F2 retains small retrigger differences. |
| Automated checks | Python unit suite | Covers extraction and bounds, audited relocations, asset and score packaging, and scrolltext handling. It is not a substitute for emulator or hardware tests. |

Physical Amigas, NTSC and later Kickstarts remain unverified. A brief pause while Refined reads a track from physical-speed disk is expected. Current observations do not imply that every original player and interrupt path has been fully reconstructed.

## Preservation & Checksums

The historical file remains unchanged in `original/`. The tools validate its SHA-256 before deriving the ADF and other files. The decoded ADF is verified independently.

| File | Format | Size | SHA-256 |
| --- | --- | ---: | --- |
| `TYO-MusicMix1.dms` | DMS (HEAVY2) | 441,523 bytes | `d6647c46b3d05da1e89be11d8a7e5e00fb0bdbfdc1466bd23c2eececcf722ee7` |
| `TYO-MusicMix1-original.adf` | Decoded raw floppy image | 901,120 bytes | `7c898d4cab5b3aa6fa424e0feb811be617f883e75cd569aaa3ce70156278e7b8` |

The scroll describes a backup of the first track at track 79. In this specific image, the backup differs from the first cylinder. It is historical evidence, not a verified drop-in repair. The original, including that backup, is kept as found.

## Acknowledgements & References

Thanks to the original contributors credited above. I preserved the disk and investigated the library-base failure in Copperline; the 2026 restoration and documentation were developed with assistance from ChatGPT.

- [Janeway: The Young Ones discography](https://janeway.exotica.org.uk/author.php?id=5437) and [Fenzie credits](https://janeway.exotica.org.uk/author.php?id=5806).
- [Demozoo: Vortex 42 Party Demo 2](https://demozoo.org/productions/1323/), a related The Young Ones production, and [Whittaker Music-Mix](https://demozoo.org/productions/208802/), a separate release.
- [Copperline](https://copperline.dev/) and its [headless scripting guide](https://copperline.dev/docs/headless/).
- [Disk and replay notes](analysis/disk-and-replay.md), including the hardware reference used for the Copper fetch correction.

## Original Credits

| Contribution | Attribution and evidence |
| --- | --- |
| Programming, text and music selection/extraction | **Mr Magoo / Fenzie (Robert Palmqvist)**. I signed the scroll and described making the disk and extracting most of the scores from demos and intros. [Janeway’s author entry](https://janeway.exotica.org.uk/author.php?id=5806) credits code and text. |
| Scroll font | **Lorien (Petrus Kärkkäinen)**, thanked by name for the font in the original scroll. The credits for the rest of the main display have not been established here. |
| F7 music | **Rob Hubbard**, credited in the embedded Sanxion production and named in the menu. |
| F7 embedded production | Its own credits name **Il Scuro** for programming/extraction and **Mat** for graphics. These are not credits for the Music Mix shell. |
| F6, possible identification | [Janeway’s *Journey Through Galaxy* entry](https://janeway.exotica.org.uk/release.php?id=34181) lists Mark II’s score as featured in the March 1988 mix, consistent with the F6 label. The recovered audio data has not been matched to the standalone score. |
| Other compositions and replayers | Not attributed from menu labels alone. F8’s score is identified as `mzsong` in a 15-instrument SoundTracker format; that identifies a format and title, not a composer. |
