import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../ui/design/app_icons.dart';
import '../../ui/design/design_tokens.dart';
import '../../ui/design/order_status_colors.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_spacing.dart';
import 'dashboard_animator.dart';
import 'dashboard_logic.dart';

/// Section title with a primary-coloured See all action.
class DashboardSectionHeader extends StatelessWidget {
  const DashboardSectionHeader({
    super.key,
    required this.title,
    required this.onSeeAll,
  });

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.listHorizontalPadding,
        end: AppSpacing.listHorizontalPadding,
        top: 22,
        bottom: 8,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(l10n.seeAll, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

/// One row used by the Ready, Due soon and Money to collect sections.
class DashboardTile extends StatelessWidget {
  const DashboardTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return PressableScale(
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            SizedBox(width: 40, height: 40, child: leading),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Square leading icon used by order rows.
class DashboardIconSquare extends StatelessWidget {
  const DashboardIconSquare({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final OrderStatusColors ui = OrderStatusColors.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: ui.iconTile,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: Icon(icon, size: 22, color: colors.primary)),
    );
  }
}

/// Circle leading avatar used by money rows.
class DashboardAvatar extends StatelessWidget {
  const DashboardAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final OrderStatusColors ui = OrderStatusColors.of(context);
    return Container(
      decoration: BoxDecoration(color: ui.pendingBg, shape: BoxShape.circle),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// Flat, green WhatsApp pill used for Notify and Remind.
class MessagePill extends StatelessWidget {
  const MessagePill({
    super.key,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrderStatusColors ui = OrderStatusColors.of(context);
    return PressableScale(
      enabled: enabled,
      onTap: onTap,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: ui.readyBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                AppIcons.whatsapp,
                size: 16,
                color: enabled ? ui.readyText : Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: enabled ? ui.readyText : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the three quick action tiles.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final OrderStatusColors ui = OrderStatusColors.of(context);
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: Material(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: ui.inProgressBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: colors.primary),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Round progress ring drawn without any animation package.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.label,
    required this.centerText,
    this.size = 76,
    this.beginProgress,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.enabled = true,
  });

  final double progress;
  final String label;
  final String centerText;
  final double size;
  final double? beginProgress;
  final Duration delay;
  final Duration duration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final OrderStatusColors ui = OrderStatusColors.of(context);
    return Semantics(
      label: label,
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: ProgressRingPainter(
              progress: progress.clamp(0.0, 1.0),
              color: ui.heroText,
              trackColor: ui.heroText.withValues(alpha: 0.25),
              stroke: 8,
            ),
            child: Center(
              child: Text(
                centerText,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter for the ring; accepts an animated progress value.
class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - stroke) / 2;
    final Paint track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final Paint arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966,
      6.283185307179586 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(ProgressRingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.stroke != stroke;
}

/// Seven daily bars. Each bar exposes its own accessibility label.
class WeekBars extends StatelessWidget {
  const WeekBars({
    super.key,
    required this.days,
    required this.labels,
    required this.todayLabel,
    required this.onDayTap,
    this.growth = 1,
    this.enabled = true,
    this.revision = 0,
  });

  final List<DayWorkload> days;
  final List<String> labels;
  final String todayLabel;
  final ValueChanged<int> onDayTap;

  /// 0 to 1 growth factor used by the entrance animation.
  final double growth;
  final bool enabled;
  final int revision;

  @override
  Widget build(BuildContext context) {
    final OrderStatusColors ui = OrderStatusColors.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final int max = days.fold<int>(
      0,
      (int value, DayWorkload day) => day.pieces > value ? day.pieces : value,
    );

    return RepaintBoundary(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final DayWorkload day in days)
            Expanded(
              child: _WeekBar(
                day: day,
                label: day.index == 0 ? todayLabel : labels[day.index],
                factor: max == 0 || day.pieces == 0
                    ? 0
                    : (day.pieces / max).clamp(0.0, 1.0),
                primary: colors.primary,
                tint: ui.barTint,
                busy: ui.busy,
                busyText: ui.busyText,
                growth: growth,
                enabled: enabled,
                revision: revision,
                onTap: () => onDayTap(day.index),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({
    required this.day,
    required this.label,
    required this.factor,
    required this.primary,
    required this.tint,
    required this.busy,
    required this.busyText,
    required this.growth,
    required this.enabled,
    required this.revision,
    required this.onTap,
  });

  final bool enabled;
  final int revision;
  final double growth;
  final DayWorkload day;
  final String label;
  final double factor;
  final Color primary;
  final Color tint;
  final Color busy;
  final Color busyText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color barColor = day.isBusiest
        ? busy
        : (day.isToday ? primary : tint);
    final Color labelColor = day.isBusiest
        ? busyText
        : day.isToday
        ? primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final double height = factor == 0 ? 4 : 4 + factor * 72;

    return Semantics(
      button: true,
      label: '$label ${day.pieces}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 148,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              _BarCount(
                text: '${day.pieces}',
                color: labelColor,
                bold: day.isBusiest,
                enabled: enabled,
                revision: revision,
              ),
              const SizedBox(height: 4),
              _BarGrowth(
                target: growth.clamp(0.0, 1.0),
                enabled: enabled,
                revision: revision,
                delay: const Duration(milliseconds: 300),
                duration: const Duration(milliseconds: 600),
                child: Container(
                  width: double.infinity,
                  height: height,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: day.isToday ? FontWeight.w700 : FontWeight.normal,
                  color: labelColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scales a bar from its baseline using only a transform.
class _BarGrowth extends StatelessWidget {
  const _BarGrowth({
    required this.target,
    required this.enabled,
    required this.revision,
    required this.delay,
    required this.duration,
    required this.child,
  });

  final double target;
  final bool enabled;
  final int revision;
  final Duration delay;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Transform.scale(
        scaleY: target,
        alignment: Alignment.bottomCenter,
        child: child,
      );
    }
    final Duration total = duration + delay;
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(revision),
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      builder: (BuildContext context, double progress, Widget? child) {
        final double raw =
            ((progress * total.inMilliseconds) - delay.inMilliseconds) /
            duration.inMilliseconds;
        final double eased = Curves.easeOutCubic.transform(raw.clamp(0.0, 1.0));
        return Transform.scale(
          scaleY: target * eased,
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Fades the count label above a bar after 700ms.
class _BarCount extends StatelessWidget {
  const _BarCount({
    required this.text,
    required this.color,
    required this.bold,
    required this.enabled,
    required this.revision,
  });

  final String text;
  final Color color;
  final bool bold;
  final bool enabled;
  final int revision;

  @override
  Widget build(BuildContext context) {
    final Widget label = Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: bold ? FontWeight.w500 : FontWeight.normal,
        color: color,
      ),
    );
    if (!enabled) return label;
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(revision),
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      builder: (BuildContext context, double progress, Widget? child) {
        final double raw = ((progress * 1000) - 700) / 300;
        return Opacity(opacity: raw.clamp(0.0, 1.0), child: label);
      },
    );
  }
}

/// Four monthly bars with the current bucket highlighted.
class MonthBars extends StatelessWidget {
  const MonthBars({
    super.key,
    required this.amounts,
    required this.currentBucket,
    required this.labels,
    this.growth = 1,
    this.enabled = true,
    this.revision = 0,
  });

  final List<double> amounts;
  final int currentBucket;
  final List<String> labels;
  final double growth;
  final bool enabled;
  final int revision;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final OrderStatusColors ui = OrderStatusColors.of(context);
    final double max = amounts.fold<double>(
      0,
      (double value, double amount) => amount > value ? amount : value,
    );

    return RepaintBoundary(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (int index = 0; index < 4; index++)
            Expanded(
              child: Semantics(
                label: '${labels[index]} ${amounts[index].round()}',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      _BarGrowth(
                        target: growth.clamp(0.0, 1.0),
                        enabled: enabled,
                        revision: revision + index,
                        delay: const Duration(milliseconds: 300),
                        duration: const Duration(milliseconds: 600),
                        child: Container(
                          width: double.infinity,
                          height: max == 0 || amounts[index] == 0
                              ? 4
                              : 4 + (amounts[index] / max) * 48,
                          decoration: BoxDecoration(
                            color: index == currentBucket
                                ? colors.primary
                                : ui.barTint,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Skeleton stand-ins for hero, week card and dashboard rows.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      effect: const SolidColorEffect(color: Color(0xFFE6EAF1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: 170,
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.listHorizontalPadding,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          AppCard(
            child: SizedBox(
              height: DesignTokens.heroMinHeight,
              child: Container(color: Colors.white),
            ),
          ),
          for (int index = 0; index < 3; index++)
            AppCard(
              child: SizedBox(
                height: 56,
                child: Container(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
