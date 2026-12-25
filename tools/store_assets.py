"""Makes the Google Play images for one app (or all) from store/listings/<app>.json.

Inputs:  apps/<app>/store_icon_512.png, store/screenshots/<app>/raw/*.png (from test_store),
         store/listings/<app>.json  ("color", "title_ar", "tagline_ar", "shots": [[file, caption], ...])
Outputs: store/assets/<app>/icon-512.png        (full square, Play applies its own mask)
         store/assets/<app>/feature-1024x500.jpg (feature graphic)
         store/assets/<app>/phone-01.jpg ...     (1080x1920 framed screenshots with a caption)
Usage:   python3 tools/store_assets.py [app ...]
"""
import json, pathlib, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont, features

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONT = ROOT / 'packages/app_core/assets/fonts/Tajawal-ExtraBold.ttf'
FONT_MED = ROOT / 'packages/app_core/assets/fonts/Tajawal-Medium.ttf'
assert features.check('raqm'), 'Pillow needs libraqm for Arabic text'


def rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, k):
    return tuple(round(a[i] + (b[i] - a[i]) * k) for i in range(3))


def gradient(w, h, c):
    top, bottom = mix(c, (255, 255, 255), .18), mix(c, (0, 0, 0), .22)
    g = Image.new('RGB', (1, h))
    for y in range(h):
        g.putpixel((0, y), mix(top, bottom, y / max(1, h - 1)))
    img = g.resize((w, h))
    # soft circles for depth
    over = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    d.ellipse((-w * .25, -w * .25, w * .45, w * .45), fill=(255, 255, 255, 22))
    d.ellipse((w * .6, h - w * .45, w * 1.3, h + w * .25), fill=(255, 255, 255, 16))
    return Image.alpha_composite(img.convert('RGBA'), over)


def font(path, size):
    return ImageFont.truetype(str(path), size, layout_engine=ImageFont.Layout.RAQM)


def text_lines(draw, text, f, max_w):
    words, lines, cur = text.split(), [], ''
    for w in words:
        t = (cur + ' ' + w).strip()
        if draw.textlength(t, font=f, direction='rtl', language='ar') <= max_w or not cur:
            cur = t
        else:
            lines.append(cur); cur = w
    if cur:
        lines.append(cur)
    return lines


def full_square_icon(src):
    """The tile without its transparent rounded corners: each corner pixel takes the
    colour of the nearest tile pixel on its row, so nothing of the drawing is cut."""
    im = Image.open(src).convert('RGBA')
    box = im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
    tile = im.crop(box).resize((512, 512), Image.LANCZOS)
    px = tile.load()
    for y in range(512):
        row = [x for x in range(512) if px[x, y][3] >= 250]
        if not row:
            continue
        l, r = row[0], row[-1]
        for x in range(0, l):
            px[x, y] = px[l, y][:3] + (255,)
        for x in range(r + 1, 512):
            px[x, y] = px[r, y][:3] + (255,)
    # rows with no solid pixel at the very top/bottom copy the nearest solid row
    solid = [y for y in range(512) if px[256, y][3] >= 250]
    for y in range(0, solid[0]):
        for x in range(512):
            px[x, y] = px[x, solid[0]]
    for y in range(solid[-1] + 1, 512):
        for x in range(512):
            px[x, y] = px[x, solid[-1]]
    bg = Image.new('RGBA', (512, 512), px[256, 256][:3] + (255,))
    return Image.alpha_composite(bg, tile).convert('RGB')


def rounded(im, r):
    m = Image.new('L', im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width - 1, im.height - 1), r, fill=255)
    out = im.convert('RGBA')
    out.putalpha(m)
    return out


def shadowed(canvas, im, xy, r=40, blur=30, alpha=90):
    sh = Image.new('RGBA', (im.width + blur * 4, im.height + blur * 4), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle((blur * 2, blur * 2, blur * 2 + im.width, blur * 2 + im.height), r, fill=(0, 0, 0, alpha))
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    canvas.alpha_composite(sh, (xy[0] - blur * 2, xy[1] - blur * 2 + 18))
    canvas.alpha_composite(im, xy)


def build(app):
    meta = json.loads((ROOT / 'store/listings' / f'{app}.json').read_text())
    c = rgb(meta['color'])
    out = ROOT / 'store/assets' / app
    out.mkdir(parents=True, exist_ok=True)
    icon = full_square_icon(ROOT / 'apps' / app / 'store_icon_512.png')
    icon.save(out / 'icon-512.png')

    # feature graphic 1024x500
    fg = gradient(1024, 500, c)
    d = ImageDraw.Draw(fg)
    ic = rounded(icon.resize((300, 300), Image.LANCZOS), 66)
    shadowed(fg, ic, (1024 - 300 - 70, 100), r=66, blur=18, alpha=70)
    title_f = font(FONT, 74)
    tag_f = font(FONT_MED, 38)
    right = 1024 - 300 - 70 - 50
    y = 150
    for line in text_lines(d, meta['title_ar'], title_f, right - 60)[:2]:
        d.text((right, y), line, font=title_f, fill='white', anchor='ra', direction='rtl', language='ar')
        y += 92
    for line in text_lines(d, meta['tagline_ar'], tag_f, right - 60)[:2]:
        d.text((right, y + 10), line, font=tag_f, fill=(255, 255, 255, 225), anchor='ra', direction='rtl', language='ar')
        y += 52
    fg.convert('RGB').save(out / 'feature-1024x500.jpg', quality=93, optimize=True)

    # framed phone screenshots 1080x1920
    for old in list(out.glob('phone-*')) + list(out.glob('feature-*.png')):
        old.unlink()
    cap_f = font(FONT, 72)
    for i, (shot, caption) in enumerate(meta['shots'], 1):
        src = ROOT / 'store/screenshots' / app / 'raw' / f'{shot}.png'
        canvas = gradient(1080, 1920, c)
        d = ImageDraw.Draw(canvas)
        lines = text_lines(d, caption, cap_f, 940)[:2]
        y = 120 if len(lines) == 2 else 165
        for line in lines:
            d.text((540, y), line, font=cap_f, fill='white', anchor='ma', direction='rtl', language='ar')
            y += 96
        scr = Image.open(src).convert('RGB').resize((830, 1476), Image.LANCZOS)
        shadowed(canvas, rounded(scr, 44), (125, 360), r=44)
        canvas.convert('RGB').save(out / f'phone-{i:02d}.jpg', quality=92, optimize=True)
    print(app, 'ok:', len(meta['shots']), 'screenshots')


if __name__ == '__main__':
    apps = sys.argv[1:] or [p.stem for p in sorted((ROOT / 'store/listings').glob('*.json'))]
    for a in apps:
        build(a)
