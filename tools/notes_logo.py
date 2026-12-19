"""شعار مفكرتي: ورقتا ملاحظات متراكبتان، على الأمامية سطور وعلامة صح، مع دبوس، على خلفية وردية.

الاستعمال:
  python3 tools/notes_logo.py apps/notes
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

YELLOW = (255, 236, 153, 255)
ROSE = (214, 51, 108, 255)


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    u = S * scale
    cx, cy = S / 2, S / 2
    white = (255, 255, 255, 255)
    # الورقة الخلفية مائلة
    back = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    db = ImageDraw.Draw(back)
    w = u * .9
    db.rounded_rectangle((cx - w / 2, cy - w / 2, cx + w / 2, cy + w / 2), radius=u * .1, fill=(255, 255, 255, 150) if not mono else (255, 255, 255, 120))
    back = back.rotate(10, center=(cx, cy), resample=Image.BICUBIC)
    # الورقة الأمامية
    m = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    w2 = u * .86
    x0, y0 = cx - w2 / 2 - u * .04, cy - w2 / 2 + u * .02
    d.rounded_rectangle((x0, y0, x0 + w2, y0 + w2), radius=u * .09, fill=white if mono else YELLOW)
    line = (0, 0, 0, 0) if mono else (150, 110, 30, 255)
    lw = max(2, int(u * .045))
    for i, frac in enumerate((.38, .58, .78)):
        y = y0 + w2 * frac
        if i == 0:
            # علامة صح
            d.line((x0 + w2 * .14, y, x0 + w2 * .2, y + w2 * .06, x0 + w2 * .32, y - w2 * .07), fill=(0, 0, 0, 0) if mono else ROSE, width=lw, joint='curve')
            d.line((x0 + w2 * .42, y, x0 + w2 * .86, y), fill=line, width=lw)
        else:
            d.line((x0 + w2 * .14, y, x0 + w2 * (.86 if i == 1 else .62), y), fill=line, width=lw)
    # الدبوس
    px, py = x0 + w2 * .5, y0 + w2 * .02
    d.ellipse((px - u * .08, py - u * .08, px + u * .08, py + u * .08), fill=white if mono else ROSE)
    if not mono:
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        sh.paste((0, 0, 0, 100), (0, int(S * .02)), m)
        out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .02)))
    out.alpha_composite(back)
    out.alpha_composite(m)
    return out


def gradient(size, color):
    top, bottom = (240, 101, 149), (166, 30, 77)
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
    make_icons.make(app, '#D6336C', 0)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    big = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
    big.paste(gradient(256, None).resize((1024, 1024)), (0, 0), mask)
    big.alpha_composite(layer(1024, 0.62))
    big.resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
