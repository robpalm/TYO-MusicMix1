#!/usr/bin/env python3
"""Verify and extract the original Music Mix disk; build a compatibility copy."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import struct
import subprocess
import tempfile
import zlib

ADF_SHA256 = "7c898d4cab5b3aa6fa424e0feb811be617f883e75cd569aaa3ce70156278e7b8"
ADF_SIZE = 901120
CYLINDER_SIZE = 11264
BOOT_SIZE = 1024
PATCH_OFFSET = 0x55464
OLD_INSTRUCTION = bytes.fromhex("2c7c000021fe")
NEW_INSTRUCTION = bytes.fromhex("2c790006a004")
F3_DESCRIPTOR = 0x2DA
F3_COMPAT_LENGTH = 0xF400
# Order is the original keyboard order, not the physical disk order.
# Each value lists descriptor offsets in loader execution order.
PROGRAMS = {
    "boot-loader": ("Boot loader", (0x23E,)),
    "splash": ("Mouse-click splash", (0x286,)),
    "intro": ("Music menu and scroller", (0x292, 0x29E)),
    "f1": ("Tristar 1", (0x24A, 0x256)),
    "f2": ("Detonator Highscore", (0x27A,)),
    "f3": ("The Champs (Phalanx II)", (0x2DA,)),
    "f4": ("HQC and MCP", (0x26E,)),
    "f5": ("Tristar 2", (0x262,)),
    "f6": ("Mark II", (0x2E6,)),
    "f7": ("Defjam (Hubbard’s Sanxion)", (0x2CE,)),
    "f8": ("Rage and Dynamic-Systems", (0x2B6, 0x2C2)),
}
REPLAY = {
    "f1": (0x4E146,), "f2": (0x41B0E,), "f3": (0x7E292, 0x7E36C),
    "f4": (0x304EE, 0x305C8), "f5": (0x42DD8,),
    "f6": (0x58000, 0x58010), "f7": (0x40168, 0x40180),
    "f8": (0x3633A, 0x363CE),
}


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def boot_checksum(block):
    if len(block) != BOOT_SIZE:
        raise ValueError("Expected a complete 1024-byte bootblock")
    total = 0
    for (word,) in struct.iter_unpack(">I", block):
        total += word
        total = (total & 0xFFFFFFFF) + (total >> 32)
    return total


def read_descriptor(adf, offset):
    length, load_address, disk_offset = struct.unpack_from(">III", adf, offset)
    if not length or length % 512 or disk_offset % 512:
        raise ValueError(f"Unaligned or empty disk read: {offset:#x}")
    if disk_offset + length > len(adf) or load_address + length > 0x1000000:
        raise ValueError(f"Out-of-range disk or 68000 address: {offset:#x}")
    return disk_offset, load_address, length


def planar_png(planes, colours, width, height, row_palettes=None):
    """Render a native-width Amiga bitplane preview, without display timing."""
    stride = (width + 7) // 8
    if not planes or len(colours) != (1 << len(planes)):
        raise ValueError("Invalid bitplane palette")
    if any(len(plane) != stride * height for plane in planes):
        raise ValueError("Bitplane size does not match preview geometry")
    def rgb(words):
        if len(words) != 1 << len(planes):
            raise ValueError("Invalid bitplane palette")
        return [bytes(((word >> shift) & 15) * 17 for shift in (8, 4, 0))
                for word in words]

    palette_cycle = [rgb(row) for row in row_palettes] if row_palettes else [rgb(colours)]
    rows = bytearray()
    for y in range(height):
        palette = palette_cycle[y % len(palette_cycle)]
        rows.append(0)
        for x in range(width):
            addr = y * stride + x // 8
            mask = 1 << (7 - x % 8)
            index = sum(1 << bit for bit, plane in enumerate(planes) if plane[addr] & mask)
            rows.extend(palette[index])

    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data)))

    header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(bytes(rows))) + chunk(b"IEND", b""))


def extract_splash(adf, root):
    # The boot loader reads disk $29400 into RAM $40000. The Copper
    # list at boot offset $35C uses pointers $40002/$42802/$45002.
    disk_start = 0x29400
    planes = [adf[disk_start + offset:disk_start + offset + 0x2800]
              for offset in (0x0002, 0x2802, 0x5002)]
    palette = adf[disk_start + 0x7800:disk_start + 0x7810]
    real_dir(root / "assets")
    display = root / "assets" / "display"
    display.mkdir(exist_ok=True)
    real_dir(display)
    for n, data in enumerate(planes):
        write_unchanged(display / f"splash-plane-{n}.bin", data)
    write_unchanged(display / "splash-palette-rgb12.bin", palette)
    write_unchanged(root / "assets" / "preview" / "splash.png",
                    planar_png(planes, struct.unpack(">8H", palette), 320, 256))



def extract_menu_labels(adf, root):
    # All three menu-band planes are in the intro's first load.
    # The Copper list references $24000/$24B18/$25630, 71 rows at 40 B/row.
    planes = [adf[offset:offset + 0xB18] for offset in (0xAD000, 0xADB18, 0xAE630)]
    colours = struct.unpack(">8H", b"".join(adf[at:at+2] for at in range(0x55568, 0x55588, 4)))
    display = root / "assets" / "display"
    for n, data in enumerate(planes):
        write_unchanged(display / f"menu-labels-plane-{n}.bin", data)
    write_unchanged(display / "menu-labels-palette-rgb12.bin", struct.pack(">8H", *colours))
    write_unchanged(root / "assets" / "preview" / "menu-labels.png",
                    planar_png(planes, colours, 320, 71))



def extract_animated_menu(adf, root, generated):
    """Recover the menu's exact Copper schedule and disco/font data."""
    intro = adf[0x55400:0x58000]
    media = adf[0xA5000:0xB2C00]
    palettes = [struct.unpack_from(">14H", intro, offset)
                for offset in (0x7E, 0x9A, 0xB6)]
    copper = bytearray(intro[0xD6:0xF6])
    beam = 0x2901
    for i in range(150):
        copper += struct.pack(">12H", beam, 0xFFFE, 0x102, 0, 0x92, 0x38,
                              0x94, 0xD0, 0x186, palettes[0][i % 14],
                              0x184, palettes[1][i % 14])
        beam += 0x100
    copper += intro[0xFA:0x126]
    for i in range(28):
        copper += struct.pack(">8H", beam, 0xFFFE, 0x184, palettes[2][i % 14],
                              0x182, palettes[0][i % 14], 0x186, palettes[1][i % 14])
        beam += 0x100
    copper += intro[0x12A:0x18A]
    for offset in (16, 24, 0xE34, 0xE3C, 0x1040, 0x1048, 0x1050):
        if struct.unpack_from(">H", copper, offset)[0] not in (0xE0, 0xE4, 0xE8):
            raise ValueError(f"Unexpected menu Copper pointer at {offset:#x}")
        copper[offset+2:offset+4] = copper[offset+6:offset+8] = b"\0\0"
    if len(copper) != 0x107C or copper[-4:] != bytes.fromhex("fffffffe"):
        raise ValueError("Incomplete animated menu Copper list")
    display = root / "assets" / "display"
    write_unchanged(display / "menu-copper-template.bin", copper)
    write_unchanged(display / "menu-logo-and-scroll-planes.bin", media[0x4000:0x7E80])
    write_unchanged(display / "menu-wave-table.bin", media[0x3F9C:0x4000])
    fonts = (media[:0x1A40], media[0x1A40:0x3480])
    write_unchanged(display / "menu-font-planes.bin", b"".join(fonts))
    # The scroll band rotates its color registers every fourteen raster lines.
    scroll_colours = [(0, palettes[0][i], palettes[2][i], palettes[1][i])
                      for i in range(14)]
    preview = planar_png(fonts, scroll_colours[0], 320, 168,
                         row_palettes=scroll_colours)
    write_unchanged(root / "assets" / "preview" / "scroll-font.png", preview)
    # Original scroller contains historical personal contact information.
    # Retain exact bytes only under the ignored, local analysis directory.
    end = intro.index(0xFF, 0x4F6)
    scrolltext = intro[0x4F6:end]
    if not scrolltext or any(not 0x20 <= ch <= 0x5B for ch in scrolltext):
        raise ValueError("Scrolltext uses a character outside the recovered font")
    write_unchanged(generated / "menu-scrolltext.bin", scrolltext + b"\xff")
    write_unchanged(generated / "menu-scrolltext.txt", scrolltext + b"\n")
    write_unchanged(root / "assets" / "scrolltext.txt", scrolltext + b"\n",
                    preserve_existing=True)


def encode_scrolltext(text):
    """Turn a local ASCII source into a run of supported glyphs plus $FF."""
    lines = text.replace(b"\r\n", b"\n").rstrip(b"\n").split(b"\n")
    for row, line in enumerate(lines, 1):
        for column, byte in enumerate(line, 1):
            if not 0x20 <= byte <= 0x5B:
                raise ValueError(f"assets/scrolltext.txt:{row}:{column}: byte 0x{byte:02X} "
                                 "is not supported by the font (ASCII 0x20–0x5B)")
    payload = b" ".join(lines)
    if not payload:
        raise ValueError("assets/scrolltext.txt is empty")
    return payload + b"\xff"


def prepare_scrolltext(root):
    """Replace only the disposable build cache, never the editable input."""
    payload = encode_scrolltext(regular_bytes(root / "assets" / "scrolltext.txt"))
    build = root / "build"
    real_dir(build)
    target = build / "scrolltext.bin"
    if target.is_symlink() or (target.exists() and not target.is_file()):
        raise ValueError(f"Not a regular build output: {target}")
    with tempfile.TemporaryDirectory(prefix=".scrolltext-", dir=build) as temp:
        compiled = Path(temp) / "scrolltext.bin"
        compiled.write_bytes(payload)
        os.replace(compiled, target)



def soundtracker_score(payload):
    """Remove only the F8-specific 16-longword pointer/length prefix."""
    first_sample, *lengths = struct.unpack_from(">16I", payload)
    song = payload[64:]
    if len(song) < 600 or not 1 <= song[470] <= 128:
        raise ValueError("Invalid 15-instrument SoundTracker song header")
    order = song[472:472+song[470]]
    patterns = max(order) + 1
    if first_sample != 600 + patterns * 1024:
        raise ValueError("Mismatch between SoundTracker pattern list and sample offset")
    for n, length in enumerate(lengths):
        words = struct.unpack_from(">H", song, 42 + n * 30)[0]
        if length != 2 * words:
            raise ValueError(f"Mismatch in instrument {n+1} size")
    end = first_sample + sum(lengths)
    if end > len(song):
        raise ValueError("Truncated SoundTracker sample data")
    return song[:end], dict(
        title=song[:20].split(b"\0", 1)[0].decode("ascii"),
        orders=len(order), patterns=patterns,
        instruments=sum(length > 0 for length in lengths),
        sample_bytes=sum(lengths),
    )


def prepare_f5(image):
    """Build Tristar 2's pointer-offset directory from its event grammar."""
    base = 0x3A600
    start_orders = (0x433B8, 0x433C8, 0x433D8, 0x433E0, 0x433E8, 0x433F8)
    start_patterns = (0x43408, 0x43492, 0x43606, 0x436D8, 0x437A2, 0x4383C)
    offsets = {address - base for address in start_orders}
    offsets.update(0x43866 + 14*n + 8 - base for n in range(6))
    for start in start_patterns:
        offset = start - base
        while offset < 0x43866 - base:
            command = struct.unpack_from(">H", image, offset)[0]
            if not command:
                break
            if command == 0x80:
                offsets.add(offset+2)
                offset += 6
            elif command == 0x84:
                repetitions = struct.unpack_from(">H", image, offset+4)[0]
                offset += 6 + 2 * repetitions
            else:
                offset += 4
        else:
            raise ValueError(f"No terminator in F5 pattern at {start:#x}")
    data = bytearray(image)
    for offset in sorted(offsets):
        pointer = struct.unpack_from(">I", image, offset)[0]
        if not base <= pointer < base + len(image) - 3:
            raise ValueError(f"Outside the F5 load: {pointer:#x}")
        struct.pack_into(">I", data, offset, pointer-base)
    return struct.pack(f">{len(offsets)+1}H", len(offsets), *sorted(offsets)) + data


def prepare_f4(image):
    """Audit the original four order chains, events and instrument pointers."""
    base = 0x2A630
    def u16(addr):
        return struct.unpack_from(">H", image, addr-base)[0]
    def u32(addr):
        return struct.unpack_from(">I", image, addr-base)[0]
    fields, patterns, descriptors = set(), set(), set()
    for start in (0x308B4, 0x308EC, 0x30964, 0x30AC4):
        for addr in range(start, 0x30BF4, 8):
            target = u32(addr)
            if not target:
                break
            if not 0x30BF4 <= target < base+len(image):
                raise ValueError(f"Outside the F4 pattern bank: {target:#x}")
            fields.add(addr)
            patterns.add(target)
        else:
            raise ValueError("Unterminated F4 order list")
    for addr in patterns:
        while 0x30BF4 <= addr < base+len(image):
            event = u16(addr)
            if not event:
                break
            if event == 0x80:
                target = u32(addr+2)
                if not 0x30BF4 <= target < base+len(image)-12:
                    raise ValueError(f"Outside the F4 instrument bank: {target:#x}")
                fields.add(addr+2)
                descriptors.add(target)
                addr += 6
            elif event == 0x81:
                addr += 6 + 2*u16(addr+4)
            else:
                addr += 4
        else:
            raise ValueError("Unterminated F4 pattern")
    for addr in descriptors:
        start, length = u32(addr+6), u32(addr+2)
        if not (base <= start and start+length <= base+len(image)):
            raise ValueError("F4 sample extends outside disk load")
        fields.add(addr+6)
    if (len(patterns), len(descriptors), len(fields)) != (19, 7, 139):
        raise ValueError("Unexpected F4 replay layout")
    body = bytearray(image)
    offsets = sorted(addr-base for addr in fields)
    for addr in sorted(fields):
        struct.pack_into(">I", body, addr-base, u32(addr)-base)
    return struct.pack(f">{len(offsets)+1}H",len(offsets),*offsets) + body


def prepare_replay_image(image, fields):
    """Apply an audited map of (field, original pointer, image offset)."""
    source = bytes(image)
    body = bytearray(source)
    offsets = []
    for field, expected, target in fields:
        if (field % 2 or not 0 <= field <= len(body)-4
                or not 0 <= target <= len(body)-4
                or (offsets and field <= offsets[-1])):
            raise ValueError(f"Invalid replay relocation at {field:#x}")
        if struct.unpack_from(">I", source, field)[0] != expected:
            raise ValueError(f"Original replay operand differs at {field:#x}")
        struct.pack_into(">I", body, field, target)
        offsets.append(field)
    return struct.pack(f">{len(offsets)+1}H",len(offsets),*offsets) + body


def music_pack(tracks):
    """Fixed eight-entry, big-endian directory; zero entries are not ported."""
    header = bytearray(b"TYOM" + struct.pack(">I", 1))
    data = bytearray()
    for number in range(1, 9):
        blob = tracks.get(number)
        if blob:
            header.extend(struct.pack(">II", 72 + len(data), len(blob)))
            data.extend(blob)
        else:
            header.extend(bytes(8))
    return bytes(header + data)


def compatible(adf):
    if (adf[PATCH_OFFSET:PATCH_OFFSET+6] != OLD_INSTRUCTION
            or adf[0x55886:0x5588C] != bytes.fromhex("23c00006a004")):
        raise ValueError("The intro instruction or graphics-base store has changed")
    if struct.unpack_from(">III", adf, F3_DESCRIPTOR) != (0x10800, 0x70000, 0x76400):
        raise ValueError("The original F3 load descriptor has changed")
    if any(adf[0x76400 + F3_COMPAT_LENGTH:0x76400 + 0xFE00]):
        raise ValueError("Expected padding between the F3 score and high-memory snapshot")
    result = bytearray(adf)
    result[PATCH_OFFSET:PATCH_OFFSET+6] = NEW_INSTRUCTION
    # Copy the score through $7F3FF; do not overwrite high memory with the
    # snapshot tail from disk or attempt transfers above 512 KiB.
    struct.pack_into(">I", result, F3_DESCRIPTOR, F3_COMPAT_LENGTH)
    struct.pack_into(">I", result, 4, 0)
    struct.pack_into(">I", result, 4, boot_checksum(result[:BOOT_SIZE]) ^ 0xFFFFFFFF)
    return bytes(result)


def real_dir(path):
    if not stat.S_ISDIR(path.lstat().st_mode):
        raise ValueError(f"Not a real directory: {path}")


def regular_bytes(path):
    if not stat.S_ISREG(path.lstat().st_mode):
        raise ValueError(f"Not a regular file: {path}")
    return path.read_bytes()


def write_unchanged(path, payload, *, preserve_existing=False):
    """Use a same-directory atomic create, never replacing an existing file."""
    real_dir(path.parent)
    descriptor, temp = tempfile.mkstemp(prefix=".musicmix-", dir=path.parent)
    try:
        with os.fdopen(descriptor, "wb") as handle:
            handle.write(payload)
        try:
            os.link(temp, path)
        except FileExistsError:
            if preserve_existing:
                if not stat.S_ISREG(path.lstat().st_mode):
                    raise ValueError(f"Not a regular file: {path}")
            elif regular_bytes(path) != payload:
                raise ValueError(f"Existing output differs; not overwriting {path}")
    finally:
        os.unlink(temp)


def run(root, xdms, build_compat, original_adf=False):
    cfg = json.loads(regular_bytes(root / "demo.json"))
    if cfg["schema_version"] != 1:
        raise ValueError("Unsupported demo.json version")
    original = cfg["original"]
    rel = Path(original["path"])
    if len(rel.parts) != 2 or rel.parts[0] != "original" or rel.name in (".", ".."):
        raise ValueError("Expected a single file directly under original/")
    real_dir(root / "original")
    source = regular_bytes(root / rel)
    if not source.startswith(b"DMS!") or sha256(source) != original["sha256"]:
        raise ValueError("DMS signature or original SHA-256 does not match demo.json")
    # Take an immutable snapshot for both subprocesses. No tools write under original/.
    with tempfile.TemporaryDirectory(prefix="musicmix-") as directory:
        snapshot = Path(directory) / "original.dms"
        output = Path(directory) / "original.adf"
        snapshot.write_bytes(source)
        subprocess.run([xdms, "t", str(snapshot)], check=True)
        subprocess.run([xdms, "u", str(snapshot), "+" + str(output)], check=True)
        adf = regular_bytes(output)
    if len(adf) != ADF_SIZE or sha256(adf) != ADF_SHA256:
        raise ValueError("Unsupported decoded disk; layout recipe is hash-gated")
    if adf[:4] != b"DOS\0" or boot_checksum(adf[:BOOT_SIZE]) != 0xFFFFFFFF:
        raise ValueError("Invalid original bootblock")

    generated = root
    for part in ("analysis", "generated", "musicmix"):
        generated /= part
        generated.mkdir(exist_ok=True)
        real_dir(generated)
    write_unchanged(generated / "original.adf", adf)
    write_unchanged(generated / "bootblock.bin", adf[:BOOT_SIZE])
    write_unchanged(generated / "backup-cylinder.bin", adf[-CYLINDER_SIZE:])
    extract_splash(adf, root)
    extract_menu_labels(adf, root)
    extract_animated_menu(adf, root, generated)
    stages = {}
    for key, (title, descriptors) in PROGRAMS.items():
        loads = []
        for n, descriptor in enumerate(descriptors, 1):
            disk_offset, load, length = read_descriptor(adf, descriptor)
            name = f"{key}-load{n}.bin"
            data = adf[disk_offset:disk_offset+length]
            write_unchanged(generated / name, data)
            loads.append(dict(file=name, descriptor_offset=descriptor,
                              disk_offset=disk_offset, load_address=load,
                              size_bytes=length, end_address_exclusive=load + length,
                              beyond_512_kib=max(0, load + length - max(load, 0x80000)),
                              sha256=sha256(data)))
        stages[key] = dict(title=title, loads=loads, replay_entrypoints=REPLAY.get(key, ()))

    f8 = stages["f8"]["loads"][1]
    song, song_info = soundtracker_score(adf[f8["disk_offset"]:f8["disk_offset"]+f8["size_bytes"]])
    song_name = "f8-mzsong.st15"
    write_unchanged(generated / song_name, song)
    f6_load = stages["f6"]["loads"][0]
    f6 = f6_load["disk_offset"]
    f6_data = adf[f6+0x104:f6+0x78C6]
    start = f8["disk_offset"]
    f8_data = adf[start:start+64] + song
    write_unchanged(generated / "f6-runtime-data.bin", f6_data)
    write_unchanged(generated / "f8-runtime-score.bin", f8_data)
    f7 = stages["f7"]["loads"][0]["disk_offset"]
    f7_events = adf[f7+0x267E:f7+0x3154]
    f7_samples = adf[f7+0x7E98:f7+0x1D412]
    if (sha256(f7_events) != "42f083b245b73f90516ff063fa5865f9dbcadd0f4814fc0ab6d0f0e94b86be13"
            or sha256(f7_samples) != "08879cee2bb866719d4b986251d19553de7124d2dcd82d5eee262d3a86f85621"):
        raise ValueError("Unexpected F7 event/sample windows")
    write_unchanged(generated / "f7-event-data.bin", f7_events)
    write_unchanged(generated / "f7-samples.bin", f7_samples)
    f5_load = stages["f5"]["loads"][0]
    f5 = f5_load["disk_offset"]
    f5_data = prepare_f5(adf[f5:f5+f5_load["size_bytes"]])
    f4_load = stages["f4"]["loads"][0]
    f4 = f4_load["disk_offset"]
    f4_image = adf[f4:f4+f4_load["size_bytes"]]
    write_unchanged(generated / "f4-periods.bin", f4_image[0x5E8C:0x5EBE])
    f4_data = prepare_f4(f4_image)
    relocations = json.loads(regular_bytes(root / "tools" / "musicmix-relocations.json"))
    f1_samples, f1_player = [item["disk_offset"] for item in stages["f1"]["loads"]]
    f1_image = adf[f1_player:f1_player+0xC26] + bytes(4) + adf[f1_samples:f1_samples+0xDC00]
    f1_data = prepare_replay_image(f1_image, relocations["1"])
    f2 = stages["f2"]["loads"][0]["disk_offset"]
    f2_data = prepare_replay_image(adf[f2:f2+0x8400], relocations["2"])
    f3 = stages["f3"]["loads"][0]["disk_offset"]
    f3_image = adf[f3+0xE070:f3+0xF400] + adf[f3:f3+0xD5B2]
    f3_data = prepare_replay_image(f3_image, relocations["3"])
    generated_pack = music_pack({1: f1_data, 2: f2_data, 3: f3_data, 4: f4_data, 5: f5_data,
                                 6: f6_data, 7: f7_samples, 8: f8_data})
    pack_dir = root / "build"
    pack_dir.mkdir(exist_ok=True)
    write_unchanged(pack_dir / "musicmix.dat", generated_pack)
    stages["f8"]["score"] = dict(song_info, file=song_name, sha256=sha256(song))
    report = dict(schema_version=1, original=original,
                  adf=dict(size_bytes=len(adf), sha256=sha256(adf),
                           boot_checksum="ffffffff", root_block_type=adf[880*512:880*512+4].hex(),
                           backup_cylinder_identical=adf[:CYLINDER_SIZE] == adf[-CYLINDER_SIZE:]),
                  stages=stages)
    write_unchanged(generated / "disk-map.json",
                    (json.dumps(report, indent=2, ensure_ascii=False) + "\n").encode())
    if build_compat:
        build = root / "build"
        build.mkdir(exist_ok=True)
        target = build / "TYO-MusicMix1-compat.adf"
        write_unchanged(target, compatible(adf))
        print(f"Compatibility copy (not Refined): {target.relative_to(root)}")
    if original_adf:
        target = pack_dir / "TYO-MusicMix1-original.adf"
        write_unchanged(target, adf)
        print(f"Unchanged decoded original: {target.relative_to(root)}")
    if regular_bytes(root / rel) != source:
        raise ValueError("The original changed during analysis")
    print(f"Disk map and {sum(len(s['loads']) for s in stages.values())} slices: {generated.relative_to(root)}")


def build_refined_adf(executable, copperline_ctl, xdftool):
    """Build the floppy and add the runtime score pack in its root directory."""
    exe = executable.resolve(strict=True)
    pack = exe.with_name("musicmix.dat")
    real_dir(exe.parent)
    payload = regular_bytes(pack)
    if len(payload) < 72 or payload[:8] != b"TYOM\0\0\0\x01":
        raise ValueError(f"Missing or invalid score pack {pack}")
    target = exe.with_name(exe.name + ".adf")
    if target.is_symlink() or (target.exists() and not target.is_file()):
        raise ValueError(f"Not a regular build output: {target}")
    with tempfile.TemporaryDirectory(prefix=".refined-adf-", dir=exe.parent) as temp:
        adf = Path(temp) / "refined.adf"
        subprocess.run([copperline_ctl, "exe2adf", str(exe), "--boot", "--out", str(adf)], check=True)
        subprocess.run([xdftool, str(adf), "write", str(pack), "musicmix.dat"], check=True)
        check = Path(temp) / "musicmix.dat"
        subprocess.run([xdftool, str(adf), "read", "musicmix.dat", str(check)], check=True)
        if regular_bytes(check) != payload:
            raise ValueError("ADF score pack differs from build")
        os.replace(adf, target)
    print(f"Bootable Refined disk and verified score pack: {target}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    root = Path(__file__).resolve().parents[1]
    suite_xdms = root.parent.parent / "converters" / "xdms"
    parser.add_argument("--xdms", default=os.environ.get("XDMS", str(suite_xdms) if suite_xdms.is_file() else "xdms"),
                        help="path to xDMS")
    parser.add_argument("--compat", action="store_true", help="also build a distinct compatibility ADF")
    parser.add_argument("--prepare-refined", action="store_true", help="prepare local Refined inputs including edited scrolltext")
    parser.add_argument("--original-adf", action="store_true", help="also save the unchanged decoded ADF to build/")
    parser.add_argument("--make-refined-adf", type=Path, metavar="HUNK", help="package the already-built HUNK and musicmix.dat")
    parser.add_argument("--copperline-ctl", default=os.environ.get("COPPERLINE_CTL", "copperline-ctl"))
    parser.add_argument("--xdftool", default=os.environ.get("XDFTOOL", "xdftool"))
    args = parser.parse_args()
    try:
        if args.make_refined_adf:
            build_refined_adf(args.make_refined_adf, args.copperline_ctl, args.xdftool)
        else:
            run(root, args.xdms, args.compat, args.original_adf)
            if args.prepare_refined:
                prepare_scrolltext(root)
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as err:
        parser.exit(1, f"analyze-musicmix: {err}\n")


if __name__ == "__main__":
    main()
