"""شعار القبلة ومواقيت الصلاة: الكعبة داخل حلقة بوصلة، مع إبرة تشير إليها، على خلفية فيروزية.

الاستعمال:
  python3 tools/qibla_logo.py apps/qibla
"""
import math
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

GOLD = (255, 200, 87, 255)
BLACK = (28, 28, 30, 255)


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    m = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    u = S * scale
    cx, cy = S / 2, S / 2
    white = (255, 255, 255, 255)
    # حلقة البوصلة
    R = u * .62
    d.ellipse((cx - R, cy - R, cx + R, cy + R), outline=white, width=max(2, int(u * .07)))
    for i in range(8):
        a = i * math.pi / 4
        r1, r2 = R * .80, R * (.66 if i % 2 == 0 else .72)
        d.line((cx + r1 * math.sin(a), cy - r1 * math.cos(a), cx + r2 * math.sin(a), cy - r2 * math.cos(a)), fill=white, width=max(2, int(u * .035)))
    # إبرة تشير إلى الأعلى (الكعبة)
    n = u * .5
    d.polygon([(cx, cy - n), (cx - u * .09, cy - n + u * .2), (cx + u * .09, cy - n + u * .2)], fill=white if mono else GOLD)
    # الكعبة في الوسط
    k = u * .30
    body = (cx - k / 2, cy - k / 2 + u * .06, cx + k / 2, cy + k / 2 + u * .06)
    if mono:
        d.rounded_rectangle(body, radius=k * .08, fill=white)
        d.rectangle((body[0], body[1] + k * .22, body[2], body[1] + k * .36), fill=(0, 0, 0, 0))
    else:
        d.rounded_rectangle(body, radius=k * .08, fill=BLACK)
        d.rectangle((body[0], body[1] + k * .22, body[2], body[1] + k * .36), fill=GOLD)
        d.rectangle((cx + k * .12, body[1] + k * .55, cx + k * .32, body[3]), fill=(60, 60, 64, 255))
    if not mono:
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        sh.paste((0, 0, 0, 110), (0, int(S * .02)), m)
        out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .02)))
    out.alpha_composite(m)
    return out


def gradient(size, color):
    top, bottom = (21, 170, 191), (8, 80, 92)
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
    make_icons.make(app, '#0C8599', 0)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    big = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
    big.paste(gradient(256, None).resize((1024, 1024)), (0, 0), mask)
    big.alpha_composite(layer(1024, 0.62))
    big.resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
