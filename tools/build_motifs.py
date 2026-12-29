#!/usr/bin/env python3
"""Turns tools/motifs/*.txt into the ground patterns of the Kilim look.

One character is one cell: `#` stands out from the ground, `:` is the filling inside a
motif and `.` is plain ground. The drawing repeats in both directions.
"""

import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
# Read by kilim.frag: 0.5 is the ground, 1 a full step away from it.
LEVELS = {"#": 255, ".": 128, ":": 77}


def png(rows):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    header = struct.pack(">IIBBBBB", len(rows[0]), len(rows), 8, 0, 0, 0, 0)
    pixels = b"".join(b"\0" + bytes(LEVELS[c] for c in row) for row in rows)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(pixels, 9)) + chunk(b"IEND", b"")


for source in sorted((ROOT / "tools" / "motifs").glob("*.txt")):
    rows = source.read_text().split()
    assert len({len(row) for row in rows}) == 1, f"{source.name}: rows differ in length"
    target = ROOT / "contents" / "textures" / f"motif-{source.stem}.png"
    target.write_bytes(png(rows))
    print(f"{target.name}: {len(rows[0])} x {len(rows)}")
