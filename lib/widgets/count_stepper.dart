import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/formatters.dart';

/// A small integer stepper used for counts such as pockets or quantity.
///
/// The minus/plus controls are fixed-size icon buttons so the row never
/// overflows on a 320 dp screen with a large font scale.
class CountStepper extends StatefulWidget {
  const CountStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.enabled = true,
    this.helperText,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool enabled;
  final String? helperText;

  @override
  State<CountStepper> createState() => _CountStepperState();
}

class _CountStepperState extends State<CountStepper> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  Widget _stepButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(width: 24, height: 40, child: Icon(icon, size: 18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    final bool canDecrease = widget.enabled && widget.value > widget.min;
    final bool canIncrease = widget.enabled && widget.value < widget.max;
    final String valueText = formatNumber(context, widget.value);

    return Focus(
      focusNode: _focusNode,
      child: GestureDetector(
        onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
        child: InputDecorator(
          isFocused: _focusNode.hasFocus && widget.enabled,
          decoration: InputDecoration(
            labelText: widget.label,
            helperText: widget.helperText,
            enabled: widget.enabled,
          ),
          child: Directionality(
            // The count and its buttons keep a stable order in RTL layouts too.
            textDirection: TextDirection.ltr,
            child: Row(
              children: <Widget>[
                _stepButton(
                  icon: Icons.remove_rounded,
                  tooltip: l10n.decreaseTooltip,
                  enabled: canDecrease,
                  onPressed: () => widget.onChanged(widget.value - 1),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      valueText,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                _stepButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.increaseTooltip,
                  enabled: canIncrease,
                  onPressed: () => widget.onChanged(widget.value + 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
