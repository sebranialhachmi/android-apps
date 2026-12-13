#!/usr/bin/env bash
# يثبت التطبيق على المحاكي، يفتحه، وينتظر، ثم يحفظ سجل الأخطاء.
APK=apps/vat_calc/build/app/outputs/flutter-apk/app-release.apk
PKG=com.bilalapps.vat
{
  echo "== install"; adb install -r "$APK" 2>&1
  adb logcat -c
  echo "== launch"; adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 2>&1
  sleep 25
  echo "== pid"; adb shell pidof "$PKG" || echo "PROCESS NOT RUNNING"
} > summary.txt 2>&1
adb logcat -d -v brief > logcat.txt 2>&1
grep -nE "AndroidRuntime|FATAL|Caused by|E/flutter" logcat.txt | head -60 >> summary.txt
adb exec-out screencap -p > screen.png 2>/dev/null
cat summary.txt
while IFS= read -r l; do echo "::warning::$l"; done < <(head -40 summary.txt)
exit 0
