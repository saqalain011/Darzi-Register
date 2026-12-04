import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme.dart';

/// Shared loading wrapper.
///
/// The skeleton is shown immediately on the first load, stays visible for at
/// least [minDuration], then cross-fades to the real content. Later silent
/// refreshes keep the old content on screen because [isLoading] never becomes
/// true for them.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    required this.isLoading,
    required this.child,
    this.minDuration = const Duration(milliseconds: 500),
    this.fadeDuration = const Duration(milliseconds: 250),
  });

  final bool isLoading;
  final Widget child;
  final Duration minDuration;
  final Duration fadeDuration;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> {
  bool _showSkeleton = false;
  DateTime? _started;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _showSkeleton = widget.isLoading;
    if (_showSkeleton) _started = DateTime.now();
  }

  @override
  void didUpdateWidget(covariant AppSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _timer?.cancel();
      _showSkeleton = true;
      _started = DateTime.now();
    } else if (!widget.isLoading && _showSkeleton) {
      final Duration elapsed = DateTime.now().difference(
        _started ?? DateTime.now(),
      );
      final Duration remaining = widget.minDuration - elapsed;
      if (remaining <= Duration.zero) {
        _showSkeleton = false;
      } else {
        _timer?.cancel();
        _timer = Timer(remaining, _hide);
      }
    }
  }

  void _hide() {
    if (!mounted) return;
    setState(() => _showSkeleton = false);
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
      child: widget.child,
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
