import 'package:flutter/material.dart';

import '../utils/haptics.dart';

/// Custom four-slot bottom bar with a raised Add action.
///
/// Slot order is Customers, Add, Orders, Settings. `selectedIndex` follows the
/// shell's existing convention (0 = Customers, 1 = Add, 2 = Orders,
/// 3 = Settings); index 1 is an action and is never selected.
class AppBottomBar extends StatefulWidget {
  const AppBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onAdd,
    required this.customersLabel,
    required this.addLabel,
    required this.ordersLabel,
    required this.settingsLabel,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onAdd;
  final String customersLabel;
  final String addLabel;
  final String ordersLabel;
  final String settingsLabel;

  static const double barHeight = 64;
  static const double addButtonSize = 56;
  static const double addRaise = 16;

  @override
  State<AppBottomBar> createState() => _AppBottomBarState();
}

class _AppBottomBarState extends State<AppBottomBar> {
  static const Duration _animationDuration = Duration(milliseconds: 200);
  static const Curve _animationCurve = Curves.easeOutCubic;

  double _addScale = 1;

  Future<void> _pressAdd() async {
    Haptics.light();
    if (mounted) setState(() => _addScale = 0.88);
    widget.onAdd();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (mounted) setState(() => _addScale = 1);
  }

  /// Converts the shell index to the index of the tab slot (skipping Add).
  int get _selectedSlot {
    switch (widget.selectedIndex) {
      case 2:
        return 1;
      case 3:
        return 2;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: AppBottomBar.barHeight,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double slotWidth = constraints.maxWidth / 4;
            return Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.10),
                        offset: const Offset(0, -2),
                        blurRadius: 12,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: <Widget>[
                      _tab(
                        context,
                        slot: 0,
                        index: 0,
                        icon: Icons.people_outline,
                        selectedIcon: Icons.people,
                        label: widget.customersLabel,
                      ),
                      _addSlot(context),
                      _tab(
                        context,
                        slot: 2,
                        index: 2,
                        icon: Icons.receipt_long_outlined,
                        selectedIcon: Icons.receipt_long,
                        label: widget.ordersLabel,
                      ),
                      _tab(
                        context,
                        slot: 3,
                        index: 3,
                        icon: Icons.settings_outlined,
                        selectedIcon: Icons.settings,
                        label: widget.settingsLabel,
                      ),
                    ],
                  ),
                ),
                AnimatedPositioned(
                  duration: _animationDuration,
                  curve: _animationCurve,
                  left: _selectedSlot * slotWidth + (slotWidth - 24) / 2,
                  bottom: 6,
                  width: 24,
                  height: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context, {
    required int slot,
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool selected = widget.selectedIndex == index;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkResponse(
          onTap: () {
            Haptics.selection();
            widget.onDestinationSelected(index);
          },
          containedInkWell: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                duration: _animationDuration,
                curve: _animationCurve,
                builder: (BuildContext context, Color? color, Widget? child) {
                  return Icon(
                    selected ? selectedIcon : icon,
                    color: color,
                    size: 22,
                  );
                },
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: _animationDuration,
                curve: _animationCurve,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addSlot(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: <Widget>[
          Positioned(
            top: -AppBottomBar.addRaise,
            child: AnimatedScale(
              scale: _addScale,
              duration: const Duration(milliseconds: 120),
              curve: _animationCurve,
              child: GestureDetector(
                onTap: _pressAdd,
                child: Container(
                  width: AppBottomBar.addButtonSize,
                  height: AppBottomBar.addButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary,
                    border: Border.all(color: colors.surface, width: 3),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.25),
                        offset: const Offset(0, 3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person_add_alt_1,
                    color: colors.onPrimary,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppBottomBar.barHeight),
          Positioned(
            bottom: 6,
            left: 0,
            right: 0,
            child: Text(
              widget.addLabel,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
