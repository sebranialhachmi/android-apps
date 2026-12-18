#!/bin/bash
# يثبّت كل ملف APK من آخر إصدار في Releases ويشغّله، ثم يتخطى صفحات الترحيب
# ويصل إلى الشاشة الرئيسية ويلمس الشاشة عشوائيًا، ويتحقق أن التطبيق ما زال يعمل.
set +e
mkdir -p shots
: > summary.txt
: > logcat.txt
alive() { adb shell pidof "$1" > /dev/null; }
tap_text() { # يبحث عن نص في الشاشة ويضغط عليه
  adb shell uiautomator dump /sdcard/ui.xml > /dev/null 2>&1
  adb pull /sdcard/ui.xml ui.xml > /dev/null 2>&1
  python3 - "$1" <<'PY'
import re, sys
t = open('ui.xml', encoding='utf-8', errors='ignore').read()
for m in re.finditer(r'<node [^>]*>', t):
    n = m.group(0)
    if sys.argv[1] in n:
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
        if b:
            x1, y1, x2, y2 = map(int, b.groups())
            print((x1 + x2) // 2, (y1 + y2) // 2)
            break
PY
}
for apk in apks/*.apk; do
  app=$(basename "$apk" .apk)
  pkg=$(aapt dump badging "$apk" 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
  [ -z "$pkg" ] && pkg=$($ANDROID_HOME/build-tools/*/aapt dump badging "$apk" 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -1)
  echo "== $app ($pkg)" | tee -a summary.txt
  adb install -r "$apk" >> summary.txt 2>&1
  adb logcat -c
  adb shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
  sleep 10
  adb exec-out screencap -p > "shots/${app}_1.png"
  stage=launch
  if alive "$pkg"; then
    xy=$(tap_text "تخطّي")
    if [ -n "$xy" ]; then adb shell input tap $xy; else adb shell input keyevent 66; fi
    sleep 8
    stage=home
    adb exec-out screencap -p > "shots/${app}_2.png"
  fi
  if alive "$pkg"; then
    adb shell monkey -p "$pkg" --pct-syskeys 0 --pct-appswitch 0 --throttle 150 -s 7 200 > /dev/null 2>&1
    sleep 4
    stage=monkey
    adb exec-out screencap -p > "shots/${app}_3.png"
  fi
  if alive "$pkg"; then
    echo "RESULT $app: RUNNING" | tee -a summary.txt
  else
    echo "RESULT $app: CRASHED at $stage" | tee -a summary.txt
    echo "::warning::$app crashed at $stage"
  fi
  { echo "######## $app"; adb logcat -d; } >> logcat.txt
  adb logcat -d | grep -E "FATAL|Caused by|E/flutter|AndroidRuntime: (java|android)|SIGSEGV|SIGABRT|Abort message|backtrace|#0[0-9] pc" | head -25 >> summary.txt
  adb shell am force-stop "$pkg"
done
exit 0
