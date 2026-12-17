#!/usr/bin/env python3
"""Write the 1024x1024 opaque App Store icon. Re-run from the repo root."""

import struct
import zlib
from pathlib import Path

SIZE = 1024


def pixel(x: int, y: int) -> tuple[int, int, int]:
    t = y / (SIZE - 1)
    top = (27, 42, 84)
    bottom = (18, 28, 58)
    r = int(top[0] + (bottom[0] - top[0]) * t)
    g = int(top[1] + (bottom[1] - top[1]) * t)
    b = int(top[2] + (bottom[2] - top[2]) * t)

    cx, cy, radius = SIZE * 0.50, SIZE * 0.50, SIZE * 0.30
    dx, dy = x - cx, y - cy
    dist = (dx * dx + dy * dy) ** 0.5
    ring = abs(dist - radius)
    if ring < SIZE * 0.018:
        edge = 1 - ring / (SIZE * 0.018)
        return blend((r, g, b), (232, 238, 255), edge)

    if inside_plane(x, y):
        return (244, 247, 255)
    return (r, g, b)


def inside_plane(x: int, y: int) -> bool:
    # A paper plane pointing up and to the right, in icon pixels.
    nose = (700, 330)
    left = (330, 470)
    tail = (430, 700)
    fold = (470, 500)
    return point_in_triangle((x, y), nose, left, fold) or point_in_triangle((x, y), nose, fold, tail)


def point_in_triangle(p, a, b, c) -> bool:
    def sign(p1, p2, p3):
        return (p1[0] - p3[0]) * (p2[1] - p3[1]) - (p2[0] - p3[0]) * (p1[1] - p3[1])

    d1 = sign(p, a, b)
    d2 = sign(p, b, c)
    d3 = sign(p, c, a)
    has_neg = d1 < 0 or d2 < 0 or d3 < 0
    has_pos = d1 > 0 or d2 > 0 or d3 > 0
    return not (has_neg and has_pos)


def blend(base, ink, amount):
    amount = max(0.0, min(1.0, amount))
    return tuple(int(base[i] + (ink[i] - base[i]) * amount) for i in range(3))


def write_png(path: Path) -> None:
    raw = bytearray()
    for y in range(SIZE):
        raw.append(0)
        for x in range(SIZE):
            raw.extend(pixel(x, y))
    compressed = zlib.compress(bytes(raw), 9)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    path.write_bytes(png)


if __name__ == "__main__":
    destination = Path(__file__).resolve().parents[1] / "PipelineStarter" / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
    write_png(destination)
    print(f"Wrote {destination} ({destination.stat().st_size} bytes)")
