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

/// One compact, RTL-aware page of the shareable measurement slip.
///
/// The slip is fixed at [slipWidth] logical pixels; each page is rendered at
/// `pixelRatio: 3` before being shared as a PNG.
class MeasurementSlip extends StatelessWidget {
  const MeasurementSlip({
    super.key,
    required this.customer,
    required this.sets,
    required this.shopName,
    required this.shopMobile,
    required this.date,
    this.shopAddress = '',
    this.sections = allSections,
    this.compactHeader = false,
    this.showFooter = true,
  });

  final Customer customer;
  final List<MeasurementSet> sets;
  final String shopName;
  final String shopMobile;
  final String shopAddress;
  final DateTime date;
  final List<String> sections;
  final bool compactHeader;
  final bool showFooter;

  static const double slipWidth = 540;

  /// A single image must be no taller than 1.5 times its width.
  static const double maxImageHeight = slipWidth * 1.5;

  static const List<String> allSections = <String>[
    MeasurementGarment.qameez,
    MeasurementGarment.shalwar,
    MeasurementGarment.suit,
  ];

  @override
  Widget build(BuildContext context) => _buildSlip(context, this);
}

Widget _buildSlip(BuildContext context, MeasurementSlip slip) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ThemeData theme = Theme.of(context);
  final ColorScheme colors = theme.colorScheme;

  return Container(
    width: MeasurementSlip.slipWidth,
    color: colors.surface,
    padding: const EdgeInsets.all(12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (slip.compactHeader)
          _compactHeader(context, theme, colors, l10n, slip)
        else
          _fullHeader(context, theme, colors, l10n, slip),
        const SizedBox(height: 8),
        for (final String section in slip.sections) ...<Widget>[
          ..._buildSection(context, section, l10n, slip),
        ],
        if (slip.showFooter) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    ),
  );
}

Widget _fullHeader(
  BuildContext context,
  ThemeData theme,
  ColorScheme colors,
  AppLocalizations l10n,
  MeasurementSlip slip,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: colors.primary,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          slip.shopName.isEmpty ? l10n.appTitle : slip.shopName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 15,
            color: colors.onPrimary,
          ),
        ),
        if (slip.shopMobile.isNotEmpty)
          Text(
            formatPhone(slip.shopMobile),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: colors.onPrimary,
            ),
          ),
        if (slip.shopAddress.trim().isNotEmpty)
          Text(
            slip.shopAddress.trim().split(RegExp(r'[\r\n]')).first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: colors.onPrimary,
            ),
          ),
        const SizedBox(height: 2),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.measurementSlipTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onPrimary,
                ),
              ),
            ),
            Text(
              formatMediumDate(context, slip.date),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: colors.onPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          slip.customer.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 14,
            color: colors.onPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (slip.customer.customerNo > 0)
          Text(
            l10n.customerNoPrefix('${slip.customer.customerNo}'),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: colors.onPrimary,
            ),
          ),
        if (slip.customer.phone != null && slip.customer.phone!.isNotEmpty)
          Text(
            formatPhone(slip.customer.phone!),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: colors.onPrimary,
            ),
          ),
      ],
    ),
  );
}

Widget _compactHeader(
  BuildContext context,
  ThemeData theme,
  ColorScheme colors,
  AppLocalizations l10n,
  MeasurementSlip slip,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: colors.primary,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
    ),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                slip.shopName.isEmpty ? l10n.appTitle : slip.shopName,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                slip.customer.name,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: colors.onPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (slip.customer.customerNo > 0)
                Text(
                  l10n.customerNoPrefix('${slip.customer.customerNo}'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    color: colors.onPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        Text(
          formatMediumDate(context, slip.date),
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: colors.onPrimary,
          ),
        ),
      ],
    ),
  );
}

class _SlipField {
  const _SlipField(
    this.label,
    this.value, {
    this.numeric = false,
    this.ticked = false,
  });

  final String label;
  final String value;
  final bool numeric;
  final bool ticked;
}

List<Widget> _buildSection(
  BuildContext context,
  String section,
  AppLocalizations l10n,
  MeasurementSlip slip,
) {
  final MeasurementSet? set = slip.sets.cast<MeasurementSet?>().firstWhere(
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

  final List<_SlipField> fields = <_SlipField>[];
  for (final MeasurementFieldDef field in MeasurementCatalog.forGarment(
    section,
  )) {
    if (field.key == 'notes') {
      if (set.notes != null && set.notes!.isNotEmpty) {
        fields.add(
          _SlipField(isUrdu ? field.labelUr : field.labelEn, set.notes!),
        );
      }
      continue;
    }

    switch (field.type) {
      case MeasurementFieldType.inches:
      case MeasurementFieldType.count:
        final double? value = set.values[field.key];
        if (value != null) {
          fields.add(
            _SlipField(
              isUrdu ? field.labelUr : field.labelEn,
              formatMeasurementText(value, step: field.fractionStep),
              numeric: true,
            ),
          );
        }
      case MeasurementFieldType.choice:
        final Object? value = set.styles[field.key];
        if (value is String && value.isNotEmpty) {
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
          fields.add(_SlipField(isUrdu ? field.labelUr : field.labelEn, label));
        }
      case MeasurementFieldType.flag:
        // Unticked checkboxes never appear on the slip.
        if (set.styles[field.key] == true) {
          fields.add(
            _SlipField(
              isUrdu ? field.labelUr : field.labelEn,
              '✓',
              ticked: true,
            ),
          );
        }
      case MeasurementFieldType.text:
        final Object? value = set.styles[field.key];
        if (value is String && value.isNotEmpty) {
          fields.add(_SlipField(isUrdu ? field.labelUr : field.labelEn, value));
        }
    }
  }

  if (fields.isEmpty) return const <Widget>[];

  final List<Widget> cells = <Widget>[];
  for (int index = 0; index < fields.length; index += 2) {
    cells.add(
      Row(
        children: <Widget>[
          Expanded(child: _fieldCell(fields[index], theme, colors)),
          const SizedBox(width: 8),
          Expanded(
            child: index + 1 < fields.length
                ? _fieldCell(fields[index + 1], theme, colors)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  return <Widget>[
    Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          ...cells,
        ],
      ),
    ),
    const SizedBox(height: 8),
  ];
}

Widget _fieldCell(_SlipField field, ThemeData theme, ColorScheme colors) {
  final TextStyle nameStyle = theme.textTheme.bodySmall!.copyWith(
    fontSize: 12,
    color: colors.onSurfaceVariant,
  );
  final TextStyle valueStyle = theme.textTheme.bodyMedium!.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: colors.onSurface,
  );

  return SizedBox(
    height: 34,
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            field.label,
            style: nameStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: field.ticked
              ? Icon(Icons.check_box, size: 16, color: colors.primary)
              : field.numeric
              ? MeasurementValueText(
                  value: parseMeasurement(field.value),
                  style: valueStyle,
                )
              : Text(
                  field.value,
                  textAlign: TextAlign.end,
                  style: valueStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ],
    ),
  );
}

/// Holds all three candidate pages off-screen so their sizes can be measured.
class MeasurementSlipPack extends StatelessWidget {
  const MeasurementSlipPack({
    super.key,
    required this.customer,
    required this.sets,
    required this.shopName,
    required this.shopMobile,
    required this.date,
    this.shopAddress = '',
    required this.fullKey,
    required this.firstKey,
    required this.secondKey,
  });

  final Customer customer;
  final List<MeasurementSet> sets;
  final String shopName;
  final String shopMobile;
  final String shopAddress;
  final DateTime date;
  final GlobalKey fullKey;
  final GlobalKey firstKey;
  final GlobalKey secondKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        RepaintBoundary(
          key: fullKey,
          child: MeasurementSlip(
            customer: customer,
            sets: sets,
            shopName: shopName,
            shopMobile: shopMobile,
            shopAddress: shopAddress,
            date: date,
          ),
        ),
        RepaintBoundary(
          key: firstKey,
          child: MeasurementSlip(
            customer: customer,
            sets: sets,
            shopName: shopName,
            shopMobile: shopMobile,
            shopAddress: shopAddress,
            date: date,
            sections: const <String>[MeasurementGarment.qameez],
            showFooter: false,
          ),
        ),
        RepaintBoundary(
          key: secondKey,
          child: MeasurementSlip(
            customer: customer,
            sets: sets,
            shopName: shopName,
            shopMobile: shopMobile,
            shopAddress: shopAddress,
            date: date,
            sections: const <String>[
              MeasurementGarment.shalwar,
              MeasurementGarment.suit,
            ],
            compactHeader: true,
            showFooter: false,
          ),
        ),
      ],
    );
  }
}

/// Captures the slip pages at `pixelRatio: 3` and shares them in one call.
Future<void> shareMeasurementSlip({
  required GlobalKey fullKey,
  required GlobalKey firstKey,
  required GlobalKey secondKey,
  required AppLocalizations l10n,
  required String customerName,
}) async {
  final List<RenderRepaintBoundary> boundaries = <RenderRepaintBoundary>[
    for (final GlobalKey key in <GlobalKey>[fullKey, firstKey, secondKey])
      key.currentContext?.findRenderObject() as RenderRepaintBoundary,
  ];
  if (boundaries.any(
    (RenderRepaintBoundary boundary) => boundary.size.isEmpty,
  )) {
    throw StateError('Measurement slip is not ready');
  }

  final bool useOne =
      boundaries.first.size.height <= MeasurementSlip.maxImageHeight;
  final List<RenderRepaintBoundary> selected = useOne
      ? <RenderRepaintBoundary>[boundaries.first]
      : boundaries.sublist(1);

  final List<XFile> files = <XFile>[];
  for (int index = 0; index < selected.length; index++) {
    final ui.Image image = await selected[index].toImage(pixelRatio: 3);
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (bytes == null) throw StateError('Could not encode measurement slip');

    final String path = p.join(
      Directory.systemTemp.path,
      'measurement_${DateTime.now().microsecondsSinceEpoch}_$index.png',
    );
    await File(path).writeAsBytes(bytes.buffer.asUint8List());
    files.add(XFile(path));
  }

  await SharePlus.instance.share(
    ShareParams(files: files, text: l10n.measurementShareCaption(customerName)),
  );
}

extension _Let<T> on T {
  R let<R>(R Function(T value) function) => function(this);
}
