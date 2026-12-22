import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../content.dart';

IconData kindIcon(Kind k) => switch (k) {
      Kind.url => Icons.link_rounded,
      Kind.wifi => Icons.wifi_rounded,
      Kind.phone => Icons.call_rounded,
      Kind.email => Icons.email_rounded,
      Kind.sms => Icons.sms_rounded,
      Kind.geo => Icons.place_rounded,
      Kind.contact => Icons.contact_page_rounded,
      Kind.product => Icons.shopping_bag_rounded,
      Kind.text => Icons.notes_rounded,
    };

/// يعرض نتيجة المسح مع الإجراءات المناسبة لنوعها.
Future<void> showResult(BuildContext context, String raw, {String format = 'QR'}) {
  final c = ScanContent(raw);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final t = Theme.of(ctx).textTheme;
      Future<void> open(Uri u) async {
        if (!await launchUrl(u, mode: LaunchMode.externalApplication) && ctx.mounted) {
          showSnack(ctx, 'لم نجد تطبيقًا يفتح هذا');
        }
      }

      void copy(String v, [String msg = 'نُسخ']) {
        Clipboard.setData(ClipboardData(text: v));
        showSnack(ctx, msg);
      }

      final wifi = c.kind == Kind.wifi ? c.wifi : const <String, String>{};
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconBadge(kindIcon(c.kind)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(c.label, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                  Text(format, style: t.labelSmall),
                ],
              ),
              const SizedBox(height: 14),
              if (c.kind == Kind.url) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Brand.mintSoft, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الموقع: ${c.host ?? ''}', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      SelectableText(c.url, textDirection: TextDirection.ltr, style: t.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text('تأكد من اسم الموقع قبل فتحه، ولا تُدخل كلمات مرور في مواقع لا تعرفها.', style: t.bodySmall),
                if (c.urlWarning != null) ...[
                  const SizedBox(height: 4),
                  Text(c.urlWarning!, style: t.bodySmall?.copyWith(color: Theme.of(ctx).colorScheme.error, fontWeight: FontWeight.w700)),
                ],
              ] else if (c.kind == Kind.wifi) ...[
                InfoRow('اسم الشبكة', wifi['S'] ?? '-', bold: true),
                InfoRow('كلمة المرور', (wifi['P'] ?? '').isEmpty ? 'بلا كلمة مرور' : wifi['P']!),
                InfoRow('الحماية', wifi['T'] ?? '-'),
                const SizedBox(height: 6),
                Text('انسخ كلمة المرور، ثم افتح إعدادات الواي فاي في هاتفك واختر الشبكة.', style: t.bodySmall),
              ] else
                SelectableText(raw, style: t.bodyLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (c.kind == Kind.url) FilledButton.icon(onPressed: () => open(Uri.parse(c.url)), icon: const Icon(Icons.open_in_new_rounded), label: const Text('افتح الرابط')),
                  if (c.kind == Kind.wifi && (wifi['P'] ?? '').isNotEmpty)
                    FilledButton.icon(onPressed: () => copy(wifi['P']!, 'نُسخت كلمة المرور'), icon: const Icon(Icons.key_rounded), label: const Text('انسخ كلمة المرور')),
                  if (c.kind == Kind.wifi)
                    OutlinedButton.icon(
                      onPressed: () => open(Uri.parse('android-app://com.android.settings/action/android.settings.WIFI_SETTINGS')),
                      icon: const Icon(Icons.settings_rounded),
                      label: const Text('إعدادات الواي فاي'),
                    ),
                  if (c.kind == Kind.phone) FilledButton.icon(onPressed: () => open(Uri(scheme: 'tel', path: c.phone)), icon: const Icon(Icons.call_rounded), label: const Text('اتصل')),
                  if (c.kind == Kind.email || c.kind == Kind.sms || c.kind == Kind.geo)
                    FilledButton.icon(onPressed: () => open(Uri.parse(raw.trim())), icon: const Icon(Icons.open_in_new_rounded), label: const Text('افتح')),
                  if (c.kind == Kind.product)
                    FilledButton.icon(
                      onPressed: () => open(Uri.https('www.google.com', '/search', {'q': raw.trim()})),
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('ابحث عن المنتج'),
                    ),
                  if (c.kind == Kind.text)
                    FilledButton.icon(
                      onPressed: () => open(Uri.https('www.google.com', '/search', {'q': raw.trim()})),
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('ابحث'),
                    ),
                  OutlinedButton.icon(onPressed: () => copy(raw), icon: const Icon(Icons.copy_rounded), label: const Text('نسخ')),
                  OutlinedButton.icon(onPressed: () => SharePlus.instance.share(ShareParams(text: raw)), icon: const Icon(Icons.share_rounded), label: const Text('مشاركة')),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
