"""شعار حاسبة البلوت: ثلاث أوراق لعب مروحية، الأمامية آس قلب، على خلفية بنفسجية.

الاستعمال:
  python3 tools/baloot_logo.py apps/baloot
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

FONT = pathlib.Path(__file__).parent.parent / 'packages/app_core/assets/fonts/Tajawal-ExtraBold.ttf'
RED = (224, 49, 49, 255)
DARK = (43, 29, 92, 255)


def heart(d, cx, cy, r, fill):
    d.ellipse((cx - r, cy - r * .9, cx, cy + r * .1), fill=fill)
    d.ellipse((cx, cy - r * .9, cx + r, cy + r * .1), fill=fill)
    d.polygon([(cx - r * .97, cy - r * .25), (cx + r * .97, cy - r * .25), (cx, cy + r * 1.05)], fill=fill)


def card(w, h, front, mono):
    im = Image.new('RGBA', (int(w + 8), int(h + 8)), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    white = (255, 255, 255, 255)
    d.rounded_rectangle((4, 4, 4 + w, 4 + h), radius=w * .14, fill=white if (front or mono) else (226, 218, 255, 255))
    if front:
        ink = (0, 0, 0, 0) if mono else RED
        heart(d, 4 + w / 2, 4 + h * .52, w * .26, ink)
        font = ImageFont.truetype(str(FONT), int(w * .3))
        d.text((4 + w * .1, 4 + h * .04), 'A', font=font, fill=ink)
    elif not mono:
        d.rounded_rectangle((4 + w * .1, 4 + h * .07, 4 + w * .9, 4 + h * .93), radius=w * .08, outline=(112, 72, 232, 255), width=max(2, int(w * .04)))
    return im


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    u = S * scale
    w, h = u * .62, u * .88
    cx, cy = S / 2, S / 2 + u * .06
    for ang, dx, front in ((24, -u * .26, False), (-24, u * .26, False), (0, 0, True)):
        c = card(w, h, front, mono).rotate(ang, expand=True, resample=Image.BICUBIC)
        pos = (int(cx + dx - c.width / 2), int(cy - c.height / 2))
        if not mono:
            sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
            sh.paste((0, 0, 0, 90), (pos[0], pos[1] + int(S * .015)), c)
            out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .018)))
        out.alpha_composite(c, pos)
    return out


def gradient(size, color):
    top, bottom = (132, 94, 247), (43, 29, 92)
    g = Image.new('RGB', (size, size))
    px = g.load()
    for y in range(size):
        for x in range(size):
            k = (x * .3 + y) / (1.3 * (size - 1))
            px[x, y] = tuple(round(a + (b - a) * k) for a, b in zip(top, bottom))
    return g


if __name__ == '__main__':
    app = pathlib.Path(sys.argv[1])
    make_icons.glyph_layer = lambda size, glyph, scale, shadow=True, color=None: layer(size, scale, mono=not shadow)
    make_icons.gradient = gradient
    make_icons.make(app, '#7048E8', 0)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    big = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
    big.paste(gradient(256, None).resize((1024, 1024)), (0, 0), mask)
    big.alpha_composite(layer(1024, 0.62))
    big.resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
