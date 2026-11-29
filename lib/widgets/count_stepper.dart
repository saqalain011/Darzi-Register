import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/formatters.dart';
import '../utils/haptics.dart';

/// A small integer stepper used for counts such as pockets or quantity.
///
/// It uses rounded plus/minus icons so it cannot be confused with the single
/// `Icons.add` in the bottom navigation bar.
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
                IconButton(
                  tooltip: l10n.decreaseTooltip,
                  onPressed: canDecrease
                      ? () {
                          Haptics.selection();
                          widget.onChanged(widget.value - 1);
                        }
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                  visualDensity: VisualDensity.compact,
                ),
                Expanded(
                  child: Text(
                    valueText,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.increaseTooltip,
                  onPressed: canIncrease
                      ? () {
                          Haptics.selection();
                          widget.onChanged(widget.value + 1);
                        }
                      : null,
                  icon: const Icon(Icons.add_rounded),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
