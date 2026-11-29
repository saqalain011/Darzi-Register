import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/formatters.dart';
import 'fraction_chips.dart';
import 'measurement_spacing.dart';

/// Displays a stored measurement as a whole number plus a smaller fraction.
///
/// This is the shared visual formatter: the field uses it when unfocused and
/// any other screen can use it for the same `15 1/2` look.
class MeasurementValueText extends StatelessWidget {
  const MeasurementValueText({
    super.key,
    required this.value,
    this.step = 0.25,
    this.style,
  });

  final double? value;
  final double step;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final TextStyle base =
        style ?? Theme.of(context).textTheme.titleMedium ?? const TextStyle();
    final ({String whole, String fraction}) parts = splitMeasurementValue(
      value,
      step,
    );

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (parts.whole.isNotEmpty) TextSpan(text: parts.whole, style: base),
          if (parts.fraction.isNotEmpty) ...<InlineSpan>[
            // Thin space: the fraction stays visually attached but never
            // glues onto the whole number ("38 1/2", never "381/2").
            const TextSpan(text: '\u2009'),
            TextSpan(text: parts.fraction, style: fractionStyle(base)),
          ],
        ],
      ),
      textAlign: TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Splits a formatted measurement into whole and fraction pieces.
({String whole, String fraction}) splitMeasurementValue(
  double? value,
  double step,
) {
  final String text = formatMeasurementText(value, step: step);
  if (text.isEmpty || text == '—') return (whole: '', fraction: '');

  // formatMeasurementText uses a thin space so the fraction stays attached;
  // split on any whitespace so the fraction can get its smaller glyph style.
  int space = text.indexOf('\u2009');
  if (space < 0) space = text.indexOf(' ');
  if (space >= 0) {
    return (
      whole: text.substring(0, space),
      fraction: text.substring(space + 1),
    );
  }
  if (text.contains('/')) return (whole: '', fraction: text);
  return (whole: text, fraction: '');
}

/// Fraction glyphs are about 60% of the whole-number size and keep the
/// surrounding weight so bold summary values stay bold in both halves.
TextStyle fractionStyle(TextStyle base) {
  final double size = base.fontSize ?? 16;
  return base.copyWith(
    fontSize: size * 0.6,
    fontWeight: base.fontWeight ?? FontWeight.w500,
  );
}

/// Input for one measurement in inches.
///
/// A plain outlined field. The whole number is typed with an integer keyboard;
/// the fraction is picked from 1/4, 1/2, 3/4 chips shown only while focused.
class MeasurementInput extends FormField<double> {
  MeasurementInput({
    super.key,
    required String label,
    super.initialValue,
    this.onChanged,
    this.step = 0.25,
    this.min = 0,
    this.max = 120,
    super.enabled = true,
    String? helperText,
    super.validator,
    super.autovalidateMode = AutovalidateMode.disabled,
  }) : super(
         builder: (FormFieldState<double> state) {
           return _MeasurementInputBody(
             label: label,
             value: state.value,
             errorText: state.errorText,
             helperText: helperText,
             onChanged: (double? value) {
               state.didChange(value);
               onChanged?.call(value);
             },
             step: step,
             min: min,
             max: max,
             enabled: enabled,
           );
         },
       );

  final ValueChanged<double?>? onChanged;
  final double step;
  final double min;
  final double max;
}

class _MeasurementInputBody extends StatefulWidget {
  const _MeasurementInputBody({
    required this.label,
    required this.value,
    required this.errorText,
    required this.onChanged,
    required this.step,
    required this.min,
    required this.max,
    required this.enabled,
    this.helperText,
  });

  final String label;
  final double? value;
  final String? errorText;
  final String? helperText;
  final ValueChanged<double?> onChanged;
  final double step;
  final double min;
  final double max;
  final bool enabled;

  @override
  State<_MeasurementInputBody> createState() => _MeasurementInputBodyState();
}

class _MeasurementInputBodyState extends State<_MeasurementInputBody> {
  late final TextEditingController _wholeController;
  late final FocusNode _focusNode;
  double _fraction = 0;
  double? _lastValue;

  @override
  void initState() {
    super.initState();
    _wholeController = TextEditingController();
    _focusNode = FocusNode()..addListener(_onFocusChanged);
    _lastValue = widget.value;
    _applyValue(widget.value);
  }

  @override
  void didUpdateWidget(covariant _MeasurementInputBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _lastValue) {
      _applyValue(widget.value);
      _lastValue = widget.value;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _wholeController.dispose();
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
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        alignment: 0.35,
      );
    });
  }

  /// Splits a saved double into whole inches plus a fraction on the step grid.
  void _applyValue(double? value) {
    if (value == null) {
      _wholeController.clear();
      _fraction = 0;
      return;
    }

    final double rounded = roundToStep(value.abs(), step: widget.step);
    int whole = rounded.floor();
    double fraction = rounded - whole;
    if (fraction >= 1 - 1e-9) {
      whole += 1;
      fraction = 0;
    }

    _fraction = fraction;
    // A fraction-only value has no whole part: leave the field empty rather
    // than showing a "0".
    final String text = whole == 0 && fraction > 0 ? '' : whole.toString();
    if (_wholeController.text != text) {
      _wholeController.text = text;
      _wholeController.selection = TextSelection.collapsed(offset: text.length);
    }
  }

  double? _compose() {
    final String text = _wholeController.text.trim();
    if (text.isEmpty && _fraction == 0) return null;
    return (int.tryParse(text) ?? 0) + _fraction;
  }

  void _emit() {
    final double? value = _compose();
    _lastValue = value;
    widget.onChanged(value);
  }

  void _selectFraction(double fraction) {
    final bool alreadySelected = (_fraction - fraction).abs() < 1e-9;
    _fraction = alreadySelected ? 0 : fraction;
    _emit();
    // Keep the keyboard and the blinking cursor visible, as in the screenshot.
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle base =
        theme.textTheme.titleMedium ?? const TextStyle(fontSize: 16);
    final bool focused = _focusNode.hasFocus && widget.enabled;
    final double? current = _compose();
    final String fractionText = splitMeasurementValue(
      current,
      widget.step,
    ).fraction;
    final double fieldWidth = (_wholeController.text.length * 11 + 16)
        .clamp(20.0, 96.0)
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          // The unfocused view has no TextField yet, so tapping anywhere on
          // the field must hand focus to the shared FocusNode.
          onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
          child: InputDecorator(
            isFocused: focused,
            decoration: InputDecoration(
              labelText: widget.label,
              errorText: widget.errorText,
              helperText: widget.helperText,
              enabled: widget.enabled,
            ),
            child: SizedBox(
              height: 32,
              child: Stack(
                alignment: AlignmentDirectional.center,
                children: <Widget>[
                  // The field stays mounted (even when hidden) so its focus
                  // node is always attached and a tap can focus it.
                  Opacity(
                    opacity: focused ? 1 : 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: fieldWidth,
                          child: TextField(
                            controller: _wholeController,
                            focusNode: _focusNode,
                            enabled: widget.enabled,
                            // Keep the cursor but never show selection handles.
                            enableInteractiveSelection: false,
                            onChanged: (_) => _emit(),
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.start,
                            style: base,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (fractionText.isNotEmpty)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text.rich(
                              TextSpan(
                                children: <InlineSpan>[
                                  const TextSpan(text: '\u2009'),
                                  TextSpan(
                                    text: fractionText,
                                    style: fractionStyle(base),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!focused)
                    IgnorePointer(
                      child: MeasurementValueText(
                        value: current,
                        step: widget.step,
                        style: base,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: focused
              ? Padding(
                  padding: const EdgeInsets.only(
                    top: MeasurementSpacing.chipGap,
                  ),
                  child: FractionChips(
                    step: widget.step,
                    selected: _fraction > 0 ? _fraction : null,
                    onSelected: widget.enabled ? _selectFraction : (_) {},
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
