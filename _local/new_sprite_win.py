#!/usr/bin/env python
"""Windows twin of new_sprite.py - renders with resvg instead of cairosvg
(cairo's DLL isn't installable via pip on Windows).

usage: python _local/new_sprite_win.py <sprite_name> <folder_path> <size> <frame1.svg> [frame2.svg ...]
  folder_path e.g. folders/Sprites/projectiles.yy   (must already exist in the .yyp)

Origin is the centre. Frames render at size x size (10x + LANCZOS downscale,
padded square - resvg shrinks the canvas to the SVG's aspect instead of
letterboxing). Files are written LF/no-BOM to match the IDE. Run from the
project root. Requires resvg.exe (%LOCALAPPDATA%/Programs/resvg) and Pillow.
"""
import os, re, subprocess, sys, tempfile, uuid
from pathlib import Path
from PIL import Image

name, folder_path, size = sys.argv[1], sys.argv[2], int(sys.argv[3])
svgs = sys.argv[4:]
folder_name = Path(folder_path).stem
d = Path("sprites") / name
layer = str(uuid.uuid4())
frames = [str(uuid.uuid4()) for _ in svgs]

resvg = Path(os.environ["LOCALAPPDATA"]) / "Programs" / "resvg" / "resvg.exe"

for frame, svg in zip(frames, svgs):
    (d / "layers" / frame).mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.gettempdir()) / f"{name}_{frame}.png"
    subprocess.run([str(resvg), "-w", str(size * 10), "-h", str(size * 10), svg, str(tmp)], check=True)
    render = Image.open(tmp).convert("RGBA")
    canvas = Image.new("RGBA", (size * 10, size * 10), (0, 0, 0, 0))
    canvas.paste(render, ((canvas.width - render.width) // 2, (canvas.height - render.height) // 2))
    img = canvas.resize((size, size), Image.LANCZOS)
    img.save(d / f"{frame}.png")
    img.save(d / "layers" / frame / f"{layer}.png")

frame_entries = "".join(
    f'    {{"$GMSpriteFrame":"v1","%Name":"{f}","name":"{f}","resourceType":"GMSpriteFrame","resourceVersion":"2.0",}},\n'
    for f in frames)
keyframes = "".join(f'''            {{"$Keyframe<SpriteFrameKeyframe>":"","Channels":{{
                "0":{{"$SpriteFrameKeyframe":"","Id":{{"name":"{f}","path":"sprites/{name}/{name}.yy",}},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",}},
              }},"Disabled":false,"id":"{uuid.uuid4()}","IsCreationKey":false,"Key":{i}.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,}},
''' for i, f in enumerate(frames))
half = size // 2

yy = f'''{{
  "$GMSprite":"v2",
  "%Name":"{name}",
  "bboxMode":0,
  "bbox_bottom":{size-1},
  "bbox_left":0,
  "bbox_right":{size-1},
  "bbox_top":0,
  "collisionKind":1,
  "collisionTolerance":0,
  "DynamicTexturePage":false,
  "edgeFiltering":false,
  "For3D":false,
  "frames":[
{frame_entries}  ],
  "gridX":0,
  "gridY":0,
  "height":{size},
  "HTile":false,
  "layers":[
    {{"$GMImageLayer":"","%Name":"{layer}","blendMode":0,"displayName":"default","isLocked":false,"name":"{layer}","opacity":100.0,"resourceType":"GMImageLayer","resourceVersion":"2.0","visible":true,}},
  ],
  "name":"{name}",
  "nineSlice":null,
  "origin":4,
  "parent":{{
    "name":"{folder_name}",
    "path":"{folder_path}",
  }},
  "preMultiplyAlpha":false,
  "resourceType":"GMSprite",
  "resourceVersion":"2.0",
  "sequence":{{
    "$GMSequence":"v1",
    "%Name":"{name}",
    "autoRecord":true,
    "backdropHeight":768,
    "backdropImageOpacity":0.5,
    "backdropImagePath":"",
    "backdropWidth":1366,
    "backdropXOffset":0.0,
    "backdropYOffset":0.0,
    "events":{{
      "$KeyframeStore<MessageEventKeyframe>":"",
      "Keyframes":[],
      "resourceType":"KeyframeStore<MessageEventKeyframe>",
      "resourceVersion":"2.0",
    }},
    "eventStubScript":null,
    "eventToFunction":{{}},
    "length":{len(frames)}.0,
    "lockOrigin":false,
    "moments":{{
      "$KeyframeStore<MomentsEventKeyframe>":"",
      "Keyframes":[],
      "resourceType":"KeyframeStore<MomentsEventKeyframe>",
      "resourceVersion":"2.0",
    }},
    "name":"{name}",
    "playback":1,
    "playbackSpeed":30.0,
    "playbackSpeedType":0,
    "resourceType":"GMSequence",
    "resourceVersion":"2.0",
    "showBackdrop":true,
    "showBackdropImage":false,
    "timeUnits":1,
    "tracks":[
      {{"$GMSpriteFramesTrack":"","builtinName":0,"events":[],"inheritsTrackColour":true,"interpolation":1,"isCreationTrack":false,"keyframes":{{"$KeyframeStore<SpriteFrameKeyframe>":"","Keyframes":[
{keyframes}          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>","resourceVersion":"2.0",}},"modifiers":[],"name":"frames","resourceType":"GMSpriteFramesTrack","resourceVersion":"2.0","spriteId":null,"trackColour":0,"tracks":[],"traits":0,}},
    ],
    "visibleRange":null,
    "volume":1.0,
    "xorigin":{half},
    "yorigin":{half},
  }},
  "swatchColours":null,
  "swfPrecision":0.5,
  "textureGroupId":{{
    "name":"Default",
    "path":"texturegroups/Default",
  }},
  "type":0,
  "VTile":false,
  "width":{size},
}}'''
with open(d / f"{name}.yy", "w", encoding="utf-8", newline="\n") as f:
    f.write(yy)

# register in the .yyp resources list (insert before the first sprite entry that sorts after it)
yyp = Path("SDPproject7.yyp")
s = yyp.read_text(encoding="utf-8")
entry = f'    {{"id":{{"name":"{name}","path":"sprites/{name}/{name}.yy",}},}},'
if name not in s:
    lines = s.split("\n")
    idx = next((i for i, l in enumerate(lines)
                if '"path":"sprites/' in l and re.search(r'"name":"([^"]+)"', l).group(1).lower() > name.lower()), None)
    if idx is None:
        idx = max(i for i, l in enumerate(lines) if '"path":"sprites/' in l) + 1
    lines.insert(idx, entry)
    with open(yyp, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
print(f"{name}: {len(frames)} frame(s) @ {size}px, registered")
