#!/bin/bash
# يثبّت كل ملف APK من آخر إصدار في Releases ويشغّله، ثم يتحقق أنه ما زال يعمل بعد 20 ثانية.
set +e
APPS="card_scores:com.bilalapps.cardscores debt_book:com.bilalapps.debtbook countdown_days:com.bilalapps.countdown subs_tracker:com.bilalapps.subscriptions saudi_calcs:com.bilalapps.saudicalc bill_split:com.bilalapps.billsplit jamiya:com.bilalapps.jamiya car_care:com.bilalapps.carcare estimation_calc:com.bilalapps.estimation vat_calc:com.bilalapps.vat"
mkdir -p shots
: > summary.txt
: > logcat.txt
for pair in $APPS; do
  app=${pair%%:*}; pkg=${pair##*:}
  echo "== $app ($pkg)" | tee -a summary.txt
  adb install -r "apks/$app.apk" >> summary.txt 2>&1
  adb logcat -c
  adb shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
  sleep 20
  if adb shell pidof "$pkg" > /dev/null; then
    echo "RESULT $app: RUNNING" | tee -a summary.txt
  else
    echo "RESULT $app: CRASHED" | tee -a summary.txt
    echo "::warning::$app crashed"
  fi
  adb exec-out screencap -p > "shots/$app.png"
  { echo "######## $app"; adb logcat -d; } >> logcat.txt
  adb logcat -d | grep -E "FATAL|Caused by|E/flutter|AndroidRuntime: (java|android)" | head -15 >> summary.txt
  adb shell am force-stop "$pkg"
done
exit 0
