"""شعار إمساكية رمضان: هلال ذهبي وفانوس معلّق ونجمتان، على خلفية ليلية نيلية.

الاستعمال:
  python3 tools/imsakiya_logo.py apps/imsakiya
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

GOLD = (255, 200, 87, 255)
GOLD_DARK = (214, 150, 40, 255)
GLOW = (255, 226, 140, 255)


def star(d, cx, cy, r, fill):
    import math
    pts = []
    for i in range(10):
        rr = r if i % 2 == 0 else r * .45
        a = math.pi / 2 + i * math.pi / 5
        pts.append((cx + rr * math.cos(a), cy - rr * math.sin(a)))
    d.polygon(pts, fill=fill)


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    m = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    u = S * scale  # حجم الرسم
    cx, cy = S / 2, S / 2
    white = (255, 255, 255, 255)
    gold = white if mono else GOLD
    # الهلال: دائرة ناقص دائرة مزاحة
    r = u * .52
    moon = Image.new('L', (S, S), 0)
    dm = ImageDraw.Draw(moon)
    mx, my = cx - u * .12, cy - u * .02
    dm.ellipse((mx - r, my - r, mx + r, my + r), fill=255)
    dm.ellipse((mx - r + u * .26, my - r - u * .10, mx + r + u * .26, my + r - u * .10), fill=0)
    m.paste(gold, (0, 0), moon)
    # الفانوس معلّق من أعلى
    lx, top = cx + u * .30, cy - u * .62
    d.line((lx, top, lx, top + u * .22), fill=gold, width=max(2, int(u * .025)))
    body_top, body_bot = top + u * .30, top + u * .86
    w = u * .17
    d.polygon([(lx - w * .55, top + u * .22), (lx + w * .55, top + u * .22), (lx + w, body_top), (lx - w, body_top)], fill=gold)
    d.rounded_rectangle((lx - w, body_top, lx + w, body_bot), radius=w * .35, fill=gold)
    if not mono:
        d.rounded_rectangle((lx - w * .62, body_top + u * .05, lx + w * .62, body_bot - u * .05), radius=w * .25, fill=GLOW)
        d.line((lx, body_top + u * .05, lx, body_bot - u * .05), fill=GOLD_DARK, width=max(1, int(u * .018)))
    else:
        d.rounded_rectangle((lx - w * .62, body_top + u * .05, lx + w * .62, body_bot - u * .05), radius=w * .25, fill=(0, 0, 0, 0))
    d.polygon([(lx - w, body_bot), (lx + w, body_bot), (lx + w * .4, body_bot + u * .1), (lx - w * .4, body_bot + u * .1)], fill=gold)
    # نجمتان
    star(d, cx - u * .05, cy - u * .55, u * .07, white)
    star(d, cx + u * .55, cy + u * .32, u * .05, white)
    if not mono:
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        sh.paste((0, 0, 0, 120), (0, int(S * .02)), m)
        out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .02)))
    out.alpha_composite(m)
    return out


def gradient(size, color):
    top, bottom = (66, 92, 214), (16, 22, 64)
    g = Image.new('RGB', (size, size))
    px = g.load()
    for y in range(size):
        for x in range(size):
            k = (x * .3 + y) / (1.3 * (size - 1))
            px[x, y] = tuple(round(a + (b - a) * k) for a, b in zip(top, bottom))
    return g


if __name__ == '__main__':
    app = pathlib.Path(sys.argv[1])
    make_icons.glyph_layer = lambda size, glyph, scale, shadow=True, color=None: layer(size, scale * 1.0, mono=not shadow)
    make_icons.gradient = gradient
    make_icons.make(app, '#364FC7', 0)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    big = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    bg = gradient(256, None).resize((1024, 1024))
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
    big.paste(bg, (0, 0), mask)
    big.alpha_composite(layer(1024, 0.62))
    big.resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
