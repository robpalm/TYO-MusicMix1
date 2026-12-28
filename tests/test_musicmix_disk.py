import importlib.util
import json
import shutil
import subprocess
from pathlib import Path
import struct
import tempfile
import unittest

spec = importlib.util.spec_from_file_location(
    "musicmix", Path(__file__).resolve().parents[1] / "tools/analyze-musicmix.py"
)
musicmix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(musicmix)


class DiskTests(unittest.TestCase):
    @unittest.skipUnless(shutil.which("vasmm68k_mot") and shutil.which("vlink"),
                         "68000 assembler and linker required")
    def test_splash_bitplanes_are_explicit_in_linked_hunk(self):
        root = Path(__file__).resolve().parents[1]
        tasks = json.loads((root / ".vscode/tasks.json").read_text())["tasks"]
        build = next(task for task in tasks if task["label"] == "Amiga: Build")
        flags = build["args"][:build["args"].index("-o")]
        # The real splash module ends its initialized Chip RAM hunk with zeros.
        # Reproduce the linker boundary independently of generated disk resources.
        with tempfile.TemporaryDirectory() as directory:
            work = Path(directory)
            source = work / "splash.s"
            source.write_text('        section splash_test,code\n'
                              '        include "src/splash.s"\n')
            obj = work / "splash.o"
            exe = work / "Splash"
            subprocess.run(["vasmm68k_mot", "-m68000", "-Fhunk", "-no-opt",
                            "-o", str(obj), str(source)], cwd=root, check=True,
                           capture_output=True)
            subprocess.run(["vlink", *flags, "-o", str(exe), str(obj)],
                           cwd=root, check=True, capture_output=True)
            planes = b"".join((root / f"assets/display/splash-plane-{i}.bin").read_bytes()
                              for i in range(3))
            self.assertEqual(len(planes), 3 * 40 * 256)
            self.assertIn(planes, exe.read_bytes())

    def test_scrolltext_accepts_ascii_and_adds_terminator(self):
        self.assertEqual(musicmix.encode_scrolltext(b"  HELLO  \r\nWORLD!\n"),
                         b"  HELLO   WORLD!\xff")
        for text in (b"", b"\r\n", b"lowercase", b"TEST\xff", b"NO\tTABS"):
            with self.subTest(text=text), self.assertRaises(ValueError):
                musicmix.encode_scrolltext(text)

    def test_rebuild_uses_edited_scrolltext_without_overwriting_source(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "assets").mkdir()
            (root / "build").mkdir()
            source = root / "assets" / "scrolltext.txt"
            output = root / "build" / "scrolltext.bin"
            musicmix.write_unchanged(source, b"ORIGINAL\n", preserve_existing=True)
            musicmix.prepare_scrolltext(root)
            self.assertEqual(output.read_bytes(), b"ORIGINAL\xff")
            source.write_bytes(b"EDITED\n")
            musicmix.write_unchanged(source, b"ORIGINAL\n", preserve_existing=True)
            musicmix.prepare_scrolltext(root)
            self.assertEqual(source.read_bytes(), b"EDITED\n")
            self.assertEqual(output.read_bytes(), b"EDITED\xff")

    def test_boot_checksum_end_around_carry(self):
        block = struct.pack(">III", 0xFFFFFFFF, 0x1, 0xFFFFFFFE) + bytes(1012)
        self.assertEqual(musicmix.boot_checksum(block), 0xFFFFFFFF)
        with self.assertRaises(ValueError):
            musicmix.boot_checksum(block[:-1])

    def test_descriptor_bounds_and_alignment(self):
        img = bytearray(2048)
        struct.pack_into(">III", img, 0, 512, 0x7FF00, 512)
        self.assertEqual(musicmix.read_descriptor(img, 0), (512, 0x7FF00, 512))
        struct.pack_into(">III", img, 0, 512, 0x10000, 2048)
        with self.assertRaises(ValueError):
            musicmix.read_descriptor(img, 0)
        struct.pack_into(">III", img, 0, 512, 0x10000, 1)
        with self.assertRaises(ValueError):
            musicmix.read_descriptor(img, 0)

    def test_compat_patch_no_unrelated_bytes(self):
        adf = bytearray(musicmix.ADF_SIZE)
        p = musicmix.PATCH_OFFSET
        adf[p:p+6] = musicmix.OLD_INSTRUCTION
        with self.assertRaises(ValueError):
            musicmix.compatible(adf)
        adf[0x55886:0x5588C] = bytes.fromhex("23c00006a004")
        with self.assertRaises(ValueError):
            musicmix.compatible(adf)
        struct.pack_into(">III", adf, musicmix.F3_DESCRIPTOR, 0x10800, 0x70000, 0x76400)
        adf[0x76400 + 0xF400] = 1
        with self.assertRaises(ValueError):
            musicmix.compatible(adf)
        adf[0x76400 + 0xF400] = 0
        compat = musicmix.compatible(adf)
        self.assertEqual(musicmix.boot_checksum(compat[:1024]), 0xFFFFFFFF)
        self.assertEqual(struct.unpack_from(">I", compat, musicmix.F3_DESCRIPTOR)[0], 0xF400)
        changes = {i for i in range(len(adf)) if adf[i] != compat[i]}
        self.assertLessEqual(changes, {*range(4, 8), *range(0x2DA, 0x2DE), *range(p, p+6)})
        self.assertEqual(adf[p+6:], compat[p+6:])
        self.assertEqual(compat[p:p+6], musicmix.NEW_INSTRUCTION)
        self.assertEqual(adf[p:p+6], musicmix.OLD_INSTRUCTION)

    def test_soundtracker_header_and_prefix_agree(self):
        song = bytearray(600 + 1024 + 8)
        song[:4] = b"test"
        song[470] = 1
        struct.pack_into(">H", song, 42, 4)
        prefix = struct.pack(">16I", 600 + 1024, 8, *([0] * 14))
        score, info = musicmix.soundtracker_score(prefix + song)
        self.assertEqual(score, song)
        self.assertEqual(info, dict(title="test", orders=1, patterns=1,
                                    instruments=1, sample_bytes=8))
        with self.assertRaises(ValueError):
            musicmix.soundtracker_score(prefix + song[:-1])

    def test_music_pack_tracks_use_bounded_nonoverlapping_entries(self):
        pack = musicmix.music_pack({1: b"first", 8: b"last"})
        self.assertEqual(pack[:8], b"TYOM\x00\x00\x00\x01")
        self.assertEqual(struct.unpack_from(">II", pack, 8), (72, 5))
        self.assertEqual(pack[16:64], bytes(48))
        self.assertEqual(struct.unpack_from(">II", pack, 64), (77, 4))
        self.assertEqual(pack[72:], b"firstlast")

    def test_audited_replay_map_rejects_mismatched_bytes(self):
        image = struct.pack(">II", 0x30100, 0)
        result = musicmix.prepare_replay_image(image, [(0, 0x30100, 4)])
        self.assertEqual(result, struct.pack(">HHII", 1, 0, 4, 0))
        for field in [(1, 0x30100, 4), (0, 0x30101, 4), (0, 0x30100, 5)]:
            with self.assertRaises(ValueError):
                musicmix.prepare_replay_image(image, [field])

    def test_output_is_idempotent_and_never_replaces(self):
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "output"
            musicmix.write_unchanged(output, b"a")
            musicmix.write_unchanged(output, b"a")
            with self.assertRaises(ValueError):
                musicmix.write_unchanged(output, b"b")
            self.assertEqual(output.read_bytes(), b"a")
