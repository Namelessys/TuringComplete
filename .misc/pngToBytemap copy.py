#!/usr/bin/env python3
"""Turn a PNG into a flat list of pixels for a console/CPU bytemap.

Usage:   python3 png_to_bytemap.py <image.png> [WxH] [--rgbp | --rgb]
Examples:
    python3 png_to_bytemap.py sprite.png             # 1 byte per pixel
    python3 png_to_bytemap.py sprite.png 32x24       # scale to 32x24 first
    python3 png_to_bytemap.py sprite.png --rgb       # R, G, B   (3 bytes)
    python3 png_to_bytemap.py sprite.png --rgbp      # R, G, B, P (4 bytes)

Output modes:

    RRRGGGBB   1 byte per pixel (default)
               3 bits red, 3 bits green, 2 bits blue -> 256 colours
    RGB        3 bytes per pixel, full 8 bits each
               R, G, B
    RGBP       4 bytes per pixel, full 8 bits each
               R, G, B then a 0x00 padding byte

Everything is printed as hex on a single line, comma separated.
The image size, value count and mode are printed to stderr.
"""

import sys
from PIL import Image

PAD = 0x00  # the P in RGBP
MODES = {
    "rrrgggbb": 1,
    "rgb": 3,
    "rgbp": 4,
}


def rgb_to_byte(r, g, b):
    """Pack 8-bit R, G, B into one RRRGGGBB byte."""
    r3 = r >> 5   # keep the top 3 bits  (0..7)
    g3 = g >> 5   # keep the top 3 bits  (0..7)
    b2 = b >> 6   # keep the top 2 bits  (0..3)
    return (r3 << 5) | (g3 << 2) | b2


def parse_resolution(text):
    """"32x24" -> (32, 24)"""
    w, _, h = text.lower().partition("x")
    return int(w), int(h)


def main():
    mode = "rrrgggbb"
    size = None
    path = None

    for a in sys.argv[1:]:
        if a.lstrip("-").lower() in MODES:
            mode = a.lstrip("-").lower()
        elif a in ("-h", "--help"):
            print(__doc__.strip())
            return
        elif "x" in a.lower() and a[0].isdigit():
            size = parse_resolution(a)
        else:
            path = a

    if path is None:
        print("usage: png_to_bytemap.py <image.png> [WxH] "
              "[--rgb | --rgbp]")
        sys.exit(1)

    # .convert("RGB") throws away alpha and turns palette/greyscale into RGB.
    img = Image.open(path).convert("RGB")
    if size is not None:
        img = img.resize(size, Image.NEAREST)

    w, h = img.size
    per_pixel = MODES[mode]
    print(f"{path}: {w}x{h} = {w * h} pixels -> {w * h * per_pixel} values "
          f"({mode})", file=sys.stderr)

    # tobytes() gives one RGB triple per pixel, row by row: R G B R G B ...
    data = img.tobytes()

    out = []
    for i in range(0, len(data), 3):
        r, g, b = data[i], data[i + 1], data[i + 2]
        if mode == "rrrgggbb":
            out.append(f"0x{rgb_to_byte(r, g, b):02X}")
        else:
            out.append(f"0x{r:02X}")
            out.append(f"0x{g:02X}")
            out.append(f"0x{b:02X}")
            if mode == "rgbp":
                out.append(f"0x{PAD:02X}")

    try:
        print(", ".join(out))
    except BrokenPipeError:
        pass  # e.g. piped into `head`


if __name__ == "__main__":
    main()
