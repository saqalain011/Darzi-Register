import 'package:flutter/material.dart';

import '../utils/haptics.dart';
import 'app_spacing.dart';

/// A checkbox styled like the app's other inputs: same height, rounded
/// outline, surface colour and blue focus border. Tapping anywhere toggles it.
class InputCheckbox extends StatefulWidget {
  const InputCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  State<InputCheckbox> createState() => _InputCheckboxState();
}

class _InputCheckboxState extends State<InputCheckbox> {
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool focused = _focusNode.hasFocus && widget.enabled;
    final BorderSide side = BorderSide(
      color: focused ? colors.primary : colors.outlineVariant,
      width: focused ? 2 : 1,
    );

    return Focus(
      focusNode: _focusNode,
      child: Semantics(
        container: true,
        checked: widget.value,
        label: widget.label,
        child: InkWell(
          onTap: widget.enabled
              ? () {
                  Haptics.selection();
                  _focusNode.requestFocus();
                  widget.onChanged(!widget.value);
                }
              : null,
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color:
                  theme.inputDecorationTheme.fillColor ??
                  colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
              border: Border.fromBorderSide(side),
            ),
            child: Row(
              children: <Widget>[
                AbsorbPointer(
                  child: Checkbox(
                    value: widget.value,
                    onChanged: null,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface,
                    ),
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
