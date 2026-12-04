import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../ui/design/design_tokens.dart';
import '../utils/formatters.dart';
import 'fraction_chips.dart';
import 'measurement_spacing.dart';

/// Free-text remarks field with fraction chips while focused.
///
/// A tapped chip inserts plain text at the cursor. If the previous character
/// is a digit, a space is inserted first, so "38" becomes "38 1/2".
class RemarksField extends StatefulWidget {
  const RemarksField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    this.maxLines = 3,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onVoiceInput,
    this.isListening = false,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final int maxLines;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onVoiceInput;
  final bool isListening;

  @override
  State<RemarksField> createState() => _RemarksFieldState();
}

class _RemarksFieldState extends State<RemarksField> {
  late final FocusNode _focusNode;
  late final bool _ownsFocusNode;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = (widget.focusNode ?? FocusNode())
      ..addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {});
    if (!_focusNode.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? context = _focusNode.context;
      if (context == null || !context.mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: DesignTokens.motion,
        curve: Curves.easeOut,
        alignment: 0.35,
      );
    });
  }

  void _insertFraction(double fraction) {
    final String fractionText = _fractionLabel(fraction);
    final TextEditingValue value = widget.controller.value;
    final int start = value.selection.start;
    final int end = value.selection.end;
    final String before = value.text.substring(0, start);
    final String after = value.text.substring(end);

    final bool previousIsDigit =
        start > 0 && RegExp(r'\d').hasMatch(value.text[start - 1]);
    final String inserted = '${previousIsDigit ? ' ' : ''}$fractionText';

    widget.controller.value = TextEditingValue(
      text: '$before$inserted$after',
      selection: TextSelection.collapsed(offset: start + inserted.length),
    );
    _focusNode.requestFocus();
  }

  String _fractionLabel(double fraction) =>
      formatMeasurementText(fraction, step: 0.25);

  @override
  Widget build(BuildContext context) {
    final bool focused = _focusNode.hasFocus && widget.enabled;
    final TextDirection direction = Directionality.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          maxLines: widget.maxLines,
          minLines: 1,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onFieldSubmitted,
          textAlign: direction == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left,
          decoration: InputDecoration(
            labelText: widget.label,
            suffixIcon: widget.onVoiceInput == null
                ? null
                : IconButton(
                    tooltip: widget.isListening
                        ? l10n.listening
                        : l10n.microphoneButton,
                    onPressed: widget.onVoiceInput,
                    icon: Icon(
                      widget.isListening ? Icons.mic : Icons.mic_none,
                      color: widget.isListening ? colors.primary : null,
                    ),
                  ),
          ),
        ),
        AnimatedSize(
          duration: DesignTokens.motion,
          curve: Curves.easeOut,
          child: focused
              ? Padding(
                  padding: const EdgeInsets.only(
                    top: MeasurementSpacing.chipGap,
                  ),
                  child: FractionChips(step: 0.25, onSelected: _insertFraction),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
