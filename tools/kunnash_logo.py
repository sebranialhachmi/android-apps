"""شعار كنّاش: دفتر صغير بحلقات، مكتوب عليه "كنّاش" بخط الرقعة، مع قطعة نقود ذهبية.
يرسم أيقونات أندرويد وأيقونة المتجر وصورة الشعار داخل التطبيق.

الاستعمال:
  python3 tools/kunnash_logo.py apps/kunnash
الخط: Aref Ruqaa (رخصة SIL OFL) في tools/fonts.
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import make_icons  # noqa: E402

FONT = pathlib.Path(__file__).parent / 'fonts/ArefRuqaa-Bold.ttf'
GREEN_DEEP = (31, 89, 67, 255)
CREAM = (255, 250, 238, 255)
GOLD = (242, 179, 61, 255)
GOLD_DARK = (201, 135, 22, 255)


def notebook(size, scale, mono=False):
    S = size
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    w = S * scale
    h = w * 1.22
    x0, y0 = (S - w) / 2, (S - h) / 2 + S * 0.01
    x1, y1 = x0 + w, y0 + h
    r = w * 0.12
    white = (255, 255, 255, 255)

    if not mono:
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(sh).rounded_rectangle((x0, y0 + S * 0.03, x1, y1 + S * 0.03), r, fill=(0, 0, 0, 90))
        layer = Image.alpha_composite(layer, sh.filter(ImageFilter.GaussianBlur(S * 0.03)))

    d = ImageDraw.Draw(layer)
    # الصفحات من الخلف (حافة سميكة قليلًا)
    if not mono:
        d.rounded_rectangle((x0 + w * 0.05, y0 + h * 0.04, x1 + w * 0.035, y1 + h * 0.02), r, fill=(225, 214, 190, 255))
    d.rounded_rectangle((x0, y0, x1, y1), r, fill=white if mono else CREAM)

    if not mono:
        # شريط علوي أخضر (الغلاف)
        top = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(top).rectangle((x0, y0, x1, y0 + h * 0.2), fill=GREEN_DEEP)
        mask = Image.new('L', (S, S), 0)
        ImageDraw.Draw(mask).rounded_rectangle((x0, y0, x1, y1), r, fill=255)
        clip = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        clip.paste(top, (0, 0), mask)
        layer = Image.alpha_composite(layer, clip)
        d = ImageDraw.Draw(layer)
        # سطور الصفحة
        for k in range(3):
            yy = y0 + h * (0.72 + k * 0.085)
            d.line((x0 + w * 0.14, yy, x1 - w * 0.14, yy), fill=(200, 222, 210, 255), width=max(1, int(S * 0.006)))

    # الحلقات
    n = 5
    for k in range(n):
        cx = x0 + w * (0.16 + k * 0.68 / (n - 1))
        rw, rh = w * 0.045, h * 0.075
        cy = y0 + h * 0.02
        if mono:
            d.rounded_rectangle((cx - rw, cy - rh, cx + rw, cy + rh), rw, fill=(0, 0, 0, 0))
        else:
            d.rounded_rectangle((cx - rw, cy - rh, cx + rw, cy + rh), rw, fill=(70, 80, 76, 255))
            d.rounded_rectangle((cx - rw * 0.45, cy - rh * 0.8, cx + rw * 0.45, cy + rh * 0.2), rw * 0.4, fill=(190, 196, 193, 255))

    # الاسم بخط الرقعة
    font = ImageFont.truetype(str(FONT), int(w * 0.36), layout_engine=ImageFont.Layout.RAQM)
    tx, ty = S / 2, y0 + h * 0.47
    if mono:
        cut = Image.new('L', (S, S), 0)
        ImageDraw.Draw(cut).text((tx, ty), 'كنّاش', font=font, fill=255, anchor='mm', direction='rtl', language='ar')
        a = layer.getchannel('A')
        a = Image.composite(Image.new('L', (S, S), 0), a, cut)
        layer.putalpha(a)
    else:
        d.text((tx, ty), 'كنّاش', font=font, fill=GREEN_DEEP, anchor='mm', direction='rtl', language='ar')

    # قطعة نقود ذهبية أسفل اليسار
    cr = w * 0.17
    cx, cy = x0 + w * 0.06, y1 - h * 0.06
    if mono:
        d.ellipse((cx - cr, cy - cr, cx + cr, cy + cr), fill=white)
    else:
        sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse((cx - cr, cy - cr + S * 0.012, cx + cr, cy + cr + S * 0.012), fill=(0, 0, 0, 80))
        layer = Image.alpha_composite(layer, sh.filter(ImageFilter.GaussianBlur(S * 0.012)))
        d = ImageDraw.Draw(layer)
        d.ellipse((cx - cr, cy - cr, cx + cr, cy + cr), fill=GOLD)
        d.ellipse((cx - cr * 0.72, cy - cr * 0.72, cx + cr * 0.72, cy + cr * 0.72), outline=GOLD_DARK, width=max(1, int(cr * 0.12)))
        d.ellipse((cx - cr * 0.55, cy - cr * 0.62, cx - cr * 0.1, cy - cr * 0.25), fill=(255, 225, 150, 255))
    return layer


def glyph_layer(size, glyph, scale, shadow=True, color=(255, 255, 255, 255)):
    # make_icons يستدعي هذه الدالة لرسم الرمز؛ نرسم الدفتر بدلًا منه.
    return notebook(size, scale * 1.02, mono=not shadow)


if __name__ == '__main__':
    app = pathlib.Path(sys.argv[1])
    make_icons.glyph_layer = glyph_layer
    make_icons.make(app, '#2F7A5C', 0)
    # صورة الشعار داخل التطبيق (شاشة البداية والإعداد)
    assets = app / 'assets'
    assets.mkdir(exist_ok=True)
    notebook(1024, 0.68).resize((512, 512), Image.LANCZOS).save(assets / 'logo.png')
    print('logo: assets/logo.png')
