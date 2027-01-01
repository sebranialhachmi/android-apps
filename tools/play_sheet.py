"""Writes store/PLAY_CONSOLE.md: every answer Google Play Console asks for, per app,
from store/listings/<app>.json. Run: python3 tools/play_sheet.py"""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE = 'https://sebranialhachmi.github.io'
FIN = {'kunnash': 'Budgeting/personal finance tracker only (no transactions, no bank link)',
       'loan_calc': 'Loan calculator only (no loans offered, brokered or advertised)',
       'jamiya': 'Savings-circle tracker only (never holds or moves money)',
       'saudi_calcs': 'Calculators only', 'vat_calc': 'Calculator only', 'discount_calc': 'Calculator only'}


def data_safety(f):
    rows = [
        ('Location → Approximate location', 'Collected, shared (Google AdMob, from IP)', 'Advertising or marketing, Fraud prevention', 'Required'),
        ('App activity → App interactions', 'Collected, shared (Google AdMob)', 'Advertising or marketing, Analytics', 'Required'),
        ('App info and performance → Crash logs, Diagnostics', 'Collected, shared (Google AdMob)', 'Analytics, Fraud prevention', 'Required'),
        ('Device or other IDs → Device or other IDs (advertising ID)', 'Collected, shared (Google AdMob)', 'Advertising or marketing, Analytics, Fraud prevention', 'Required'),
    ]
    if f.get('account'):
        rows += [('Personal info → Email address', 'Collected, not shared (stored on our own account server)', 'Account management, App functionality', 'Optional')]
        rows += [('Financial info → Other financial info' if f.get('_finance') else 'App activity → Other user-generated content',
                  'Collected, not shared (backup copy on our own account server)', 'App functionality', 'Optional')]
    out = ['| Data type | Collected / shared | Purposes | Required? |', '|---|---|---|---|']
    out += [f'| {a} | {b} | {c} | {d} |' for a, b, c, d in rows]
    out += ['', '- Data encrypted in transit: **Yes**',
            '- Users can request deletion: **' + ('Yes** (in app, and https://accounts.sebranov.com/delete)' if f.get('account') else 'No** (no data is collected by us; Google ad data follows Google settings)'),
            '- Processed only on device (not "collected"): ' + ', '.join(x for x, k in [('approximate location', 'location'), ('camera frames', 'camera'), ('photos', 'photos_local')] if f.get(k)) if any(f.get(k) for k in ('location', 'camera', 'photos_local')) else '- Nothing else leaves the device.']
    return '\n'.join(out)


def main():
    apps = [json.loads(p.read_text()) for p in sorted((ROOT / 'store/listings').glob('*.json'))]
    order = ['kunnash']
    apps.sort(key=lambda a: (a['app'] not in order, a['app']))
    L = ['# Google Play Console: answers for every app', '',
         'Generated from `store/listings/*.json` by `tools/play_sheet.py`. Developer name on all apps: **Bilal Apps**.', '',
         '## Same for every app', '',
         '- App or game: **App** · Free · Default language: **Arabic – ar**, translation: **English (United States) – en-US**',
         f'- Website: {SITE}/ · Contact email (public, on every listing): **support@sebranov.com**',
         '- Release file: `<app>.aab` from the latest GitHub release (needs the UPLOAD_KEY_SEED secret, otherwise it is debug-signed and Play refuses it). Use **Play App Signing** (Google-generated key).',
         '- Contains ads: **Yes** (only after real AdMob IDs are in store/admob.json; until then the store build shows no ads → answer No)',
         '- App access: **All functionality is available without special access** (accounts are optional).',
         '- Content rating (IARC), category **All other app types** unless noted: violence No, sexuality No, profanity No, controlled substances No, gambling/simulated gambling No, user interaction/UGC sharing No, shares location with others No, digital purchases No, unrestricted web No → expected **Everyone / PEGI 3 / 3+**.',
         '- Government app: No · News app: No · Health app: No · COVID: No · Data deletion for apps without accounts: not applicable',
         '- Advertising ID declaration: **Yes, uses advertising ID** (AdMob) – purposes Advertising, Analytics, Fraud prevention.',
         '- New personal developer accounts must run a **closed test with at least 12 testers for 14 days** before Production access.',
         '']
    for a in apps:
        f = dict(a['features'])
        f['_finance'] = a['category'] == 'Finance'
        L += [f"## {a['title_ar']} · `{a['package']}`", '',
              f"- Store title (ar): **{a['title_ar']}** ({len(a['title_ar'])}/30) · (en): **{a['title_en']}** ({len(a['title_en'])}/30)",
              f"- Category: **{a['category']}** · Target age: **{'13–15, 16–17, 18+' if a['target_age'] == '13+' else '18 and over'}** · Appeals to children: No",
              f"- Privacy policy: {SITE}/privacy/{a['app']}.html" + (f" · Account deletion URL: https://accounts.sebranov.com/delete" if f.get('account') else ''),
              f"- Graphics: `store/assets/{a['app']}/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..{len(a['shots']):02d}.jpg`",
              f"- Financial features declaration: {FIN.get(a['app'], 'My app does not provide financial features')}",
              '- Permissions shown on Play: ' + ', '.join([x for x, k in [('notifications', 'notifications'), ('approximate location', 'location'), ('camera', 'camera'), ('home screen widget', 'widget')] if f.get(k)] or ['internet only']),
              f"- Reviewer notes: {a['notes'] or '—'}", '',
              f"**Short description (ar)** ({len(a['short_ar'])}/80): {a['short_ar']}", '',
              f"**Short description (en)** ({len(a['short_en'])}/80): {a['short_en']}", '',
              '<details><summary>Full description (ar / en)</summary>', '', a['full_ar'], '', '---', '', a['full_en'], '', '</details>', '',
              '**Data safety**', '', data_safety(f), '']
    (ROOT / 'store/PLAY_CONSOLE.md').write_text('\n'.join(L))
    print('apps:', len(apps))


main()
