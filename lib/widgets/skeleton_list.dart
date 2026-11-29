import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Shows a skeleton version of a list while [isLoading] is true, and [child]
/// once loading has finished.
///
/// The skeleton is kept on screen for at least [minimumDuration] so a fast
/// database read does not make it flash for a single frame.
class SkeletonList extends StatefulWidget {
  const SkeletonList({
    super.key,
    required this.isLoading,
    required this.itemCount,
    required this.itemBuilder,
    required this.child,
    this.minimumDuration = const Duration(milliseconds: 400),
  });

  /// Whether the real content is still loading.
  final bool isLoading;

  /// Number of dummy tiles shown while loading.
  final int itemCount;

  /// Builds one dummy tile. Its text is skeletonized, so fake data is fine.
  final IndexedWidgetBuilder itemBuilder;

  /// The real list shown after loading.
  final Widget child;

  /// Minimum time the skeleton stays visible.
  final Duration minimumDuration;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _hideTimer;
  late bool _showSkeleton = widget.isLoading;

  @override
  void initState() {
    super.initState();
    if (_showSkeleton) _stopwatch.start();
  }

  @override
  void didUpdateWidget(covariant SkeletonList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading == oldWidget.isLoading) return;

    _hideTimer?.cancel();

    if (widget.isLoading) {
      // Loading started (again): restart the minimum-duration clock.
      _stopwatch
        ..reset()
        ..start();
      _showSkeleton = true;
    } else {
      _stopwatch.stop();
      final int remainingMs =
          widget.minimumDuration.inMilliseconds -
          _stopwatch.elapsedMilliseconds;

      if (remainingMs <= 0) {
        _showSkeleton = false;
      } else {
        // Keep the skeleton a little longer, then reveal the real list.
        _hideTimer = Timer(Duration(milliseconds: remainingMs), () {
          if (mounted) setState(() => _showSkeleton = false);
        });
      }
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showSkeleton) return widget.child;

    final ColorScheme colors = Theme.of(context).colorScheme;

    return Skeletonizer(
      // Theme colours keep the shimmer correct in light and dark mode.
      effect: ShimmerEffect(
        baseColor: colors.surfaceContainerHighest,
        highlightColor: colors.surfaceContainerLow,
      ),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: widget.itemCount,
        itemBuilder: widget.itemBuilder,
      ),
    );
  }
}
