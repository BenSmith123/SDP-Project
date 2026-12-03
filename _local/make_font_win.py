"""Bake a GameMaker font asset (atlas PNG + glyph table in the .yy) from a TTF.

    python _local/make_font_win.py <font_name> <size_pt> [ttf_path]

Run from the project root. The font folder fonts/<font_name>/ must already hold
<font_name>.yy; the TTF defaults to the LilitaOne-Regular.ttf in that folder.
Igor does NOT regenerate glyphs from an included TTF at build time: a .yy with an
empty "glyphs" table draws whatever PNG sits next to it, at that PNG's size. So
every font here is baked up front with Pillow (FreeType) and includeTTF is off.
"""
import json
import math
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFont

CHARS = list(range(32, 128)) + [9647]  # printable ASCII + the GM "missing glyph" box
PAD = 2


def bake(name, size_pt, ttf_path):
    folder = os.path.join("fonts", name)
    yy_path = os.path.join(folder, f"{name}.yy")
    px = size_pt * 96 / 72  # GameMaker point size -> pixels at 96 dpi
    font = ImageFont.truetype(ttf_path, size=round(px))
    ascent, descent = font.getmetrics()
    line_h = ascent + descent

    # measure every glyph cell: width = advance or right overhang, whichever is wider
    cells = []
    for code in CHARS:
        ch = chr(code)
        try:
            adv = font.getlength(ch)
            left, top, right, bottom = font.getbbox(ch, anchor="ls")
        except Exception:
            continue
        w = max(math.ceil(adv), right, 1)
        cells.append((code, w, round(adv)))

    # pack rows into a power-of-two atlas
    atlas_w = 256
    while True:
        x = y = PAD
        row_h = line_h
        ok = True
        for _, w, _ in cells:
            if x + w + PAD > atlas_w:
                x = PAD
                y += row_h + PAD
            x += w + PAD
        atlas_h = 1 << math.ceil(math.log2(y + row_h + PAD))
        if atlas_h <= atlas_w * 2:
            break
        atlas_w *= 2

    img = Image.new("RGBA", (atlas_w, atlas_h), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)
    glyphs = {}
    x = y = PAD
    for code, w, shift in cells:
        if x + w + PAD > atlas_w:
            x = PAD
            y += line_h + PAD
        # baseline sits at y + ascent; anchor "ls" = left, baseline
        draw.text((x, y + ascent), chr(code), font=font, fill=(255, 255, 255, 255), anchor="ls")
        glyphs[str(code)] = {"character": code, "h": line_h, "offset": 0, "shift": shift, "w": w, "x": x, "y": y}
        x += w + PAD

    img.save(os.path.join(folder, f"{name}.png"))

    # rewrite the .yy: glyph table, metrics, no TTF dependency
    yy = open(yy_path, encoding="utf-8").read()
    glyph_lines = "".join(
        '    "%s":{"character":%d,"h":%d,"offset":%d,"shift":%d,"w":%d,"x":%d,"y":%d,},\n'
        % (k, g["character"], g["h"], g["offset"], g["shift"], g["w"], g["x"], g["y"])
        for k, g in sorted(glyphs.items(), key=lambda kv: int(kv[0]))
    )
    yy = re.sub(r'"glyphs":\{.*?\n  \},', '"glyphs":{\n' + glyph_lines + "  },", yy, flags=re.S)
    yy = re.sub(r'"ascender":\d+', f'"ascender":{ascent}', yy)
    yy = re.sub(r'"lineHeight":\d+', f'"lineHeight":{line_h}', yy)
    yy = re.sub(r'"size":[0-9.]+', f'"size":{size_pt}.0', yy)
    yy = re.sub(r'"includeTTF":(true|false)', '"includeTTF":false', yy)
    yy = re.sub(r'"regenerateBitmap":(true|false)', '"regenerateBitmap":false', yy)
    yy = re.sub(r'"TTFName":"[^"]*"', '"TTFName":""', yy)
    open(yy_path, "w", encoding="utf-8", newline="\n").write(yy)
    print(f"{name}: {size_pt}pt -> {round(px)}px, line {line_h}, atlas {atlas_w}x{atlas_h}, {len(glyphs)} glyphs")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)
    font_name = sys.argv[1]
    size = float(sys.argv[2])
    size = int(size) if size.is_integer() else size
    ttf = sys.argv[3] if len(sys.argv) > 3 else os.path.join("fonts", font_name, "LilitaOne-Regular.ttf")
    bake(font_name, size, ttf)
