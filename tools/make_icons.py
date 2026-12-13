"""يرسم أيقونات التطبيق: أيقونة تكيفية (Android 8+) تقصّها كل واجهة بشكلها
(دائرة أو مربع بحواف منحنية)، وأيقونة دائرية وأخرى بحواف منحنية للأجهزة الأقدم،
وأيقونة 512 للمتجر. الرمز من خط Material Icons المرفق مع Flutter (رخصة Apache 2.0).

الاستعمال:
  python3 tools/make_icons.py apps/vat_calc --color "#2E7D32" --glyph 0xf0547
"""
import argparse
import pathlib
import re

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT = pathlib.Path('/opt/fl/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}


def hex_rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(c, t, k):
    return tuple(round(a + (b - a) * k) for a, b in zip(c, t))


def gradient(size, color):
    """تدرج قُطري: أفتح في الأعلى يسارًا وأغمق في الأسفل يمينًا، مع لمعة خفيفة."""
    top = mix(color, (255, 255, 255), 0.22)
    bottom = mix(color, (0, 0, 0), 0.28)
    g = Image.new('RGB', (size, size))
    px = g.load()
    for y in range(size):
        for x in range(size):
            k = (x + y) / (2 * (size - 1))
            px[x, y] = mix(top, bottom, k)
    glow = Image.new('L', (size, size), 0)
    ImageDraw.Draw(glow).ellipse(
        (-size * 0.25, -size * 0.45, size * 0.85, size * 0.45), fill=46)
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.08))
    g.paste((255, 255, 255), (0, 0), glow)
    return g


def glyph_layer(size, glyph, scale, shadow=True, color=(255, 255, 255, 255)):
    """الرمز في الوسط، بحجم scale من عرض الطبقة، مع ظل ناعم أسفله."""
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    font = ImageFont.truetype(str(FONT), int(size * scale))
    ch = chr(glyph)
    box = font.getbbox(ch)
    w, h = box[2] - box[0], box[3] - box[1]
    pos = ((size - w) / 2 - box[0], (size - h) / 2 - box[1])
    if shadow:
        sh = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        ImageDraw.Draw(sh).text((pos[0], pos[1] + size * 0.025), ch, font=font, fill=(0, 0, 0, 80))
        layer = Image.alpha_composite(layer, sh.filter(ImageFilter.GaussianBlur(size * 0.025)))
    t = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(t).text(pos, ch, font=font, fill=color)
    return Image.alpha_composite(layer, t)


def shaped(size, color, glyph, shape):
    """أيقونة كاملة بشكل محدد، مرسومة بحجم أكبر ثم مصغّرة لحواف ناعمة."""
    big = size * 4
    img = gradient(big, color).convert('RGBA')
    img = Image.alpha_composite(img, glyph_layer(big, glyph, 0.56))
    mask = Image.new('L', (big, big), 0)
    d = ImageDraw.Draw(mask)
    m = big * 0.04
    if shape == 'circle':
        d.ellipse((m, m, big - m, big - m), fill=255)
    else:
        d.rounded_rectangle((m, m, big - m, big - m), radius=big * 0.24, fill=255)
    out = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out.resize((size, size), Image.LANCZOS)


def make(app, color_hex, glyph):
    color = hex_rgb(color_hex)
    res = app / 'android/app/src/main/res'
    for name, k in DENSITIES.items():
        d = res / f'mipmap-{name}'
        d.mkdir(parents=True, exist_ok=True)
        legacy = round(48 * k)
        shaped(legacy, color, glyph, 'rounded').save(d / 'ic_launcher.png')
        shaped(legacy, color, glyph, 'circle').save(d / 'ic_launcher_round.png')
        layer = round(108 * k)
        gradient(layer * 2, color).resize((layer, layer), Image.LANCZOS).save(d / 'ic_launcher_background.png')
        # الرمز داخل المنطقة الآمنة (66 من 108) حتى لا يُقص في أي شكل.
        fg = glyph_layer(layer * 4, glyph, 0.40).resize((layer, layer), Image.LANCZOS)
        fg.save(d / 'ic_launcher_foreground.png')
        mono = glyph_layer(layer * 4, glyph, 0.40, shadow=False).resize((layer, layer), Image.LANCZOS)
        mono.save(d / 'ic_launcher_monochrome.png')
    any26 = res / 'mipmap-anydpi-v26'
    any26.mkdir(parents=True, exist_ok=True)
    xml = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
'''
    (any26 / 'ic_launcher.xml').write_text(xml)
    (any26 / 'ic_launcher_round.xml').write_text(xml)
    manifest = app / 'android/app/src/main/AndroidManifest.xml'
    m = manifest.read_text()
    if 'android:roundIcon' not in m:
        m = m.replace('android:icon="@mipmap/ic_launcher"',
                      'android:icon="@mipmap/ic_launcher"\n        android:roundIcon="@mipmap/ic_launcher_round"', 1)
        manifest.write_text(m)
    store = app / 'store_icon_512.png'
    shaped(512, color, glyph, 'rounded').save(store)
    print(f'icons: {app.name}')


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('app')
    ap.add_argument('--color', required=True)
    ap.add_argument('--glyph', required=True)
    a = ap.parse_args()
    make(pathlib.Path(a.app), a.color, int(a.glyph, 16))
