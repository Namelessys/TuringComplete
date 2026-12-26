#!/usr/bin/env python3
"""Turn a PNG into a packed hex bytemap for a console/CPU.

Usage:
    python3 png_to_bytemap.py <image.png> [options]

Options:
    --res WxH        scale the image to WxH first (nearest neighbour)
    --rgb            R, G, B            3 bytes per pixel
    --rgbp           R, G, B, P         4 bytes per pixel (P = 0x00)
    --rrrgggbb       RRRGGGBB           1 byte per pixel   (default)
    --bits 8|16|32|64
                     join the bytes into 8/16/32/64-bit words (default 8)
    -o FILE, --output FILE
                     write to FILE (default: <image>_data.txt beside the image)
    -d               also dump the output to the terminal
    -h, --help       show this text

Options may be written with one or two dashes (--bits 16 or -bits 16) and
the value may also be glued on (--bits=16).

Bytes are joined in order: the first byte of a word is its most significant
one, so the bytes 0xAA, 0xFF at 16 bits become 0xAAFF.  Words print zero
padded to their full width.

The output starts with three header fields — the format id, the length of
the data section in bytes and the width — then the data block itself:

    pub sprite_type:
    U8 0x01 ; 2 = rrrgggbb, 3 = RGBP, 4 = RGB
    pub sprite_len:
    U32 0x000001E0 ; length
    pub sprite_width:
    U16 0x0020 ; width
    pub sprite_data:
    U8 0xE0, 0x1C, 0x03, ...

If the byte count is not a whole number of words the leftover bytes go on
following lines, in the largest type that fits them:

    pub sprite_data:
    U64 0xFFFFFFFFFFFFFFFF, 0xFFFFFFFFFFFFFFFF
    U16 0xFFF0
"""

import os
import sys
from PIL import Image

PAD = 0x00                      # the P in RGBP
MODES = {"rrrgggbb": 1, "rgb": 3, "rgbp": 4}          # bytes per pixel
TYPE_ID = {"rrrgggbb": 2, "rgbp": 3, "rgb": 4}        # the sprite_type value
TYPE_NAME = {2: "rrrgggbb", 3: "RGBP", 4: "RGB"}
BITS = (8, 16, 32, 64)
BLOCK_NAME = "pub sprite_data"

HELP = __doc__.strip()


def rgb_to_byte(r, g, b):
    """Pack 8-bit R, G, B into one RRRGGGBB byte."""
    r3 = r >> 5   # keep the top 3 bits  (0..7)
    g3 = g >> 5   # keep the top 3 bits  (0..7)
    b2 = b >> 6   # keep the top 2 bits  (0..3)
    return (r3 << 5) | (g3 << 2) | b2


def parse_resolution(text):
    """"32x24" -> (32, 24)"""
    w, _, h = text.lower().partition("x")
    if not w.isdigit() or not h.isdigit():
        raise ValueError(f"bad resolution {text!r}, expected WxH like 32x24")
    return int(w), int(h)


def parse_bits(text):
    """"64", "U64", "u64" -> 64"""
    t = text.upper().lstrip("U")
    if not t.isdigit() or int(t) not in BITS:
        raise ValueError(f"bad width {text!r}, expected 8, 16, 32 or 64")
    return int(t)


def pack_lines(raw, bits):
    """Cut the bytes into word-sized chunks.

    Returns a list of (type_bits, [int values]): the full-width words first,
    then any leftover bytes in the largest types that fit (32, 16, 8).
    """
    size = bits // 8
    lines = []

    full = len(raw) // size
    if full:
        lines.append((bits, [int.from_bytes(raw[i * size:(i + 1) * size], "big")
                             for i in range(full)]))

    rem = raw[full * size:]
    for tb in (32, 16, 8):
        wb = tb // 8
        while len(rem) >= wb:
            val = int.from_bytes(rem[:wb], "big")
            rem = rem[wb:]
            if lines and lines[-1][0] == tb:
                lines[-1][1].append(val)
            else:
                lines.append((tb, [val]))
    return lines


def format_block(lines, mode, nbytes, width):
    """The three header fields, then the data block."""
    tid = TYPE_ID[mode]
    out = [
        "pub sprite_type:",
        f"U8 0x{tid:02X} ; 2 = rrrgggbb, 3 = RGBP, 4 = RGB",
        "pub sprite_len:",
        f"U32 0x{nbytes:08X} ; length",
        "pub sprite_width:",
        f"U16 0x{width & 0xFFFF:04X} ; width",
        f"{BLOCK_NAME}:",
    ]
    for tb, values in lines:
        digits = tb // 4                       # hex digits per word
        body = ", ".join(f"0x{v:0{digits}X}" for v in values)
        out.append(f"U{tb} {body}")
    return "\n".join(out) + "\n"


def parse_args(argv):
    """Return a dict of settings.  Accepts -bits 8, --bits 8, -b 8, --bits=8."""
    opt = {"mode": "rrrgggbb", "bits": 8, "size": None,
           "path": None, "out": None, "dump": False}

    # normalise: option names lose their dashes, glued values become separate
    tokens = []
    for a in argv:
        if a.startswith("-") and "=" in a:
            k, _, v = a.lstrip("-").partition("=")
            tokens += [k, v]
        else:
            tokens.append(a)

    i = 0
    while i < len(tokens):
        a = tokens[i]
        key = a.lstrip("-").lower()
        if key in ("h", "help"):
            print(HELP)
            sys.exit(0)
        elif key in ("o", "output", "out"):
            i += 1
            opt["out"] = tokens[i]          # IndexError caught by caller
        elif key == "d":
            opt["dump"] = True
        elif key in ("bits", "b", "bit"):
            i += 1
            opt["bits"] = parse_bits(tokens[i])
        elif key in ("res", "r", "resolution"):
            i += 1
            opt["size"] = parse_resolution(tokens[i])
        elif key in MODES:
            opt["mode"] = key
        elif a.startswith("-") and not a[1:2].isdigit():
            raise ValueError(f"unknown option {a!r}")
        else:
            opt["path"] = a
        i += 1
    return opt


def main():
    try:
        opt = parse_args(sys.argv[1:])
    except IndexError:
        print("error: an option is missing its value", file=sys.stderr)
        sys.exit(1)
    except ValueError as e:
        print(f"error: {e}", file=sys.stderr)
        sys.exit(1)

    path = opt["path"]
    if path is None:
        print("usage: png_to_bytemap.py <image.png> [--res WxH] "
              "[--rgb | --rgbp] [--bits N] [-o FILE] [-d]", file=sys.stderr)
        sys.exit(1)
    if not os.path.isfile(path):
        print(f"error: no such file: {path}", file=sys.stderr)
        sys.exit(1)

    try:
        # .convert("RGB") throws away alpha and turns palette/grey into RGB.
        img = Image.open(path).convert("RGB")
    except Exception as e:
        print(f"error: cannot read {path}: {e}", file=sys.stderr)
        sys.exit(1)

    if opt["size"] is not None:
        img = img.resize(opt["size"], Image.NEAREST)

    mode, bits = opt["mode"], opt["bits"]
    w, h = img.size
    data = img.tobytes()                       # R G B R G B ...

    raw = bytearray()
    for i in range(0, len(data), 3):
        r, g, b = data[i], data[i + 1], data[i + 2]
        if mode == "rrrgggbb":
            raw.append(rgb_to_byte(r, g, b))
        else:
            raw.extend((r, g, b))
            if mode == "rgbp":
                raw.append(PAD)

    text = format_block(pack_lines(raw, bits), mode, len(raw), w)

    out_path = opt["out"] or os.path.splitext(path)[0] + "_data.txt"
    with open(out_path, "w") as f:
        f.write(text)

    print(f"{path}: {w}x{h} = {w * h} px, {len(raw)} bytes "
          f"({mode}) -> {out_path} [{bits}-bit]", file=sys.stderr)
    if opt["dump"]:
        print(text, end="")


if __name__ == "__main__":
    main()
