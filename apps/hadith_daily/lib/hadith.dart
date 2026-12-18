import 'hadith_data.dart';

export 'hadith_data.dart';

/// رقم حديث اليوم. نفس الحساب في HadithWidgetProvider.kt حتى يتطابق التطبيق والأداة.
int dayIndex(DateTime d, [int? count]) => (d.year * 372 + d.month * 31 + d.day) % (count ?? hadiths.length);

String shareText(int i) => '«${hadiths[i].$1}»\n${hadiths[i].$2}\n\nمن تطبيق حديث اليوم';
