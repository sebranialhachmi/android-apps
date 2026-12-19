"""شعار حاسبة المعدل: قبعة تخرّج فوق ورقة نتيجة عليها 20/18، على خلفية برتقالية.

الاستعمال:
  python3 tools/grade_logo.py apps/grade_calc
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

FONT = pathlib.Path(__file__).parent.parent / 'packages/app_core/assets/fonts/Tajawal-ExtraBold.ttf'
DARK = (40, 30, 20, 255)
GOLD = (255, 212, 59, 255)


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    m = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    u = S * scale
    cx, cy = S / 2, S / 2
    white = (255, 255, 255, 255)
    # ورقة النتيجة
    pw, ph = u * .78, u * .62
    paper = (cx - pw / 2, cy - u * .02, cx + pw / 2, cy - u * .02 + ph)
    d.rounded_rectangle(paper, radius=u * .08, fill=white)
    font = ImageFont.truetype(str(FONT), int(u * .34))
    txt = '18'
    tw = d.textlength(txt, font=font)
    if mono:
        d.text((cx - tw / 2, paper[1] + u * .08), txt, font=font, fill=(0, 0, 0, 0))
    else:
        d.text((cx - tw / 2, paper[1] + u * .08), txt, font=font, fill=(230, 119, 0, 255))
    # خط تحت النتيجة
    d.rounded_rectangle((cx - pw * .3, paper[3] - u * .1, cx + pw * .3, paper[3] - u * .07), radius=u * .02, fill=(0, 0, 0, 0) if mono else (255, 192, 120, 255))
    # قبعة التخرّج
    top = cy - u * .55
    cap = [(cx, top), (cx + u * .62, top + u * .2), (cx, top + u * .4), (cx - u * .62, top + u * .2)]
    d.polygon(cap, fill=white if mono else DARK)
    d.rectangle((cx - u * .3, top + u * .28, cx + u * .3, top + u * .5), fill=white if mono else DARK)
    # الشرّابة
    d.line((cx + u * .5, top + u * .24, cx + u * .5, top + u * .58), fill=white if mono else GOLD, width=max(2, int(u * .03)))
    d.ellipse((cx + u * .45, top + u * .55, cx + u * .55, top + u * .65), fill=white if mono else GOLD)
    if not mono:
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        sh.paste((0, 0, 0, 110), (0, int(S * .02)), m)
        out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .02)))
    out.alpha_composite(m)
    return out


def gradient(size, color):
    top, bottom = (255, 169, 77), (196, 92, 0)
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
    make_icons.make(app, '#E67700', 0)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    big = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
    big.paste(gradient(256, None).resize((1024, 1024)), (0, 0), mask)
    big.alpha_composite(layer(1024, 0.62))
    big.resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
