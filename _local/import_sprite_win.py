#!/usr/bin/env python
"""Import a rendered single-frame sprite (PNG, e.g. a Deployables sprite folder
whose art has no SVG source) as a NEW SDP sprite, resized with LANCZOS.

usage: python _local/import_sprite_win.py <name> <folders/Sprites/....yy> <src.png | src sprite dir>
           [--height H | --width W | --scale S] [--origin bottom|top|centre]
           [--hover N] [--bbox auto|full|L,T,R,B] [--inset F]

Origin is bottom-centre (feet) by default; --hover N drops the origin N px
BELOW the image so the body draws hovering above its ground point (the mask
stays on the ground - all SDP mob checks are bbox-based). --bbox auto (default)
takes the alpha bounds and insets the sides and top by --inset (0.1) so the
mask hugs the body, not the spikes. Writes LF/no-BOM and registers the sprite
in the .yyp (sorted). Run from the project root. Requires Pillow.
"""
import re, sys, uuid
from pathlib import Path
from PIL import Image

args = sys.argv[1:]
name, folder_path, src = args[0], args[1], Path(args[2])
opts = {"--origin": "bottom", "--hover": "0", "--bbox": "auto", "--inset": "0.1"}
i = 3
while i < len(args):
    opts[args[i]] = args[i + 1]
    i += 2

if src.is_dir():
    yy_src = next(src.glob("*.yy"))
    frame = re.search(r'"frames":\[\s*\{[^}]*"name":"([^"]+)"', yy_src.read_text(encoding="utf-8")).group(1)
    src = src / f"{frame}.png"

img = Image.open(src).convert("RGBA")
w0, h0 = img.size
if "--height" in opts:
    scale = int(opts["--height"]) / h0
elif "--width" in opts:
    scale = int(opts["--width"]) / w0
else:
    scale = float(opts.get("--scale", "1"))
w, h = max(1, round(w0 * scale)), max(1, round(h0 * scale))
if (w, h) != (w0, h0):
    img = img.resize((w, h), Image.LANCZOS)

hover = int(opts["--hover"])
xo = w // 2
yo = {"bottom": h + hover, "top": 0, "centre": h // 2}[opts["--origin"]]

if opts["--bbox"] == "full":
    l, t, r, b = 0, 0, w - 1, h - 1
elif opts["--bbox"] == "auto":
    alpha = img.getchannel("A").point(lambda a: 255 if a > 32 else 0)
    l, t, r, b = alpha.getbbox()
    r -= 1; b -= 1
    inset = float(opts["--inset"])
    dx = round((r - l) * inset); dy = round((b - t) * inset)
    l += dx; r -= dx; t += dy
else:
    l, t, r, b = (int(v) for v in opts["--bbox"].split(","))

folder_name = Path(folder_path).stem
d = Path("sprites") / name
layer = str(uuid.uuid4())
frame = str(uuid.uuid4())
(d / "layers" / frame).mkdir(parents=True, exist_ok=True)
img.save(d / f"{frame}.png")
img.save(d / "layers" / frame / f"{layer}.png")

yy = f'''{{
  "$GMSprite":"v2",
  "%Name":"{name}",
  "bboxMode":2,
  "bbox_bottom":{b},
  "bbox_left":{l},
  "bbox_right":{r},
  "bbox_top":{t},
  "collisionKind":1,
  "collisionTolerance":0,
  "DynamicTexturePage":false,
  "edgeFiltering":false,
  "For3D":false,
  "frames":[
    {{"$GMSpriteFrame":"v1","%Name":"{frame}","name":"{frame}","resourceType":"GMSpriteFrame","resourceVersion":"2.0",}},
  ],
  "gridX":0,
  "gridY":0,
  "height":{h},
  "HTile":false,
  "layers":[
    {{"$GMImageLayer":"","%Name":"{layer}","blendMode":0,"displayName":"default","isLocked":false,"name":"{layer}","opacity":100.0,"resourceType":"GMImageLayer","resourceVersion":"2.0","visible":true,}},
  ],
  "name":"{name}",
  "nineSlice":null,
  "origin":9,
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
    "length":1.0,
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
            {{"$Keyframe<SpriteFrameKeyframe>":"","Channels":{{
                "0":{{"$SpriteFrameKeyframe":"","Id":{{"name":"{frame}","path":"sprites/{name}/{name}.yy",}},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",}},
              }},"Disabled":false,"id":"{uuid.uuid4()}","IsCreationKey":false,"Key":0.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,}},
          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>","resourceVersion":"2.0",}},"modifiers":[],"name":"frames","resourceType":"GMSpriteFramesTrack","resourceVersion":"2.0","spriteId":null,"trackColour":0,"tracks":[],"traits":0,}},
    ],
    "visibleRange":null,
    "volume":1.0,
    "xorigin":{xo},
    "yorigin":{yo},
  }},
  "swatchColours":null,
  "swfPrecision":0.5,
  "textureGroupId":{{
    "name":"Default",
    "path":"texturegroups/Default",
  }},
  "type":0,
  "VTile":false,
  "width":{w},
}}'''
with open(d / f"{name}.yy", "w", encoding="utf-8", newline="\n") as f:
    f.write(yy)

yyp = Path("SDPproject7.yyp")
s = yyp.read_text(encoding="utf-8")
entry = f'    {{"id":{{"name":"{name}","path":"sprites/{name}/{name}.yy",}},}},'
if f'"name":"{name}"' not in s:
    lines = s.split("\n")
    idx = next((i for i, l in enumerate(lines)
                if '"path":"sprites/' in l and re.search(r'"name":"([^"]+)"', l).group(1).lower() > name.lower()), None)
    if idx is None:
        idx = max(i for i, l in enumerate(lines) if '"path":"sprites/' in l) + 1
    lines.insert(idx, entry)
    with open(yyp, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
print(f"{name}: {w}x{h} origin=({xo},{yo}) bbox L{l} T{t} R{r} B{b} ({r-l+1}x{b-t+1}), registered")
