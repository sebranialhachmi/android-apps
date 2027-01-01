#!/usr/bin/env bash
# تذكير والتطبيق مغلق: نثبت نسخة اختبار تضيف مهمة بتذكير بعد 3 دقائق، ثم نغلق التطبيق
# ونطفئ الشاشة وندخل الهاتف في وضع السكون العميق (Doze)، وننتظر ظهور الإشعار.
set -u
MODE="$1"           # allow أو deny لإذن «المنبهات والتذكيرات»
PKG=com.bilalapps.kunnash
APK=build/app/outputs/flutter-apk/app-debug.apk
adb install -r -g "$APK" || exit 1
adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
adb shell appops set $PKG SCHEDULE_EXACT_ALARM $MODE
adb logcat -c
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 20
adb logcat -d | grep -m1 "SELFTEST scheduled" | tee reminder-log.txt
# إغلاق التطبيق: الرجوع للشاشة الرئيسية ثم قتل العملية (كما يفعل النظام مع تطبيق في الخلفية)
adb shell input keyevent KEYCODE_HOME
sleep 2
adb shell am kill $PKG
adb shell input keyevent KEYCODE_SLEEP
adb shell dumpsys battery unplug
adb shell dumpsys deviceidle force-idle
echo "process after kill: $(adb shell pidof $PKG)" | tee -a reminder-log.txt
adb shell dumpsys alarm | grep -A4 "$PKG" | head -20 >> reminder-log.txt
LIMIT=300; [ "$MODE" = deny ] && LIMIT=900
for i in $(seq 1 $((LIMIT/5))); do
  if adb shell dumpsys notification --noredact | grep -q "SELFTEST_REMINDER"; then
    echo "REMINDER_SHOWN after $((i*5))s of waiting (app closed, screen off, doze)" | tee -a reminder-log.txt
    exit 0
  fi
  sleep 5
done
echo "REMINDER_NOT_SHOWN" | tee -a reminder-log.txt
adb shell dumpsys deviceidle | head -5 >> reminder-log.txt
exit 1
