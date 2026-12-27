import 'package:flutter/material.dart';

import 'app_config.dart';
import 'brand.dart';
import 'motion.dart';
import 'lang.dart';
import 'prefs.dart';
import 'widgets.dart';

/// أول فتح: اختيار اللغة والعملة (لا نفترض بلدًا بعينه).
class FirstSetupScreen extends StatefulWidget {
  const FirstSetupScreen({super.key, required this.config, required this.onDone});
  final AppConfig config;
  final VoidCallback onDone;

  @override
  State<FirstSetupScreen> createState() => _FirstSetupScreenState();
}

class _FirstSetupScreenState extends State<FirstSetupScreen> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = widget.config;
    return Scaffold(
      body: BrandBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              Center(child: c.mark(48, color: Brand.green)),
              const SizedBox(height: 10),
              Text(c.name, textAlign: TextAlign.center, style: t.headlineSmall),
              const SizedBox(height: 20),
              if (c.englishReady) ...[
                SectionTitle(tr('اللغة', 'Language')),
                LanguagePicker(onChanged: () => setState(() {})),
                const SizedBox(height: 20),
              ],
              if (c.usesCurrency) ...[
                SectionTitle(tr('العملة', 'Currency')),
                CurrencyPicker(onChanged: () => setState(() {})),
                const SizedBox(height: 20),
              ],
              FilledButton(
                onPressed: () async {
                  if (c.usesCurrency) await CorePrefs.setCurrency(CorePrefs.currency.value);
                  if (c.englishReady) await CorePrefs.setLanguage(CoreLang.code.value);
                  widget.onDone();
                },
                child: Text(tr('ابدأ', 'Start')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, this.onChanged});
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: CoreLang.code,
      builder: (context, lang, _) => GlideSegmentedButton<String>(
        segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English'))],
        selected: {lang},
        showSelectedIcon: false,
        onSelectionChanged: (v) async {
          await CorePrefs.setLanguage(v.first);
          onChanged?.call();
        },
      ),
    );
  }
}

class CurrencyPicker extends StatelessWidget {
  const CurrencyPicker({super.key, this.onChanged});
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: CorePrefs.currency,
      builder: (context, code, _) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final cur in coreCurrencies)
            ChoiceChip(
              label: Text('${cur.name} (${cur.symbol})'),
              selected: cur.code == code,
              onSelected: (_) async {
                await CorePrefs.setCurrency(cur.code);
                onChanged?.call();
              },
            ),
        ],
      ),
    );
  }
}

/// اختيار المظهر: تلقائي، فاتح، داكن.
class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: CorePrefs.theme,
      builder: (context, mode, _) => GlideSegmentedButton<String>(
        segments: [
          ButtonSegment(value: 'system', icon: const Icon(Icons.brightness_auto_rounded), label: Text(tr('تلقائي', 'Auto'))),
          ButtonSegment(value: 'light', icon: const Icon(Icons.light_mode_rounded), label: Text(tr('فاتح', 'Light'))),
          ButtonSegment(value: 'dark', icon: const Icon(Icons.dark_mode_rounded), label: Text(tr('ليلي', 'Dark'))),
        ],
        selected: {mode},
        showSelectedIcon: false,
        onSelectionChanged: (v) => CorePrefs.setTheme(v.first),
      ),
    );
  }
}
