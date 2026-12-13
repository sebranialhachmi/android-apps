import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

/// غيّر هذه القيم لكل تطبيق جديد.
const appConfig = AppConfig(
  appName: 'تطبيق جديد',
  packageName: 'com.bilalapps.starter',
  privacyPolicyUrl: 'https://example.com/privacy-starter.html',
  seedColor: Color(0xFF37474F),
  bannerAdUnitId: TestAdIds.banner,
  interstitialAdUnitId: TestAdIds.interstitial,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  runApp(CoreApp(config: appConfig, home: HomePage(store: store)));
}

/// مثال: عدّاد يُحفظ على الجهاز، مع شريط إعلان وإعلان بيني عند استراحة.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _count = widget.store.getInt('count');

  Future<void> _add() async {
    setState(() => _count++);
    await widget.store.setInt('count', _count);
    if (_count % 10 == 0) AdsService.instance.showInterstitialAtBreak();
  }

  @override
  Widget build(BuildContext context) => AdScaffold(
        appBar: AppBar(
          title: Text(appConfig.appName),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutSettingsPage(config: appConfig)),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(onPressed: _add, child: const Icon(Icons.add)),
        body: Center(child: Text('$_count', style: Theme.of(context).textTheme.displayLarge)),
      );
}
