"""شعار ماسح QR: زوايا إطار المسح حول رمز QR مبسّط، وخط مسح، على خلفية زرقاء.

الاستعمال:
  python3 tools/qr_logo.py apps/qr_scanner
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

PATTERN = [
    '1110101',
    '1010010',
    '1110111',
    '0011010',
    '1101111',
    '0100101',
    '1011101',
]


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    m = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    u = S * scale
    cx, cy = S / 2, S / 2
    white = (255, 255, 255, 255)
    # زوايا الإطار
    R, L, w = u * .6, u * .24, max(3, int(u * .075))
    for sx in (-1, 1):
        for sy in (-1, 1):
            x0, y0 = cx + sx * R, cy + sy * R
            d.line((x0, y0, x0 - sx * L, y0), fill=white, width=w)
            d.line((x0, y0, x0, y0 - sy * L), fill=white, width=w)
            d.ellipse((x0 - w / 2, y0 - w / 2, x0 + w / 2, y0 + w / 2), fill=white)
    # رمز مبسّط: ثلاث علامات زوايا ونقاط
    cell = u * .085
    start = cx - cell * 5
    def finder(gx, gy):
        x, y = start + gx * cell, start + gy * cell
        d.rounded_rectangle((x, y, x + cell * 3.6, y + cell * 3.6), radius=cell * .7, outline=white, width=max(2, int(cell * .55)))
        d.rounded_rectangle((x + cell * 1.15, y + cell * 1.15, x + cell * 2.45, y + cell * 2.45), radius=cell * .3, fill=white)
    finder(0, 0)
    finder(6.4, 0)
    finder(0, 6.4)
    for gx, gy in [(4.6, .3), (4.6, 1.6), (4.6, 3.6), (.3, 4.6), (1.6, 4.6), (3.6, 4.6), (4.6, 4.6), (6.4, 4.6), (7.7, 5.6),
                   (9, 4.6), (5.6, 6.4), (6.6, 7.7), (8.6, 6.6), (9, 9), (7.4, 9), (4.6, 7.7), (4.6, 9), (5.8, 9)]:
        x, y = start + gx * cell, start + gy * cell
        d.rounded_rectangle((x, y, x + cell * .95, y + cell * .95), radius=cell * .25, fill=white)
    # خط المسح
    if not mono:
        d.rounded_rectangle((cx - R * .92, cy - u * .02, cx + R * .92, cy + u * .02), radius=u * .02, fill=(255, 212, 59, 255))
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        sh.paste((0, 0, 0, 100), (0, int(S * .015)), m)
        out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .018)))
    out.alpha_composite(m)
    return out


def gradient(size, color):
    top, bottom = (51, 154, 240), (17, 72, 150)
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
    make_icons.make(app, '#1C7ED6', 0)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    big = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    mask = Image.new('L', (1024, 1024), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
    big.paste(gradient(256, None).resize((1024, 1024)), (0, 0), mask)
    big.alpha_composite(layer(1024, 0.62))
    big.resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
