import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/measurement_catalog.dart';
import '../models/measurement_set.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import 'app_spacing.dart';
import 'measurement_input.dart';

/// A fixed-width, RTL-aware measurement slip rendered as a Flutter widget.
///
/// Wrap it in a [RepaintBoundary] to capture it as a PNG for sharing.
class MeasurementSlip extends StatelessWidget {
  const MeasurementSlip({
    super.key,
    required this.customer,
    required this.sets,
    required this.shopName,
    required this.shopMobile,
    required this.date,
  });

  final Customer customer;
  final List<MeasurementSet> sets;
  final String shopName;
  final String shopMobile;
  final DateTime date;

  static const double slipWidth = 360;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: slipWidth,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  shopName.isEmpty ? l10n.appTitle : shopName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
                if (shopMobile.isNotEmpty)
                  Text(
                    formatPhone(shopMobile),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onPrimary,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  l10n.measurementSlipTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
                Text(
                  formatMediumDate(context, date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.rowGap),
          Text(customer.name, style: theme.textTheme.titleMedium),
          if (customer.phone != null && customer.phone!.isNotEmpty)
            Text(
              formatPhone(customer.phone!),
              style: theme.textTheme.bodyMedium,
            ),
          const SizedBox(height: AppSpacing.rowGap),
          for (final String section in <String>[
            MeasurementGarment.qameez,
            MeasurementGarment.shalwar,
            MeasurementGarment.suit,
          ]) ...<Widget>[..._buildSection(context, section, l10n)],
          const SizedBox(height: AppSpacing.rowGap),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSection(
    BuildContext context,
    String section,
    AppLocalizations l10n,
  ) {
    final MeasurementSet? set = sets.cast<MeasurementSet?>().firstWhere(
      (MeasurementSet? item) => item?.garmentType == section,
      orElse: () => null,
    );
    if (set == null) return const <Widget>[];

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final String title = section == MeasurementGarment.suit
        ? l10n.featuresSection
        : isUrdu
        ? MeasurementCatalog.garmentLabelUr(section)
        : MeasurementCatalog.garmentLabelEn(section);

    final List<Widget> rows = <Widget>[];
    for (final MeasurementFieldDef field in MeasurementCatalog.forGarment(
      section,
    )) {
      if (field.key == 'notes') {
        if (set.notes != null && set.notes!.isNotEmpty) {
          rows.add(_row(_label(field, isUrdu), set.notes!, theme, colors));
        }
        continue;
      }

      switch (field.type) {
        case MeasurementFieldType.inches:
        case MeasurementFieldType.count:
          final double? value = set.values[field.key];
          if (value != null) {
            rows.add(
              _row(
                _label(field, isUrdu),
                formatMeasurementText(value, step: field.fractionStep),
                theme,
                colors,
                numeric: true,
              ),
            );
          }
        case MeasurementFieldType.choice:
          final Object? value = set.styles[field.key];
          if (value is String) {
            final String label =
                field.choices
                    .cast<MeasurementChoice?>()
                    .firstWhere(
                      (MeasurementChoice? choice) => choice?.code == value,
                      orElse: () => null,
                    )
                    ?.let(
                      (MeasurementChoice c) => isUrdu ? c.labelUr : c.labelEn,
                    ) ??
                value;
            rows.add(_row(_label(field, isUrdu), label, theme, colors));
          }
        case MeasurementFieldType.flag:
          final bool on = set.styles[field.key] == true;
          rows.add(_row(_label(field, isUrdu), on ? '✓' : '□', theme, colors));
        case MeasurementFieldType.text:
          final Object? value = set.styles[field.key];
          if (value is String && value.isNotEmpty) {
            rows.add(_row(_label(field, isUrdu), value, theme, colors));
          }
      }
    }

    if (rows.isEmpty) return const <Widget>[];
    return <Widget>[
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ...rows,
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.rowGap),
    ];
  }

  String _label(MeasurementFieldDef field, bool isUrdu) =>
      isUrdu ? field.labelUr : field.labelEn;

  Widget _row(
    String label,
    String value,
    ThemeData theme,
    ColorScheme colors, {
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: numeric
                ? MeasurementValueText(
                    value: parseMeasurement(value),
                    style: theme.textTheme.bodyLarge,
                  )
                : Text(
                    value,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyLarge,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Captures [slipKey]'s widget as a PNG and shares it with a short caption.
Future<void> shareMeasurementSlip({
  required GlobalKey slipKey,
  required AppLocalizations l10n,
  required String customerName,
}) async {
  final RenderObject? renderObject = slipKey.currentContext?.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    throw StateError('Measurement slip is not ready');
  }

  final ui.Image image = await renderObject.toImage(pixelRatio: 3);
  final ByteData? bytes = await image.toByteData(
    format: ui.ImageByteFormat.png,
  );
  if (bytes == null) throw StateError('Could not encode measurement slip');

  final String path = p.join(
    Directory.systemTemp.path,
    'measurement_${DateTime.now().millisecondsSinceEpoch}.png',
  );
  await File(path).writeAsBytes(bytes.buffer.asUint8List());

  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[XFile(path)],
      text: l10n.measurementShareCaption(customerName),
    ),
  );
}

extension _Let<T> on T {
  R let<R>(R Function(T value) function) => function(this);
}
