"""Turn the round 1 Scenario blob (asset_3wMUbsv6AyBfbebV4ifn2FPz, 320x208 PNG) into a game sprite.
usage: python blob_r1_sprite.py <in.png> <out.png> <width>
Fixes the raw output: near-opaque alpha (~253) and semi-transparent highlights that show as holes."""
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
src, dst, width = sys.argv[1], sys.argv[2], int(sys.argv[3])
im = Image.open(src).convert('RGBA')
im = im.crop(im.getchannel('A').point(lambda v: 255 if v > 40 else 0).getbbox())
alpha = im.getchannel('A')
solid = alpha.point(lambda v: 255 if v > 40 else 0)
# fill interior holes: flood the outside from a padded corner, everything not reached is inside
pad = Image.new('L', (im.width + 2, im.height + 2), 0); pad.paste(solid, (1, 1))
ImageDraw.floodfill(pad, (0, 0), 128)
inside = pad.crop((1, 1, im.width + 1, im.height + 1)).point(lambda v: 0 if v == 128 else 255)
core = inside.filter(ImageFilter.MinFilter(7))  # keep the anti-aliased rim, make the rest opaque
# semi-transparent highlights composite over a light mint so they stay light instead of becoming holes
under = Image.new('RGBA', im.size, (205, 245, 230, 255))
flat = Image.alpha_composite(under, im)
out = Image.composite(flat, im, core)
out.putalpha(ImageChops.lighter(core, alpha.point(lambda v: 255 if v >= 240 else v)))
height = round(out.height * width / out.width)
out.resize((width, height), Image.LANCZOS).save(dst)
print(width, height)
