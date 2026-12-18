#!/usr/bin/env python3
"""يجهّز مجلد android لأي تطبيق جديد أنشأته بـ flutter create ليعمل مع القالب المشترك.

الاستعمال:
  python3 tools/setup_app.py apps/my_app --app-id com.bilalapps.myapp \
      --label "اسم التطبيق" --color "#1B5E20" --icon-text "ح" [--reminders]

ماذا يفعل:
  - يضبط applicationId واسم التطبيق.
  - يرفع minSdk إلى 24 (يتطلبه AdMob والتذكيرات).
  - يفعّل desugaring (تتطلبه مكتبة التذكيرات).
  - يضيف توقيع النشر من ملف android/key.properties إن وجد.
  - يضيف App ID الخاص بـ AdMob (التجريبي) إلى AndroidManifest.xml.
  - يضيف صلاحيات وأجزاء التذكيرات إن طلبت --reminders.
  - يرسم أيقونة بسيطة بلون التطبيق وحرف في وسطها (يمكنك استبدالها لاحقًا).
"""
import argparse
import pathlib
import re
import sys

TEST_APP_ID = "ca-app-pub-3940256099942544~3347511713"


def patch_gradle(app: pathlib.Path, app_id: str) -> None:
    f = app / "android/app/build.gradle.kts"
    s = f.read_text(encoding="utf-8")
    if "keystoreProperties" in s:
        return
    s = s.replace(
        "plugins {",
        "import java.util.Properties\nimport java.io.FileInputStream\n\nplugins {",
        1,
    )
    s = s.replace(
        "android {",
        """// توقيع النشر: ضع ملف android/key.properties (انظر key.properties.example)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {""",
        1,
    )
    s = re.sub(r'applicationId = "[^"]+"', f'applicationId = "{app_id}"', s)
    s = s.replace("minSdk = flutter.minSdkVersion", "minSdk = 24")
    s = s.replace("    compileSdk = flutter.compileSdkVersion", "    // 37: مطلوب لمكتبة الإشعارات وandroidx.core الحديثة\n    compileSdk = 37")
    s = s.replace(
        "targetCompatibility = JavaVersion.VERSION_17",
        "targetCompatibility = JavaVersion.VERSION_17\n        isCoreLibraryDesugaringEnabled = true",
        1,
    )
    s = re.sub(
        r"    buildTypes \{.*?\n    \}\n",
        """    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // بدون ضغط الكود: أداة R8 كانت تحذف قاعدة بيانات WorkManager
            // التي تحتاجها مكتبة الإعلانات، فينغلق التطبيق فور فتحه.
            isMinifyEnabled = false
            isShrinkResources = false
            // إذا لم يوجد key.properties يُوقّع بمفتاح التطوير (للتجربة فقط، لا يقبله المتجر).
            signingConfig = if (keystorePropertiesFile.exists())
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
        }
    }
""",
        s,
        count=1,
        flags=re.S,
    )
    s = s.rstrip() + """

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
"""
    f.write_text(s, encoding="utf-8")


def patch_manifest(app: pathlib.Path, label: str, reminders: bool) -> None:
    f = app / "android/app/src/main/AndroidManifest.xml"
    s = f.read_text(encoding="utf-8")
    s = re.sub(r'android:label="[^"]*"', f'android:label="{label}"', s, count=1)
    if "com.google.android.gms.ads.APPLICATION_ID" not in s:
        perms = '    <uses-permission android:name="android.permission.INTERNET"/>\n'
        if reminders:
            perms += (
                '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n'
                '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n'
            )
        s = s.replace(
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
            '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n' + perms,
            1,
        )
        extra = f"""        <!-- محرك الرسم القديم (Skia): أثبت على هواتف شاومي وغيرها من محرك Impeller الجديد. -->
        <meta-data
            android:name="io.flutter.embedding.android.EnableImpeller"
            android:value="false" />
        <!-- AdMob App ID: هذا هو المعرّف التجريبي من Google.
             استبدله بمعرّف تطبيقك من AdMob (يبدأ بـ ca-app-pub- وفيه علامة ~) قبل النشر. -->
        <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="{TEST_APP_ID}"/>
"""
        if reminders:
            extra += """        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""
        s = s.replace("    </application>", extra + "    </application>", 1)
    f.write_text(s, encoding="utf-8")


def key_example(app: pathlib.Path) -> None:
    (app / "android/key.properties.example").write_text(
        """# انسخ هذا الملف باسم key.properties في نفس المجلد واملأ القيم.
# لا ترفع key.properties ولا ملف المفتاح .jks لأي مكان عام، واحتفظ بنسخة احتياطية منهما.
storePassword=كلمة_مرور_المخزن
keyPassword=كلمة_مرور_المفتاح
keyAlias=upload
storeFile=C:/keys/upload-keystore.jks
""",
        encoding="utf-8",
    )
    gi = app / "android/.gitignore"
    if gi.exists() and "key.properties" not in gi.read_text():
        gi.write_text(gi.read_text() + "\nkey.properties\n*.jks\n*.keystore\n")


def make_icons(app: pathlib.Path, color: str, text: str) -> None:
    try:
        from PIL import Image, ImageDraw, ImageFont
    except ImportError:
        print("Pillow غير مثبتة، تُركت الأيقونة الافتراضية")
        return
    fonts = [
        "/usr/share/fonts/truetype/noto/NotoNaskhArabic-Bold.ttf",
        "/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ]
    font_path = next((p for p in fonts if pathlib.Path(p).exists()), None)
    sizes = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for d, px in sizes.items():
        big = px * 4
        img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        dr = ImageDraw.Draw(img)
        dr.rounded_rectangle([0, 0, big - 1, big - 1], radius=big // 4, fill=color)
        if font_path:
            font = ImageFont.truetype(font_path, int(big * 0.5))
            try:
                dr.text((big / 2, big / 2), text, font=font, fill="white", anchor="mm",
                        direction="rtl", language="ar")
            except Exception:
                dr.text((big / 2, big / 2), text, font=font, fill="white", anchor="mm")
        img = img.resize((px, px), Image.LANCZOS)
        out = app / f"android/app/src/main/res/mipmap-{d}/ic_launcher.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        img.save(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("app")
    ap.add_argument("--app-id", required=True)
    ap.add_argument("--label", required=True)
    ap.add_argument("--color", default="#1565C0")
    ap.add_argument("--icon-text", default="ت")
    ap.add_argument("--reminders", action="store_true")
    a = ap.parse_args()
    app = pathlib.Path(a.app)
    if not (app / "android/app/build.gradle.kts").exists():
        sys.exit("لم أجد android/app/build.gradle.kts، هل أنشأت التطبيق بـ flutter create؟")
    patch_gradle(app, a.app_id)
    patch_manifest(app, a.label, a.reminders)
    key_example(app)
    make_icons(app, a.color, a.icon_text)
    print("تم تجهيز", app)


if __name__ == "__main__":
    main()
