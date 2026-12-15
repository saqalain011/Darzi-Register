import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../ui/design/order_status_colors.dart';

/// One slot in [AppBottomBar]. Set [isAdd] for the action slot.
class AppBottomBarDestination {
  const AppBottomBarDestination({
    required this.index,
    required this.icon,
    required this.label,
    this.isAdd = false,
    this.badge = 0,
  });

  final int index;
  final IconData icon;
  final String label;
  final bool isAdd;
  final int badge;
}

/// Flat, WhatsApp-style bottom bar driven by a destinations list.
class AppBottomBar extends StatefulWidget {
  const AppBottomBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onAdd,
  });

  final List<AppBottomBarDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onAdd;

  static const double barHeight = 64;

  @override
  State<AppBottomBar> createState() => _AppBottomBarState();
}

class _AppBottomBarState extends State<AppBottomBar> {
  static const Duration _duration = Duration(milliseconds: 200);
  static const Curve _curve = Curves.easeOutCubic;

  double _addScale = 1;

  Future<void> _pressAdd() async {
    if (mounted) setState(() => _addScale = 0.94);
    widget.onAdd();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (mounted) setState(() => _addScale = 1);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final OrderStatusColors ui = OrderStatusColors.of(context);

    return Skeleton.ignore(
      child: SafeArea(
        top: false,
        child: Container(
          height: AppBottomBar.barHeight,
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              top: BorderSide(color: colors.outlineVariant, width: 1),
            ),
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double slotWidth =
                  constraints.maxWidth / widget.destinations.length;
              final double pillWidth = (slotWidth - 12)
                  .clamp(0.0, 56.0)
                  .toDouble();

              return Row(
                children: <Widget>[
                  for (final AppBottomBarDestination destination
                      in widget.destinations)
                    SizedBox(
                      width: slotWidth,
                      child: destination.isAdd
                          ? _addSlot(destination, colors, pillWidth)
                          : _tab(destination, colors, ui, pillWidth),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tab(
    AppBottomBarDestination destination,
    ColorScheme colors,
    OrderStatusColors ui,
    double pillWidth,
  ) {
    final bool selected = widget.selectedIndex == destination.index;
    final Color iconColor = selected ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: () => widget.onDestinationSelected(destination.index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedScale(
                  scale: selected ? 1 : 0.7,
                  duration: _duration,
                  curve: _curve,
                  child: AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: _duration,
                    curve: _curve,
                    child: Container(
                      width: pillWidth,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? colors.primary.withValues(alpha: 0.22)
                            : ui.selectedChipBg,
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
                TweenAnimationBuilder<Color?>(
                  duration: _duration,
                  curve: _curve,
                  tween: ColorTween(end: iconColor),
                  builder: (BuildContext context, Color? color, Widget? child) {
                    return Icon(destination.icon, size: 22, color: color);
                  },
                ),
                if (destination.badge > 0)
                  Positioned.directional(
                    textDirection: Directionality.of(context),
                    top: -4,
                    end: -6,
                    child: _Badge(
                      count: destination.badge,
                      background: ui.badgeBg,
                      foreground: ui.badgeText,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: _duration,
              curve: _curve,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? colors.onSurface : colors.onSurfaceVariant,
              ),
              child: Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addSlot(
    AppBottomBarDestination destination,
    ColorScheme colors,
    double pillWidth,
  ) {
    return Semantics(
      button: true,
      child: InkResponse(
        onTap: _pressAdd,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedScale(
              scale: _addScale,
              duration: const Duration(milliseconds: 100),
              curve: _curve,
              child: Container(
                width: pillWidth,
                height: 30,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Icon(
                    destination.icon,
                    size: 22,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.count,
    required this.background,
    required this.foreground,
  });

  final int count;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final String text = count > 99 ? '99+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    );
  }
}
