import 'package:flutter/material.dart';

import '../../utils/formatters.dart';

/// Duration of the single entrance controller.
const Duration _kEntranceDuration = Duration(milliseconds: 1250);
const Curve _kCurve = Curves.easeOutCubic;

/// One controller drives every entrance block with staggered intervals.
class DashboardAnimator {
  DashboardAnimator({required TickerProvider vsync})
    : controller = AnimationController(
        vsync: vsync,
        duration: _kEntranceDuration,
      ) {
    for (int index = 0; index < 8; index++) {
      final double start = (index * 90) / _kEntranceDuration.inMilliseconds;
      final double end = (index * 90 + 450) / _kEntranceDuration.inMilliseconds;
      entrances.add(
        CurvedAnimation(
          parent: controller,
          curve: Interval(start, end > 1 ? 1 : end, curve: _kCurve),
        ),
      );
    }
  }

  final AnimationController controller;
  final List<Animation<double>> entrances = <Animation<double>>[];

  Animation<double> entrance(int index) => entrances[index.clamp(0, 7)];

  /// Ring sweep: 1000ms starting at 250ms.
  Animation<double> get ringSweep => CurvedAnimation(
    parent: controller,
    curve: const Interval(0.2, 1, curve: _kCurve),
  );

  void playOnce() {
    if (!controller.isCompleted && !controller.isAnimating) {
      controller.forward();
    }
  }

  void dispose() => controller.dispose();
}

bool motionEnabled(BuildContext context) =>
    !MediaQuery.of(context).disableAnimations;

/// Fades in and slides up 14dp, or shows the final state for reduced motion.
class DashboardEntrance extends StatelessWidget {
  const DashboardEntrance({
    super.key,
    required this.animation,
    required this.enabled,
    required this.child,
  });

  final Animation<double> animation;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(begin: const Offset(0, 14 / 450), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}

/// Counts from [begin] to [value] with Western digits and tabular figures.
///
/// [delay] is supported without a second AnimationController so the ring and
/// numbers stay in sync with the single entrance controller budget.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.enabled,
    this.begin,
    this.duration = const Duration(milliseconds: 800),
    this.delay = Duration.zero,
    this.prefix = '',
    this.style,
  });

  final double value;
  final double? begin;
  final bool enabled;
  final Duration duration;
  final Duration delay;
  final String prefix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    String text(double number) =>
        '$prefix${formatWesternNumber(number.round())}';
    if (!enabled) return Text(text(value), style: style);

    final double from = begin ?? 0;
    final Duration total = duration + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      builder: (BuildContext context, double progress, Widget? child) {
        final double raw =
            ((progress * total.inMilliseconds) - delay.inMilliseconds) /
            duration.inMilliseconds;
        final double eased = _kCurve.transform(raw.clamp(0.0, 1.0));
        return Text(
          text(from + (value - from) * eased),
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

/// Shared 0.98 press feedback for tiles and pills.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.onTap,
    required this.child,
    this.enabled = true,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.98,
      upperBound: 1,
    )..value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(_) {
    if (widget.enabled && motionEnabled(context)) _controller.reverse();
  }

  void _up(TapUpDetails details) {
    if (widget.enabled && motionEnabled(context)) _controller.forward();
  }

  void _cancel() {
    if (widget.enabled && motionEnabled(context)) _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.enabled ? _down : null,
      onTapUp: widget.enabled ? _up : null,
      onTapCancel: widget.enabled ? _cancel : null,
      onTap: widget.enabled ? widget.onTap : null,
      child: ScaleTransition(scale: _controller, child: widget.child),
    );
  }
}
