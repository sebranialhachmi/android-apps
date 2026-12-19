"""يلوّن تطبيقًا بلون فئته: ألوان شاشة البداية في أندرويد، والأيقونات (بنفس رمز icon في config.dart)،
وخلفية الأداة إن وُجدت.

الاستعمال:
  python3 tools/recolor.py apps/vat_calc "#1C7ED6"
"""
import pathlib, re, subprocess, sys

ICONS = pathlib.Path('/opt/fl/flutter/packages/flutter/lib/src/material/icons.dart').read_text()


def glyph_for(app: pathlib.Path) -> str:
    cfg = (app / 'lib/config.dart').read_text()
    name = re.search(r'icon:\s*Icons\.(\w+)', cfg).group(1)
    m = re.search(r'static const IconData ' + re.escape(name) + r'\s*=\s*IconData\(\s*(0x[0-9a-fA-F]+)', ICONS)
    return m.group(1)


def mix(h, t, k):
    c = [int(h[i:i + 2], 16) for i in (1, 3, 5)]
    return '#' + ''.join(f'{round(a + (b - a) * k):02X}' for a, b in zip(c, t))


def main(app_dir, color):
    app = pathlib.Path(app_dir)
    res = app / 'android/app/src/main/res'
    colors = res / 'values/colors.xml'
    s = colors.read_text()
    s = re.sub(r'(<color name="brand_green">)#[0-9A-Fa-f]{6}(</color>)', rf'\g<1>{color}\g<2>', s)
    colors.write_text(s)
    for bg in res.glob('drawable/widget_bg.xml'):
        t = bg.read_text()
        t = re.sub(r'android:startColor="#[0-9A-Fa-f]{6}"', f'android:startColor="{color}"', t)
        t = re.sub(r'android:endColor="#[0-9A-Fa-f]{6}"', f'android:endColor="{mix(color, (0, 0, 0), .36)}"', t)
        t = re.sub(r'<solid android:color="#[0-9A-Fa-f]{6}"', f'<solid android:color="{color}"', t)
        bg.write_text(t)
    for lay in res.glob('layout/*widget*.xml'):
        t = lay.read_text()
        t = re.sub(r'#DDF4E8', mix(color, (255, 255, 255), .85), t)
        lay.write_text(t)
    g = glyph_for(app)
    subprocess.run([sys.executable, str(pathlib.Path(__file__).parent / 'make_icons.py'), str(app), '--color', color, '--glyph', g],
                   check=True, stdout=subprocess.DEVNULL)
    print(app.name, color, g)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2].upper())
