# Disk and replay notes

## Verified disk identity

- Original DMS: 441,523 bytes, SHA-256 `d6647c46b3d05da1e89be11d8a7e5e00fb0bdbfdc1466bd23c2eececcf722ee7`. xDMS 1.3.2 test and extraction succeeded without recovery flags. DMS uses HEAVY2 compression.
- Decoded ADF: 901,120 bytes, SHA-256 `7c898d4cab5b3aa6fa424e0feb811be617f883e75cd569aaa3ce70156278e7b8`. The bootblock starts with DOS0 and has the expected end-around checksum. Sector 880 is not a valid OFS root block; xdftool cannot mount a filesystem. The custom bootblock uses the system trackdisk I/O request and Exec DoIO with raw byte offsets, rather than files or a custom floppy-MFM decoder.
- Boot entry reads cylinder 0 to `$64000` and continues at `$64066`. Splash data load to `$40000`; its palette is at `$47800` and its applied Copper list at `$6D000`. Left click loads the two menu regions at `$1C000` and `$10000`. Fenzie's scroll says cylinder 79 is a copy of the first track for recovery, but it differs by 1,144 bytes, including some loader instructions. It is not a verified drop-in backup for this exact revision. Preserve it as found.
- Disk structure is known for this SHA only. Raw loader slices are preserved as windows of bytes, not asserted to contain only production code or assets. Some contain stale memory/data and must not be published as standalone assets. No full scroll dump is checked in; the original contains private contact details.

## Compatibility fixes

1. The intro already dynamically opens graphics.library at `$10482` and saves the real library base to `$6A004` at `$10486`. Load that saved pointer in the screen interrupt at `$10064` (disk offset `$55464`), not the historic immediate `$21FE`. This leaves both WaitBlit calls and their timing unchanged. The other raw occurrences of `000021fe` do not match this MOVEA instruction; no blanket substitution was made.
2. F3 originally reads `$10800` bytes from disk offset `$76400` to `$70000` (end exclusive `$80800`). It restarts A1000 when selected alone or third in a sequence. A control run reached DoIO with the task's user stack low and live system state in high memory. In particular `$7F400–$7FDFF` in the disk window is zero padding, then the window includes a memory-snapshot-like tail up to `$80800`. The compatibility build limits the read to `$F400` bytes, before that tail, and regenerates the bootblock checksum. The immediate failure is isolated to the overlong read; the first overwritten word that causes reset has not been established. Seven seconds of A500 stereo F3 samples (34–41 s) are byte-identical with and without this length change. Two aligned 1 s windows on A1000 matched the A500 recording at r=0.989 and 0.990. The rest of the disk, including the backup cylinder, is unchanged.

Compatibility image SHA-256: `f6f6ba64b3d55d983ed450cb3289982778d759f2191af5bf24edcd6ea913c33f`.

## Track order and timing

| Key | Original menu label | Entry points called by loader |
| --- | --- | --- |
| F1 | Tristar 1 | `$4E146` |
| F2 | Detonator Highscore | `$41B0E` |
| F3 | The Champs (Phalanx II) | `$7E292`, `$7E36C` |
| F4 | HQC and MCP | `$304EE`, `$305C8` |
| F5 | Tristar 2 | `$42DD8` |
| F6 | Mark II | `$58000`, `$58010` |
| F7 | Defjam (Hubbard’s Sanxion) | `$40168`, `$40180` |
| F8 | Rage and Dynamic-Systems | `$3633A`, `$363CE` |

The on-screen labels identify track selections, not necessarily composer or driver authorship. F7 includes the separately embedded Sanxion demo's credits to Il Scuro (programming/extraction), Mat (graphics) and Hubbard (music). F8 is a verified 15-instrument SoundTracker-format score named `mzsong`. Its player reads a 64-byte address/length prefix, then a 600-byte header, 10 patterns in a 24-position order, and signed sample data: all 15 header lengths agree with the prefix. The extracted `f8-mzsong.st15` excludes disk padding. This format has no MOD magic; other tracks are not implied to share it.

- The menu polls the CIA-A keyboard serial register (`$BFEC01`), decodes raw key codes `$50–$57`, and switches via bootloader branches. The loader's raster sync waits for line 276 in PAL. The intro's sprite/scroll artwork uses level 3 and chains the existing vector at `$6C`; the original boot loader swaps that vector on selection. Prefer takeover that owns only the relevant interrupt sources instead of porting that vector swap wholesale.
- F2 and F3 have explicit CIA-B Timer B programming: high byte `$3A`, low byte `$00`, ICR `$7D`/`$82` and CRB writes. F4 directly writes CRB too. The full timer and vector lifecycle (including switches and exit) has not yet been audited for all eight drivers. F8 advances a pattern row every six replay calls; verify the exact tick cadence against execution before substituting a later tracker replayer.
- On both tested machines all eight selections have sustained stereo output after switching, distinct from the no-key control. The F7 A500 100 ms logic capture also shows Paula DMA strobes on all four channels and level-3 interrupt activity. That short capture is not verification of other drivers' CIA timer cadence.
- Reproduce with [Copperline headless scripted input](https://copperline.dev/docs/headless/): A500 clicked at 15 s, first F key at 24 s, then one every 16 s. A1000 used the bootstrap ROM and Kickstart floppy, disk swap at 38 s, click at 53 s, first F key at 65 s, then one every 16 s. Audio comparisons used 4 s windows ten seconds after each key, plus the specific A/B F3 comparison above.

## Initial Refined checkpoint (2026-12-16)

The splash is rebuilt from three 320×256 planar assets and original RGB12 palette; the original Copper list recovered in `recovered/splash-copper.s` assembles to the original 88 bytes. The Refined list points to DOS-loaded Chip RAM bitplanes and a dynamically allocated list. The captured splash is an exact image match on A1000 and the standalone HUNK exits cleanly on A500. The on-disk menu band is also decoded into three 320×71 planar assets and a palette.

Next, rebuild the menu Copper generator and the Blitter scroll as relocatable source; use the patched disk as the visual/raster reference. Then port F8 against its recovered score first and compare replay timing, Paula channel updates, and captured audio before replacing the other replayers. Analyze and test CIA-B ownership separately for F2/F3 and validate repeated track switches and genuine return-to-OS behavior before calling the full production Refined.

### Recovered F8 and remaining replay families

`recovered/f8-replay.s` is a separately assembled, symbolically relocated F8
driver. It is not yet linked into the Refined executable. It was linked into
`tests/fixtures/f8-replay-check.s` with the exact disk data in a writable Chip
RAM section, and called once per original PAL raster frame in Copperline.
Three aligned 1 s passages from the disk recording matched at r = 0.963,
0.969 and 0.968, with a consistent offset. This confirms recognizable
matching music and cadence across those passages, not identical stereo output
or safe audio sharing with the OS. An integrated version must reserve the
audio channels, avoid double-ticking, and reliably stop/release DMA on exit.

- F1–F4 share one recognizable replay family. DMACON-centered signatures at
  `$4DE7A`, `$4182A`, `$7E0A0`, `$302FC` include long exact instruction
  spans, but the F2 delay/timing sequence differs. Recover the shared event
  decoder, keep per-track timing and instrument data separate.
- F6 is a self-contained two-phase (disable, then advance/render) player at
  `$58000/$58010`. Orders at `$58104`, patterns at `$59146` (stride
  `$102`), seven eight-byte sample descriptors at `$5AC7C` and periods at
  `$5ACB4`. Its sample pointers all land in the same disk load. Preserve
  the two phases and tick it at the same cadence during comparison.
- F5's player gates master interrupts around DMA init. F7 installs a level-3
  handler of its own: `$4236C` reads INTENAR, `$423A6` enables VBlank,
  and `$424C4/$424CA` check INTREQR against INTENAR. Do not separately
  double-tick the F7 replay or let its handler survive a track switch.

## Refined integration and raster correction (2026-12-17)

The Refined HUNK now displays the original start image and reconstructs the
animated Copper menu and Blitter scroller. Track selection uses
`keyboard.device/KBD_READMATRIX`, not a private CIA keyboard handler. It
opens graphics and audio dynamically, reserves Paula channels 0–3 if free,
copies only the selected audio track into allocated Chip RAM, and removes
Copper and Paula DMA references before freeing memory. DOS reads run with
the Blitter released; holding it while reading a track stalled Kickstart
1.2 floppy playback. This program does not install legacy exception or
interrupt vectors.

The original raster routine ran once per PAL field (measured intervals
approximately 20.03 ms). Before the raster correction, the 716×307 RGB
logo region matched the compatibility disk in all 108 captured Refined
frames after phase matching. That also confirmed the visible seams were
present when Copperline ran the original code. Both lists changed
`BPLCON1` and shifted the data-fetch window per raster row with the
original `$32/$3A` starts and `$CA/$D2` stops. Refined instead uses the
word-aligned `$30/$38` and `$C8/$D0` pairs. The waveform, per-line fine
delay, window width and one-tick-per-field cadence are unchanged.
This follows the [original hardware manual's low-resolution fetch alignment](https://www.ikod.se/wp-content/uploads/2020/08/Amiga_Hardware_Reference_Manual_1986.pdf#page=62).
The original and compatibility copies keep the historical register values.
The corrected logo matched pixel for pixel in 105 phase-aligned frames on
A500 and A1000, covering the whole 100-frame wave cycle.

All eight Refined selections ran consecutively in both 512 KiB PAL
profiles, and Escape returned to AmigaDOS (reported code 0 on A500).
Repeat F1/F3 and repeat F2 tests passed on A500. The audio comparison checks
selected passages and cadence, not every mixer sample. F2's three
active Paula voices have the original sample pointers and order/cadence;
separate voice captures localize the residual difference to sub-frame
retrigger phase (up to ~3.5 ms in matched windows). F7's menu entry uses
external raster ticks; the level-3 installs observed elsewhere belong
to its embedded standalone demo path and are not used in Refined.

F4–F8 and F2 run from recovered assembler modules. F1 and F3 retain exact
loader-path replay bytes as local data plus 150 and 165 audited internal
relocations, respectively, including F1's zero sample prefix and F3's
short-read boundary. Each switch loads fresh voice state and adjusts the
known operands without touching the historical IRQ/CIA setup. These two
tracks still lack a line-by-line source port. A trace-paired readable
decoder would be the next preservation improvement, not a playback fix.

The raw DMS and archived backups are unchanged. `musicmix.dat` and
the original scrolltext are intentionally generated locally from the
pinned disk. This preserves the source and avoids distributing its
historical personal details and third-party audio as independent files.
