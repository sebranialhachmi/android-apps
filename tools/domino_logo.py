"""شعار حاسبة الدومينو: حجران مائلان (6|6 و 5|3) على خلفية حمراء متدرجة إلى الأسود.

الاستعمال:
  python3 tools/domino_logo.py apps/domino
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

LAYOUT = {
    0: [], 1: [(.5, .5)], 2: [(.27, .27), (.73, .73)], 3: [(.27, .27), (.5, .5), (.73, .73)],
    4: [(.27, .27), (.73, .27), (.27, .73), (.73, .73)],
    5: [(.27, .27), (.73, .27), (.5, .5), (.27, .73), (.73, .73)],
    6: [(.27, .22), (.73, .22), (.27, .5), (.73, .5), (.27, .78), (.73, .78)],
}


def tile(S, w, a, b, mono=False):
    h = w * 2
    im = Image.new('RGBA', (int(w + 8), int(h + 8)), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    body = (255, 255, 255, 255)
    d.rounded_rectangle((4, 4, 4 + w, 4 + h), radius=w * .2, fill=body, outline=None if mono else (30, 30, 30, 255), width=max(1, int(w * .03)))
    pip = (0, 0, 0, 0) if mono else (28, 28, 30, 255)
    d.line((4 + w * .14, 4 + h / 2, 4 + w * .86, 4 + h / 2), fill=pip if not mono else (0, 0, 0, 0), width=max(1, int(w * .04)))
    for n, oy in ((a, 0), (b, h / 2)):
        for x, y in LAYOUT[n]:
            cx, cy, r = 4 + x * w, 4 + oy + y * h / 2, w * .085
            col = pip if not (n == 6 and oy == 0 and not mono) else (201, 42, 42, 255)
            d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=col)
    if mono:
        # ثقوب شفافة للنقاط في الأيقونة أحادية اللون
        a_ch = im.getchannel('A')
        cut = Image.new('L', im.size, 0)
        dc = ImageDraw.Draw(cut)
        dc.line((4 + w * .14, 4 + h / 2, 4 + w * .86, 4 + h / 2), fill=255, width=max(1, int(w * .04)))
        for n, oy in ((a, 0), (b, h / 2)):
            for x, y in LAYOUT[n]:
                cx, cy, r = 4 + x * w, 4 + oy + y * h / 2, w * .085
                dc.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
        im.putalpha(Image.composite(Image.new('L', im.size, 0), a_ch, cut))
    return im


def layer(S, scale, mono=False):
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    w = S * scale * .42
    t1 = tile(S, w, 6, 6, mono).rotate(-16, expand=True, resample=Image.BICUBIC)
    t2 = tile(S, w, 5, 3, mono).rotate(14, expand=True, resample=Image.BICUBIC)
    pos1 = (int(S / 2 - t1.width * .92), int(S / 2 - t1.height / 2))
    pos2 = (int(S / 2 - t2.width * .08), int(S / 2 - t2.height / 2 + S * .02))
    for t, p in ((t1, pos1), (t2, pos2)):
        if not mono:
            sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
            sh.paste((0, 0, 0, 110), (p[0], p[1] + int(S * .025)), t)
            out = Image.alpha_composite(out, sh.filter(ImageFilter.GaussianBlur(S * .025)))
        out.alpha_composite(t, p)
    return out


def gradient(size, color):
    top, bottom = (226, 60, 60), (24, 24, 26)
    g = Image.new('RGB', (size, size))
    px = g.load()
    for y in range(size):
        for x in range(size):
            k = (x * .35 + y) / (1.35 * (size - 1))
            px[x, y] = tuple(round(a + (b - a) * k) for a, b in zip(top, bottom))
    return g


if __name__ == '__main__':
    app = pathlib.Path(sys.argv[1])
    make_icons.glyph_layer = lambda size, glyph, scale, shadow=True, color=None: layer(size, scale * 1.05, mono=not shadow)
    make_icons.gradient = gradient
    make_icons.make(app, '#C92A2A', 0)
    (app / 'assets').mkdir(exist_ok=True)
    layer(1024, .78).resize((512, 512), Image.LANCZOS).save(app / 'assets/logo.png')
    print('logo ok')
