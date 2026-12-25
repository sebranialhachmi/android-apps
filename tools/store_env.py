"""Prints GitHub env lines with the AdMob IDs of one app for its Play Store build.
Usage: python3 tools/store_env.py <app> >> $GITHUB_ENV"""
import json, pathlib, re, sys

app = sys.argv[1]
ids = json.loads((pathlib.Path(__file__).resolve().parent.parent / 'store/admob.json').read_text())['apps'].get(app, {})
app_id, banner, inter = (ids.get(k, '').strip() for k in ('appId', 'banner', 'interstitial'))
ok = (re.fullmatch(r'ca-app-pub-\d+~\d+', app_id) and re.fullmatch(r'ca-app-pub-\d+/\d+', banner)
      and (not inter or re.fullmatch(r'ca-app-pub-\d+/\d+', inter)) and '3940256099942544' not in app_id + banner + inter)
if not ok:
    app_id = banner = inter = ''
print(f'ADMOB_APP_ID={app_id}\nADMOB_BANNER={banner}\nADMOB_INTERSTITIAL={inter}')
print(f'::notice::{app}: store build ads {"ON" if ok else "OFF (no real AdMob IDs in store/admob.json)"}', file=sys.stderr)
