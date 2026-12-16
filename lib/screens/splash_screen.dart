import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/shop_profile.dart';
import '../ui/design/design_tokens.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'shop_setup_screen.dart';

/// Picks the first real screen after the animated splash.
///
/// Signed out -> login. Signed in but the first-run shop setup is missing ->
/// shop setup. Otherwise the dashboard shell.
class StartupRouter extends StatefulWidget {
  const StartupRouter({
    super.key,
    required this.preload,
    this.resolveDestination,
  });

  final Future<void> preload;

  /// Test seam so widget tests can open [MainShell] without Firebase.
  final Future<Widget> Function()? resolveDestination;

  @override
  State<StartupRouter> createState() => _StartupRouterState();
}

class _StartupRouterState extends State<StartupRouter> {
  bool _finished = false;

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    Widget destination;
    try {
      destination = await (widget.resolveDestination ?? _defaultDestination)();
    } catch (error) {
      debugPrint('Startup routing failed: $error');
      destination = const LoginScreen();
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  Future<Widget> _defaultDestination() async {
    if (AuthService.instance.currentUser == null) return const LoginScreen();
    final bool setupDone = await ShopProfileStore.instance.isSetupDone();
    return setupDone ? const MainShell() : const ShopSetupScreen();
  }

  @override
  Widget build(BuildContext context) =>
      SplashScreen(preload: widget.preload, onDone: _finish);
}

/// Animated on every launch; waits for both the animation and the preload.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.preload, required this.onDone});

  final Future<void> preload;
  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  Timer? _timer;
  bool _animationDone = false;
  bool _dataDone = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    widget.preload.whenComplete(() {
      if (!mounted) return;
      setState(() => _dataDone = true);
      _maybeFinish();
    });
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _animationDone = true;
        _maybeFinish();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Remove the native splash only after the Flutter splash has painted.
      FlutterNativeSplash.remove();
      if (MediaQuery.disableAnimationsOf(context)) {
        _timer = Timer(const Duration(milliseconds: 400), () {
          _animationDone = true;
          _maybeFinish();
        });
        return;
      }
      _controller.forward();
    });
  }

  void _maybeFinish() {
    if (_done || !_animationDone || !_dataDone) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final AppLocalizations l10n = AppLocalizations.of(context);

    final Widget logo = Image.asset(
      DesignTokens.splashLogoAsset,
      width: 96,
      height: 96,
      fit: BoxFit.contain,
    );
    final Widget tagline = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Text(
        l10n.splashTagline,
        textAlign: TextAlign.center,
        maxLines: 2,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    );

    final Animation<double> logoAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.375, curve: Curves.easeOut),
    );
    final Animation<double> taglineAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2917, 0.5833, curve: Curves.easeOut),
    );

    return Scaffold(
      body: ColoredBox(
        color: colors.surface,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (reduceMotion)
                logo
              else
                FadeTransition(
                  opacity: logoAnimation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.92,
                      end: 1,
                    ).animate(logoAnimation),
                    child: logo,
                  ),
                ),
              const SizedBox(height: 20),
              if (reduceMotion)
                tagline
              else
                FadeTransition(
                  opacity: taglineAnimation,
                  child: AnimatedBuilder(
                    animation: taglineAnimation,
                    builder: (BuildContext context, Widget? child) =>
                        Transform.translate(
                          offset: Offset(0, 8 * (1 - taglineAnimation.value)),
                          child: child,
                        ),
                    child: tagline,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
