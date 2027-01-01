#!/usr/bin/env bash
# يمنح إذن الإشعارات (و«المنبهات والتذكيرات» إن طُلب) بمجرد تثبيت التطبيق، ثم يشغّل اختبار التذكير.
set -u
MODE="$1"
PKG=com.bilalapps.kunnash
(
  for i in $(seq 1 400); do
    adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS >/dev/null 2>&1
    adb shell appops set $PKG SCHEDULE_EXACT_ALARM $MODE >/dev/null 2>&1
    sleep 1
  done
) &
GRANT=$!
EXP=false; [ "$MODE" = allow ] && EXP=true
flutter test integration_test/reminder_test.dart -d emulator-5554 --dart-define=EXPECT_EXACT=$EXP 2>&1 | tee test-out.txt
RC=${PIPESTATUS[0]}
kill $GRANT 2>/dev/null
{ grep REMINDER_TEST test-out.txt; adb shell dumpsys notification --noredact | grep -A3 "pkg=$PKG" | head -40; adb shell dumpsys alarm | grep -B2 -A6 "$PKG" | head -40; } > reminder-log.txt 2>&1
exit $RC
