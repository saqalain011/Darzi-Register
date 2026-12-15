import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme.dart';

/// Shared loading wrapper.
///
/// A skeleton is considered only for the very first load after the app starts,
/// and only when that load is still pending after [delay]. Tab switches,
/// pull-to-refresh and silent refreshes never show it.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    required this.isLoading,
    required this.child,
    this.fakeChild,
    this.delay = const Duration(milliseconds: 300),
    this.fadeDuration = const Duration(milliseconds: 250),
  });

  final bool isLoading;

  /// The real screen built from the real data.
  final Widget child;

  /// The *same* screen widgets built from fake data. Used only while shimmering.
  final Widget? fakeChild;

  final Duration delay;
  final Duration fadeDuration;

  static bool _firstLoadConsumed = false;

  /// Test hook: lets each test exercise the first-load path.
  static void resetFirstLoadForTesting() => _firstLoadConsumed = false;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> {
  bool _loading = false;
  bool _showSkeleton = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loading = widget.isLoading;
    _maybeStartFirstLoadGate();
  }

  @override
  void didUpdateWidget(covariant AppSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loading = widget.isLoading;
    if (!_loading) {
      _timer?.cancel();
      if (_showSkeleton) setState(() => _showSkeleton = false);
      return;
    }
    _maybeStartFirstLoadGate();
  }

  void _maybeStartFirstLoadGate() {
    if (!_loading || AppSkeleton._firstLoadConsumed) return;
    AppSkeleton._firstLoadConsumed = true;
    _timer?.cancel();
    _timer = Timer(widget.delay, () {
      if (!mounted || !_loading) return;
      setState(() => _showSkeleton = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final Color base = dark
        ? AppTheme.skeletonBaseDark
        : AppTheme.skeletonBaseLight;
    final Color highlight = dark
        ? AppTheme.skeletonHighlightDark
        : AppTheme.skeletonHighlightLight;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final PaintingEffect effect = reduceMotion
        ? SolidColorEffect(color: base)
        : ShimmerEffect(
            baseColor: base,
            highlightColor: highlight,
            duration: const Duration(milliseconds: 1200),
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
          );

    final Widget skeletonized = Skeletonizer(
      enabled: _showSkeleton,
      effect: effect,
      ignorePointers: true,
      child: _showSkeleton && widget.fakeChild != null
          ? widget.fakeChild!
          : widget.child,
    );

    return IgnorePointer(
      ignoring: _showSkeleton,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : widget.fadeDuration,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: ValueKey<bool>(_showSkeleton),
          child: skeletonized,
        ),
      ),
    );
  }
}
