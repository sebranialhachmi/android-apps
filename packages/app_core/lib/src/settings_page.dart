import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ads/ads_service.dart';
import 'app_config.dart';
import 'brand.dart';
import 'first_setup.dart';
import 'prefs.dart';
import 'lang.dart';
import 'widgets.dart';

/// صفحة "حول التطبيق والإعدادات" المشتركة.
///
/// تضم: خيارات الخصوصية (مطلوبة من Google عند الحاجة)، سياسة الخصوصية،
/// تقييم التطبيق، مشاركته، التواصل، والإصدار. ويمكن لكل تطبيق إضافة عناصره
/// الخاصة في الأعلى عبر [extra].
class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key, required this.config, this.extra = const []});

  final AppConfig config;
  final List<Widget> extra;

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final ads = AdsService.instance;
    final theme = Theme.of(context);
    return BrandBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('الإعدادات', 'Settings')))),
        body: FadeSlideIn(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              HeroCard(
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(color: Brand.surface, borderRadius: BorderRadius.circular(18)),
                      child: config.mark(34, color: Brand.green),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(config.name, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                          const SizedBox(height: 4),
                          FutureBuilder<PackageInfo>(
                            future: PackageInfo.fromPlatform(),
                            builder: (context, snap) => Text(
                              snap.hasData ? tr('الإصدار ${snap.data!.version}', 'Version ${snap.data!.version}') : ' ',
                              style: TextStyle(color: Colors.white.withValues(alpha: .8)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (extra.isNotEmpty) ...[const SizedBox(height: 20), _Group(children: extra)],
              const SizedBox(height: 20),
              _Group(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(tr('المظهر', 'Appearance'), style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        const ThemePicker(),
                        if (config.englishReady) ...[
                          const SizedBox(height: 16),
                          Text(tr('اللغة', 'Language'), style: theme.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          const LanguagePicker(),
                        ],
                        if (config.usesCurrency) ...[
                          const SizedBox(height: 16),
                          Text(tr('العملة', 'Currency'), style: theme.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          ValueListenableBuilder<String>(
                            valueListenable: CorePrefs.currency,
                            builder: (context, code, _) => DropdownButtonFormField<String>(
                              initialValue: code,
                              isExpanded: true,
                              items: [for (final c in coreCurrencies) DropdownMenuItem(value: c.code, child: Text('${c.name} (${c.symbol})'))],
                              onChanged: (v) {
                                if (v != null) CorePrefs.setCurrency(v);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _Group(
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: ads.privacyOptionsRequired,
                    builder: (context, required, _) => required
                        ? ListTile(
                            leading: const IconBadge(Icons.privacy_tip_outlined, size: 38),
                            title: Text(tr('خيارات الخصوصية والإعلانات', 'Privacy and ad choices')),
                            onTap: ads.showPrivacyOptions,
                          )
                        : const SizedBox.shrink(),
                  ),
                  ListTile(
                    leading: const IconBadge(Icons.policy_outlined, size: 38),
                    title: Text(tr('سياسة الخصوصية', 'Privacy policy')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _open(config.privacyPolicyUrl),
                  ),
                  ListTile(
                    leading: const IconBadge(Icons.star_rounded, size: 38, color: Brand.gold),
                    title: Text(tr('قيّم التطبيق', 'Rate the app')),
                    subtitle: Text(tr('تقييمك يساعدنا كثيرًا', 'Your rating helps us a lot')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final market = Uri.parse('market://details?id=${config.packageName}');
                      if (!await launchUrl(market, mode: LaunchMode.externalApplication)) {
                        await _open(config.playStoreUrl);
                      }
                    },
                  ),
                  ListTile(
                    leading: const IconBadge(Icons.share_rounded, size: 38),
                    title: Text(tr('شارك التطبيق مع أصدقائك', 'Share the app with friends')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => SharePlus.instance.share(ShareParams(text: '${config.name}\n${config.playStoreUrl}')),
                  ),
                  if (config.contactEmail != null)
                    ListTile(
                      leading: const IconBadge(Icons.mail_outline_rounded, size: 38),
                      title: Text(tr('تواصل معنا', 'Contact us')),
                      subtitle: Text(config.contactEmail!),
                      onTap: () => _open('mailto:${config.contactEmail}'),
                    ),
                ],
              ),
              if (config.disclaimerText != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Brand.mintSoft, borderRadius: BorderRadius.circular(18)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: Brand.green, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(config.disclaimerText!, style: theme.textTheme.bodySmall?.copyWith(height: 1.6)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 16, color: Brand.inkSoft),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      tr(
                        'بياناتك محفوظة على جهازك فقط، ولا نطلب منك أي حساب.',
                        'Your data stays on your phone only. No account needed.',
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: Brand.inkSoft),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Brand.line),
        boxShadow: Brand.softShadow(),
      ),
      child: Column(children: children),
    );
  }
}
