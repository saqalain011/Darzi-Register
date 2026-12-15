import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/measurement_catalog.dart';
import '../models/measurement_set.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import 'measurement_input.dart';

// The slip is always light, whatever the app theme is.
const Color _slipWhite = Color(0xFFFFFFFF);
const Color _slipInk = Color(0xFF1F2937);
const Color _slipMuted = Color(0xFF6B7280);
const Color _slipCard = Color(0xFFF4F6FA);
const Color _slipAccent = Color(0xFF2457C5);
const Color _slipHairline = Color(0xFFDDE2EA);

const List<String> _slipFonts = <String>['NotoNaskhArabic', 'Noto Sans Arabic'];

TextStyle _slipStyle(
  double size,
  Color color, {
  FontWeight weight = FontWeight.normal,
  double letterSpacing = 0,
}) => TextStyle(
  fontSize: size,
  color: color,
  fontWeight: weight,
  letterSpacing: letterSpacing,
  fontFamilyFallback: _slipFonts,
);

/// One compact, always-light page of the shareable measurement slip.
///
/// The slip has a fixed logical width of 360 dp and is captured at
/// `pixelRatio: 3`, so it looks identical on every phone.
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
    this.pageLabel = '',
    this.customerNumber = 0,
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

  /// "1/2" or "2/2" on split pages.
  final String pageLabel;
  final int customerNumber;

  static const double slipWidth = 360;
  static const double maxImageHeight = 1400;

  static const List<String> allSections = <String>[
    MeasurementGarment.qameez,
    MeasurementGarment.shalwar,
    MeasurementGarment.suit,
  ];

  @override
  Widget build(BuildContext context) {
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return Directionality(
      textDirection: isUrdu ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Container(
        width: slipWidth,
        color: _slipWhite,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (pageLabel.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  pageLabel,
                  style: _slipStyle(11, _slipAccent, weight: FontWeight.w700),
                ),
              ),
            _header(context, isUrdu),
            const SizedBox(height: 8),
            _customerLine(context, isUrdu),
            const SizedBox(height: 8),
            for (final String section in sections) ...<Widget>[
              _section(context, section, isUrdu),
              const SizedBox(height: 8),
            ],
            if (showFooter) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'Darzi Register',
                textAlign: TextAlign.center,
                style: _slipStyle(10, _slipMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool isUrdu) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          shopName.trim().isEmpty ? l10n.appTitle : shopName.trim(),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _slipStyle(16, _slipInk, weight: FontWeight.w700),
        ),
        if (shopMobile.isNotEmpty)
          Text(
            formatPhone(shopMobile),
            textAlign: TextAlign.center,
            style: _slipStyle(11, _slipMuted),
          ),
        const SizedBox(height: 6),
        const Divider(height: 1, thickness: 1, color: _slipHairline),
      ],
    );
  }

  Widget _customerLine(BuildContext context, bool isUrdu) {
    final int number = customerNumber > 0
        ? customerNumber
        : customer.customerNo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _slipStyle(15, _slipInk, weight: FontWeight.w700),
                  ),
                  if (number > 0)
                    Text(
                      isUrdu
                          ? 'گراہک #${formatWesternNumber(number)}'
                          : 'Customer #${formatWesternNumber(number)}',
                      style: _slipStyle(11, _slipMuted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              DateFormat.yMMMd('en').format(date),
              style: _slipStyle(11, _slipMuted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Divider(height: 1, thickness: 1, color: _slipHairline),
      ],
    );
  }

  Widget _section(BuildContext context, String section, bool isUrdu) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MeasurementSet? set = sets.cast<MeasurementSet?>().firstWhere(
      (MeasurementSet? item) => item?.garmentType == section,
      orElse: () => null,
    );
    if (set == null) return const SizedBox.shrink();

    final String name = section == MeasurementGarment.suit
        ? l10n.featuresSection
        : isUrdu
        ? MeasurementCatalog.garmentLabelUr(section)
        : MeasurementCatalog.garmentLabelEn(section);
    final String title = isUrdu ? name : name.toUpperCase();

    final List<_SlipField> fields = _fieldsFor(set, isUrdu);
    if (fields.isEmpty) return const SizedBox.shrink();

    final List<Widget> rows = <Widget>[];
    for (int index = 0; index < fields.length;) {
      final _SlipField first = fields[index];
      if (first.wide) {
        rows.add(_fieldCard(first));
        index += 1;
        continue;
      }
      _SlipField? second;
      if (index + 1 < fields.length && !fields[index + 1].wide) {
        second = fields[index + 1];
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: _fieldCard(first)),
            const SizedBox(width: 6),
            Expanded(
              child: second == null
                  ? const SizedBox.shrink()
                  : _fieldCard(second),
            ),
          ],
        ),
      );
      rows.add(const SizedBox(height: 6));
      index += second == null ? 1 : 2;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _slipCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: _slipStyle(
              11,
              _slipAccent,
              weight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          ...rows,
        ],
      ),
    );
  }

  List<_SlipField> _fieldsFor(MeasurementSet set, bool isUrdu) {
    final List<_SlipField> fields = <_SlipField>[];
    for (final MeasurementFieldDef field in MeasurementCatalog.forGarment(
      set.garmentType,
    )) {
      final String label = isUrdu ? field.labelUr : field.labelEn;
      switch (field.type) {
        case MeasurementFieldType.inches:
        case MeasurementFieldType.count:
          final double? value = set.values[field.key];
          if (value != null) {
            fields.add(
              _SlipField(
                label,
                value: value,
                step: field.fractionStep,
                numeric: true,
              ),
            );
          }
        case MeasurementFieldType.choice:
          final Object? value = set.styles[field.key];
          if (value is String && value.isNotEmpty) {
            final String text =
                field.choices
                    .cast<MeasurementChoice?>()
                    .firstWhere(
                      (MeasurementChoice? choice) => choice?.code == value,
                      orElse: () => null,
                    )
                    ?.let(
                      (MeasurementChoice choice) =>
                          isUrdu ? choice.labelUr : choice.labelEn,
                    ) ??
                value;
            fields.add(_SlipField(label, text: text));
          }
        case MeasurementFieldType.flag:
          if (set.styles[field.key] == true) {
            fields.add(_SlipField(label, text: '', chip: true));
          }
        case MeasurementFieldType.text:
          final Object? value = field.key == 'notes'
              ? set.notes
              : set.styles[field.key];
          if (value is String && value.isNotEmpty) {
            fields.add(_SlipField(label, text: value, wide: true));
          }
      }
    }
    return fields;
  }

  Widget _fieldCard(_SlipField field) {
    if (field.chip) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: _slipWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _slipAccent, width: 1),
        ),
        child: Text(
          field.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _slipStyle(12, _slipAccent, weight: FontWeight.w600),
        ),
      );
    }

    final Widget value = field.numeric
        ? MeasurementValueText(
            value: field.value,
            step: field.step,
            style: _slipStyle(16, _slipInk, weight: FontWeight.w700),
          )
        : Text(
            field.text,
            maxLines: field.wide ? 3 : 1,
            overflow: TextOverflow.ellipsis,
            style: _slipStyle(16, _slipInk, weight: FontWeight.w700),
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _slipWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _slipHairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            field.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _slipStyle(10, _slipMuted),
          ),
          const SizedBox(height: 2),
          value,
        ],
      ),
    );
  }
}

class _SlipField {
  const _SlipField(
    this.label, {
    this.text = '',
    this.value,
    this.step = 0.25,
    this.numeric = false,
    this.wide = false,
    this.chip = false,
  });

  final String label;
  final String text;
  final double? value;
  final double step;
  final bool numeric;
  final bool wide;
  final bool chip;
}

extension _Let<T> on T {
  R let<R>(R Function(T value) function) => function(this);
}

/// The three candidate pages kept laid out so the sharpest one can be picked.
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
    MeasurementSlip page(List<String> sections, {String label = ''}) =>
        MeasurementSlip(
          customer: customer,
          sets: sets,
          shopName: shopName,
          shopMobile: shopMobile,
          shopAddress: shopAddress,
          date: date,
          sections: sections,
          compactHeader: label.isNotEmpty,
          showFooter: label.isEmpty,
          pageLabel: label,
          customerNumber: customer.customerNo,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        RepaintBoundary(key: fullKey, child: page(MeasurementSlip.allSections)),
        RepaintBoundary(
          key: firstKey,
          child: page(const <String>[MeasurementGarment.qameez], label: '1/2'),
        ),
        RepaintBoundary(
          key: secondKey,
          child: page(const <String>[
            MeasurementGarment.shalwar,
            MeasurementGarment.suit,
          ], label: '2/2'),
        ),
      ],
    );
  }
}

/// Waits until the slip has been laid out and painted at least once.
///
/// Capturing after a fixed delay could read a half-painted image; two frame
/// endings guarantee layout, paint and font fallback have been committed.
Future<void> waitForSlipPaint() async {
  await WidgetsBinding.instance.endOfFrame;
  await WidgetsBinding.instance.endOfFrame;
}

/// Captures the slip pages at `pixelRatio: 3` and shares them in one call.
Future<void> shareMeasurementSlip({
  required GlobalKey fullKey,
  required GlobalKey firstKey,
  required GlobalKey secondKey,
  required AppLocalizations l10n,
  required String customerName,
  int customerNumber = 0,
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

  final String safeName = customerName.trim().replaceAll(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
    '_',
  );
  final String suffix = customerNumber > 0 ? '_$customerNumber' : '';

  final List<XFile> files = <XFile>[];
  try {
    for (int index = 0; index < selected.length; index++) {
      final ui.Image image = await selected[index].toImage(pixelRatio: 3);
      final ByteData? bytes = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (bytes == null) throw StateError('Could not encode measurement slip');

      final String path = p.join(
        Directory.systemTemp.path,
        'measurement_$safeName$suffix-${index + 1}.png',
      );
      await File(path).writeAsBytes(bytes.buffer.asUint8List());
      files.add(XFile(path, mimeType: 'image/png'));
    }

    await SharePlus.instance.share(
      ShareParams(
        files: files,
        text: l10n.measurementShareCaption(customerName),
      ),
    );
  } finally {
    for (final XFile file in files) {
      if (file.path.isEmpty) continue;
      try {
        final File imageFile = File(file.path);
        if (imageFile.existsSync()) imageFile.deleteSync();
      } catch (error) {
        debugPrint('Failed to clean up slip image: $error');
      }
    }
  }
}
