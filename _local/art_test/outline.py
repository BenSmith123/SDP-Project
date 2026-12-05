import sys
from PIL import Image, ImageFilter
S = sys.argv[1]
ink = (20, 24, 40, 255)
bg = Image.new('RGBA', (900, 330), (120, 170, 210, 255))
x = 10
for name in ['blob', 'player']:
    big = Image.open(f'{S}/out/{name}_4x.png')
    pad = 12
    canvas = Image.new('RGBA', (big.width + pad*2, big.height + pad*2), (0,0,0,0)); canvas.alpha_composite(big, (pad, pad))
    a = canvas.getchannel('A').point(lambda v: 255 if v > 40 else 0)
    ring = a.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(0.8))  # ~2 px at 1x
    out = Image.new('RGBA', canvas.size, ink); out.putalpha(ring); out.alpha_composite(canvas)
    out.save(f'{S}/out/{name}_outlined_4x.png')
    small = out.resize((out.width//4, out.height//4), Image.LANCZOS); small.save(f'{S}/out/{name}_outlined_1x.png')
    z3 = small.resize((small.width*3, small.height*3), Image.NEAREST)
    bg.alpha_composite(z3, (x, 10)); x += z3.width + 20
    bg.alpha_composite(out, (x, 10)); x += out.width + 30
bg.save(f'{S}/out/outlined.png')
