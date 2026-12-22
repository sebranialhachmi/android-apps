import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';
import 'brand.dart';
import 'first_setup.dart';
import 'prefs.dart';
import 'lang.dart';
import 'widgets.dart';

const _onboardedKey = 'app_core.onboarded.v1';

/// أول ما يظهر عند فتح التطبيق: شاشة البداية، ثم صفحات الترحيب عند أول فتح فقط،
/// ثم الصفحة الرئيسية.
class AppEntry extends StatefulWidget {
  const AppEntry({super.key, required this.config, required this.home});

  final AppConfig config;
  final Widget home;

  @override
  State<AppEntry> createState() => _AppEntryState();
}

enum _Stage { splash, onboarding, setup, home }

/// دخل المستخدم التطبيق مرة في هذه الجلسة (لا نعيد شاشة البداية عند تبديل المظهر).
bool _enteredOnce = false;

class _AppEntryState extends State<AppEntry> {
  _Stage _stage = _enteredOnce ? _Stage.home : _Stage.splash;
  bool _onboarded = true;

  bool get _needsSetup => (widget.config.usesCurrency && !CorePrefs.currencyChosen) || (widget.config.englishReady && !CorePrefs.languageChosen);

  @override
  void initState() {
    super.initState();
    if (!_enteredOnce) _prepare();
  }

  Future<void> _prepare() async {
    final prefsFuture = SharedPreferences.getInstance();
    await Future.wait([prefsFuture, Future<void>.delayed(const Duration(milliseconds: 1700))]);
    final prefs = await prefsFuture;
    _onboarded = prefs.getBool(_onboardedKey) ?? false;
    if (!mounted) return;
    setState(() {
      _stage = (!_onboarded && widget.config.onboarding.isNotEmpty)
          ? _Stage.onboarding
          : (_needsSetup ? _Stage.setup : _Stage.home);
      if (_stage == _Stage.home) _enteredOnce = true;
    });
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
    if (mounted) {
      setState(() {
        _stage = _needsSetup ? _Stage.setup : _Stage.home;
        if (_stage == _Stage.home) _enteredOnce = true;
      });
    }
  }

  void _finishSetup() => setState(() {
        _stage = _Stage.home;
        _enteredOnce = true;
      });

  @override
  Widget build(BuildContext context) {
    final child = switch (_stage) {
      _Stage.splash => SplashScreen(config: widget.config),
      _Stage.onboarding => OnboardingScreen(config: widget.config, onDone: _finishOnboarding),
      _Stage.setup => FirstSetupScreen(config: widget.config, onDone: _finishSetup),
      _Stage.home => widget.home,
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 550),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: Tween(begin: .97, end: 1.0).animate(anim), child: child),
      ),
      child: KeyedSubtree(key: ValueKey(_stage), child: child),
    );
  }
}

/// شاشة البداية: خلفية خضراء متدرجة، شعار التطبيق يظهر بحركة ناعمة، والاسم تحته.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.config});
  final AppConfig config;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logo = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, .6, curve: Curves.elasticOut),
    );
    final text = CurvedAnimation(
      parent: _c,
      curve: const Interval(.35, .85, curve: Curves.easeOutCubic),
    );
    final ring = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 1, curve: Curves.easeOut),
    );
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: Brand.deepGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: HeaderBubbles())),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => SizedBox(
                      width: 190,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Opacity(
                            opacity: (1 - ring.value).clamp(0, 1) * .5,
                            child: Container(
                              width: 120 + 70 * ring.value,
                              height: 120 + 70 * ring.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: logo.value,
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(34),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: .10),
                                    blurRadius: 30,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: widget.config.mark(60, color: Brand.green),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeTransition(
                    opacity: text,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, .4), end: Offset.zero).animate(text),
                      child: Column(
                        children: [
                          Text(
                            widget.config.name,
                            style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
                          ),
                          if (widget.config.taglineText != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              widget.config.taglineText!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: .85)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 48,
              child: FadeTransition(
                opacity: text,
                child: const Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// صفحات الترحيب عند أول فتح: رسم أعلى الصفحة، عنوان، وشرح، ونقاط تقدّم.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.config, required this.onDone});

  final AppConfig config;
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  List<OnboardingItem> get _items => widget.config.onboarding;
  bool get _last => _page == _items.length - 1;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _next() {
    if (_last) {
      widget.onDone();
    } else {
      _pc.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final headerH = size.height * .48;
    // الرسم داخل الترويسة الخضراء، والنص يبدأ تحتها مباشرة.
    final artH = (headerH - MediaQuery.paddingOf(context).top - 56 - 40).clamp(160.0, 320.0);
    return Scaffold(
      backgroundColor: Brand.surface,
      body: Stack(
        children: [
          // ترويسة خضراء منحنية في الأعلى.
          ClipPath(
            clipper: _WaveClipper(),
            child: Container(
              height: headerH,
              decoration: BoxDecoration(gradient: Brand.deepGradient),
              child: const CustomPaint(painter: HeaderBubbles(), size: Size.infinite),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Icon(widget.config.icon, color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                      Text(widget.config.name, style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                      const Spacer(),
                      AnimatedOpacity(
                        opacity: _last ? 0 : 1,
                        duration: const Duration(milliseconds: 250),
                        child: TextButton(
                          onPressed: _last ? null : widget.onDone,
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          child: Text(tr('تخطّي', 'Skip')),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pc,
                    itemCount: _items.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) =>
                        _OnboardPage(item: _items[i], index: i, pageController: _pc, artHeight: artH),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Row(
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          width: i == _page ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? Brand.green : Brand.line,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      const Spacer(),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: FilledButton.icon(
                          onPressed: _next,
                          icon: Icon(_last ? Icons.check_rounded : Icons.arrow_forward_rounded),
                          label: Text(_last ? tr('ابدأ الآن', 'Get started') : tr('التالي', 'Next')),
                          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 26)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({required this.item, required this.index, required this.pageController, required this.artHeight});

  final OnboardingItem item;
  final int index;
  final PageController pageController;
  final double artHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: pageController,
      builder: (context, _) {
        final page = pageController.hasClients && pageController.position.haveDimensions
            ? pageController.page ?? 0
            : 0.0;
        final delta = (index - page).clamp(-1.0, 1.0);
        return Column(
          children: [
            SizedBox(
              height: artHeight,
              child: Center(
                child: Transform.translate(
                  offset: Offset(delta * 60, 0),
                  child: Transform.scale(
                    scale: 1 - delta.abs() * .25,
                    child: _Art(icon: item.icon),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 64),
            Opacity(
              opacity: (1 - delta.abs() * 1.4).clamp(0.0, 1.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(color: Brand.greenDeep),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item.body,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(color: Brand.inkSoft, height: 1.7),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// رسم الترحيب: بطاقة بيضاء زجاجية فيها الأيقونة، وحولها دوائر وعناصر صغيرة.
class _Art extends StatelessWidget {
  const _Art({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)),
          ),
          Container(
            width: 172,
            height: 172,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)),
          ),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Brand.surface,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: .10), blurRadius: 30, offset: const Offset(0, 16)),
              ],
            ),
            child: Icon(icon, size: 62, color: Brand.green),
          ),
          const PositionedDirectional(top: 26, end: 30, child: _Dot(14, Brand.gold)),
          const PositionedDirectional(bottom: 34, start: 22, child: _Dot(18, Colors.white)),
          PositionedDirectional(top: 70, start: 14, child: _Dot(8, Brand.greenLight)),
          PositionedDirectional(
            bottom: 40,
            end: 16,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Brand.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: Brand.softShadow(2),
              ),
              child: Icon(Icons.check_rounded, color: Brand.green, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.size, this.color);
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final h = size.height;
    final w = size.width;
    return Path()
      ..lineTo(0, h - 60)
      ..quadraticBezierTo(w * .25, h, w * .55, h - 34)
      ..quadraticBezierTo(w * .82, h - 64, w, h - 22)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
