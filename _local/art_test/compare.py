import re, sys, io, resvg_py
from PIL import Image, ImageDraw
S, P = sys.argv[1], sys.argv[2]
def clean(src, dst):
    t = open(src).read()
    t = re.sub(r'<metadata>.*?</metadata>', '', t, flags=re.S)
    # drop the full-canvas white background rect
    t = re.sub(r'<path[^>]*fill="rgb\(255,255,255\)" d="M 0 0 L \d+ 0 L \d+ \d+ L 0 \d+ L 0 0 z"/>', '', t, count=1)
    open(dst, 'w').write(t)
    return t
def render(svg_text, w):
    png = resvg_py.svg_to_bytes(svg_string=svg_text, width=w)
    return Image.open(io.BytesIO(bytes(png))).convert('RGBA')
def fit(img, box_w, box_h):
    img = img.crop(img.getbbox())
    scale = min(box_w / img.width, box_h / img.height)
    return img, scale
def at_size(svg_text, box_w, box_h):
    big = render(svg_text, 2048)
    full_w = big.width
    cropped, scale = fit(big, box_w, box_h)
    # re-render from vector at the target scale, not a raster downscale
    small = render(svg_text, max(1, round(full_w * scale)))
    return small.crop(small.getbbox())
pieces = []
for name, bw, bh, cur in [('blob', 78, 50, 'spr_mob_blob_purple/ca9c9ca0-0920-4283-aae0-3dccc5552b54.png'),
                          ('player', 47, 67, 'spr_player_stand/1c0748c6-1d26-4b8f-afaf-f51bcf63b8c9.png')]:
    t = clean(f'{S}/dl/{name}.svg', f'{S}/out/{name}_clean.svg')
    g1 = at_size(t, bw, bh); g2 = at_size(t, bw*2, bh*2); g4 = at_size(t, bw*4, bh*4)
    curimg = Image.open(f'{P}/sprites/{cur}').convert('RGBA'); curimg = curimg.crop(curimg.getbbox())
    for img, tag in [(g1,'1x'),(g2,'2x'),(g4,'4x')]: img.save(f'{S}/out/{name}_{tag}.png')
    pieces.append((name, curimg, g1, g2, g4))
r1 = Image.open(f'{S}/dl/blob_r1.png').convert('RGBA'); r1 = r1.crop(r1.getbbox())
r1_1x = r1.resize((78, round(78*r1.height/r1.width)), Image.LANCZOS)
# sheet: game-size row shown at 3x nearest (what a 2-3x scaled screen shows), plus native 4x renders
bg = (120, 170, 210, 255)
sheet = Image.new('RGBA', (1400, 900), bg); d = ImageDraw.Draw(sheet)
def put(img, x, y, zoom=1, label=''):
    im = img.resize((img.width*zoom, img.height*zoom), Image.NEAREST) if zoom > 1 else img
    sheet.alpha_composite(im, (x, y)); d.text((x, y-14), label, fill=(0,0,0,255))
y = 30
for name, cur, g1, g2, g4 in pieces:
    x = 20
    put(cur, x, y, 3, f'{name} current (3x zoom)'); x += cur.width*3 + 40
    if name == 'blob': put(r1_1x, x, y, 3, 'round1 pixel (3x zoom)'); x += r1_1x.width*3 + 40
    put(g1, x, y, 3, 'vector at game size (3x zoom)'); x += g1.width*3 + 40
    put(g4, x, y, 1, 'vector rendered 4x'); 
    y += max(g4.height, cur.height*3) + 60
sheet.save(f'{S}/out/compare.png')
print([(p[0], p[2].size, p[3].size) for p in pieces])
