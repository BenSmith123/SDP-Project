#!/usr/bin/env python
"""Windows twin of make_sprite.py - renders with resvg instead of cairosvg
(cairo's DLL isn't installable via pip on Windows).

usage: python _local/make_sprite_win.py <sprite_name> <svg_path> <size>

Requires resvg.exe (%LOCALAPPDATA%/Programs/resvg) and Pillow on the system
python. Renders at 10x and downscales for clean edges. resvg shrinks the
canvas to the SVG's aspect ratio instead of letterboxing, so the render is
pasted centred onto a square canvas to match the cairosvg output. Overwrites
the frame PNG and its layers/ copy. Single-frame sprites only. Run from the
project root.
"""
import json, os, re, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

name, svg_path, size = sys.argv[1], sys.argv[2], int(sys.argv[3])
folder = Path("sprites") / name
yy = (folder / f"{name}.yy").read_text()

# .yy is JSON with trailing commas - strip them before parsing
data = json.loads(re.sub(r",(\s*[}\]])", r"\1", yy))
frame = data["frames"][0]["name"]
layer = data["layers"][0]["name"]

resvg = Path(os.environ["LOCALAPPDATA"]) / "Programs" / "resvg" / "resvg.exe"
tmp = Path(tempfile.gettempdir()) / f"{name}_render.png"
subprocess.run([str(resvg), "-w", str(size * 10), "-h", str(size * 10), svg_path, str(tmp)], check=True)

render = Image.open(tmp).convert("RGBA")
canvas = Image.new("RGBA", (size * 10, size * 10), (0, 0, 0, 0))
canvas.paste(render, ((canvas.width - render.width) // 2, (canvas.height - render.height) // 2))

img = canvas.resize((size, size), Image.LANCZOS)
img.save(folder / f"{frame}.png")
img.save(folder / "layers" / frame / f"{layer}.png")
print(f"{name}: {size}x{size} -> {frame}.png")
