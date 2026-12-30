#!/usr/bin/env python3
"""
LumusOT — Recolor Automático das 4 Ordens (Zero Créditos Extras)
Gera Umbra (esmeralda/obsidiana), Aether (safira/prata) e Terra (âmbar/musgo)
a partir dos sprites Idle e Walk da Ordem de Solis (64x64 RGBA prontos para Object Builder).
"""

import colorsys
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTFITS_DIR = ROOT / "client" / "sprites" / "outfits"
SOLIS_DIR = OUTFITS_DIR / "solis"
CARDINAL_DIRS = ["north", "south", "east", "west"]


def read_png_rgba(path: Path) -> tuple[int, int, bytearray]:
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"Arquivo não é PNG válido: {path}")

    pos = 8
    width = height = 0
    idat_chunks = []
    while pos < len(data):
        length = struct.unpack(">I", data[pos : pos + 4])[0]
        ctype = data[pos + 4 : pos + 8]
        cdata = data[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if ctype == b"IHDR":
            width, height, bit_depth, color_type, _, _, interlace = struct.unpack(">IIBBBBB", cdata)
            if bit_depth != 8 or color_type != 6 or interlace != 0:
                raise ValueError(f"PNG não suportado (esperado 8-bit RGBA): {path}")
        elif ctype == b"IDAT":
            idat_chunks.append(cdata)
        elif ctype == b"IEND":
            break

    raw = zlib.decompress(b"".join(idat_chunks))
    bpp = 4
    stride = width * bpp
    pixels = bytearray(height * stride)

    def paeth(a: int, b: int, c: int) -> int:
        p = a + b - c
        pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
        if pa <= pb and pa <= pc:
            return a
        return b if pb <= pc else c

    in_pos = 0
    for y in range(height):
        ftype = raw[in_pos]
        in_pos += 1
        row_start = y * stride
        prev_start = (y - 1) * stride
        for x in range(stride):
            val = raw[in_pos]
            in_pos += 1
            left = pixels[row_start + x - bpp] if x >= bpp else 0
            up = pixels[prev_start + x] if y > 0 else 0
            up_left = pixels[prev_start + x - bpp] if (y > 0 and x >= bpp) else 0
            if ftype == 0:
                recon = val
            elif ftype == 1:
                recon = (val + left) & 0xFF
            elif ftype == 2:
                recon = (val + up) & 0xFF
            elif ftype == 3:
                recon = (val + ((left + up) >> 1)) & 0xFF
            elif ftype == 4:
                recon = (val + paeth(left, up, up_left)) & 0xFF
            else:
                raise ValueError(f"Filtro PNG desconhecido: {ftype}")
            pixels[row_start + x] = recon

    return width, height, pixels


def write_png_rgba(path: Path, width: int, height: int, pixels: bytearray) -> None:
    def chunk(ctype: bytes, cdata: bytes) -> bytes:
        crc = zlib.crc32(ctype + cdata) & 0xFFFFFFFF
        return struct.pack(">I", len(cdata)) + ctype + cdata + struct.pack(">I", crc)

    stride = width * 4
    raw = bytearray()
    for y in range(height):
        raw.append(0)  # filter type 0 (None)
        raw.extend(pixels[y * stride : (y + 1) * stride])

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    out = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
        + chunk(b"IEND", b"")
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(out)


def pad_to_64(width: int, height: int, pixels: bytearray) -> tuple[int, int, bytearray]:
    if width == 64 and height == 64:
        return width, height, pixels
    out = bytearray(64 * 64 * 4)
    ox = (64 - width) // 2
    oy = (64 - height) // 2
    for y in range(height):
        src_row = y * width * 4
        dst_row = ((y + oy) * 64 + ox) * 4
        out[dst_row : dst_row + width * 4] = pixels[src_row : src_row + width * 4]
    return 64, 64, out


ORDER_PALETTES = {
    "umbra": {
        # Manto carmesim -> Esmeralda escuro / obsidiana
        "robe_h": 152 / 360.0,
        "robe_s_mul": 0.90,
        "robe_v_mul": 0.85,
        # Borda dourada -> Prata esverdeada / obsidiana clara
        "trim_h": 162 / 360.0,
        "trim_s_mul": 0.28,
        "trim_v_mul": 0.88,
    },
    "aether": {
        # Manto carmesim -> Safira vibrante
        "robe_h": 222 / 360.0,
        "robe_s_mul": 0.95,
        "robe_v_mul": 1.00,
        # Borda dourada -> Prata azulada brilhante
        "trim_h": 212 / 360.0,
        "trim_s_mul": 0.20,
        "trim_v_mul": 1.05,
    },
    "terra": {
        # Manto carmesim -> Âmbar / ocre dourado quente (100% distinto do esmeralda de Umbra)
        "robe_h": 35 / 360.0,
        "robe_s_mul": 0.90,
        "robe_v_mul": 0.96,
        # Borda dourada -> Verde musgo claro
        "trim_h": 110 / 360.0,
        "trim_s_mul": 0.72,
        "trim_v_mul": 0.85,
    },
}


def recolor_pixels(pixels: bytearray, palette: dict) -> bytearray:
    out = bytearray(pixels)
    for i in range(0, len(out), 4):
        a = out[i + 3]
        if a < 10:
            continue
        r, g, b = out[i] / 255.0, out[i + 1] / 255.0, out[i + 2] / 255.0
        h, s, v = colorsys.rgb_to_hsv(r, g, b)

        # 1. Manto carmesim/bordô/vinho de Solis (evita pele 15-35° e marrom das botas)
        is_crimson = (h >= 305 / 360.0 or h <= 8 / 360.0) and s >= 0.32 and v >= 0.14
        # 2. Borda dourada/amarela viva do manto (evita pele/madeira com saturação menor)
        is_gold_trim = (38 / 360.0 <= h <= 60 / 360.0) and s >= 0.62 and v >= 0.55

        if is_crimson:
            nh = palette["robe_h"]
            ns = min(1.0, s * palette["robe_s_mul"])
            nv = min(1.0, v * palette["robe_v_mul"])
            nr, ng, nb = colorsys.hsv_to_rgb(nh, ns, nv)
            out[i] = int(round(nr * 255))
            out[i + 1] = int(round(ng * 255))
            out[i + 2] = int(round(nb * 255))
        elif is_gold_trim:
            nh = palette["trim_h"]
            ns = min(1.0, s * palette["trim_s_mul"])
            nv = min(1.0, v * palette["trim_v_mul"])
            nr, ng, nb = colorsys.hsv_to_rgb(nh, ns, nv)
            out[i] = int(round(nr * 255))
            out[i + 1] = int(round(ng * 255))
            out[i + 2] = int(round(nb * 255))

    return out


def main() -> None:
    count = 0
    for order_name, palette in ORDER_PALETTES.items():
        order_dir = OUTFITS_DIR / order_name

        # Idle (4 direções cardeais, centralizadas em 64x64)
        for d in CARDINAL_DIRS:
            src = SOLIS_DIR / "Idle" / "rotations" / f"{d}.png"
            if src.exists():
                w, h, px = read_png_rgba(src)
                w, h, px = pad_to_64(w, h, px)
                recolored = recolor_pixels(px, palette)
                write_png_rgba(order_dir / "Idle" / f"{d}.png", w, h, recolored)
                count += 1

        # Walk (4 direções cardeais, 64x64)
        for d in CARDINAL_DIRS:
            walk_dir = SOLIS_DIR / "Walk" / d
            if not walk_dir.exists():
                continue
            for frame in sorted(walk_dir.glob("*.png")):
                w, h, px = read_png_rgba(frame)
                w, h, px = pad_to_64(w, h, px)
                recolored = recolor_pixels(px, palette)
                write_png_rgba(order_dir / "Walk" / d / frame.name, w, h, recolored)
                count += 1

    print(f"GERADOS: {count} sprites 64x64 RGBA para Umbra, Aether e Terra!")


if __name__ == "__main__":
    main()
