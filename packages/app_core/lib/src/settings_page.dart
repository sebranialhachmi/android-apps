import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ads/ads_service.dart';
import 'app_config.dart';

/// صفحة "حول التطبيق والإعدادات" المشتركة.
///
/// تضم: خيارات الخصوصية (مطلوبة من Google عند الحاجة)، سياسة الخصوصية،
/// تقييم التطبيق، مشاركته، التواصل، والإصدار. ويمكن لكل تطبيق إضافة عناصره
/// الخاصة في الأعلى عبر [extra].
class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key, required this.config, this.extra = const []});

  final AppConfig config;
  final List<Widget> extra;

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final ads = AdsService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        children: [
          ...extra,
          if (extra.isNotEmpty) const Divider(),
          ValueListenableBuilder<bool>(
            valueListenable: ads.privacyOptionsRequired,
            builder: (context, required, _) => required
                ? ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('خيارات الخصوصية والإعلانات'),
                    onTap: ads.showPrivacyOptions,
                  )
                : const SizedBox.shrink(),
          ),
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: const Text('سياسة الخصوصية'),
            onTap: () => _open(config.privacyPolicyUrl),
          ),
          ListTile(
            leading: const Icon(Icons.star_rate_outlined),
            title: const Text('قيّم التطبيق'),
            subtitle: const Text('تقييمك يساعدنا كثيرًا'),
            onTap: () async {
              final market = Uri.parse('market://details?id=${config.packageName}');
              if (!await launchUrl(market, mode: LaunchMode.externalApplication)) {
                await _open(config.playStoreUrl);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('شارك التطبيق مع أصدقائك'),
            onTap: () => SharePlus.instance.share(
              ShareParams(text: '${config.appName}\n${config.playStoreUrl}'),
            ),
          ),
          if (config.contactEmail != null)
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: const Text('تواصل معنا'),
              subtitle: Text(config.contactEmail!),
              onTap: () => _open('mailto:${config.contactEmail}'),
            ),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snap) => ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(config.appName),
              subtitle: Text(snap.hasData ? 'الإصدار ${snap.data!.version}' : ''),
            ),
          ),
          if (config.disclaimer != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                config.disclaimer!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Text(
              'بياناتك محفوظة على جهازك فقط، ولا نطلب منك أي حساب.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
