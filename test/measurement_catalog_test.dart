import 'dart:convert';
import 'dart:io';

import 'package:darzi_register/models/measurement_catalog.dart';
import 'package:darzi_register/models/measurement_set.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every visual section of the step-2 specification.
List<List<MeasurementFieldDef>> get _sections => <List<MeasurementFieldDef>>[
  MeasurementCatalog.qameezFields,
  MeasurementCatalog.shalwarFields,
  MeasurementCatalog.featureFields,
];

void main() {
  test('each section has unique field keys and both labels', () {
    for (final List<MeasurementFieldDef> fields in _sections) {
      expect(fields, isNotEmpty);
      final Set<String> keys = fields.map((field) => field.key).toSet();
      expect(
        keys,
        hasLength(fields.length),
        reason: 'Duplicate key in section',
      );

      for (final MeasurementFieldDef field in fields) {
        expect(field.labelEn.trim(), isNotEmpty);
        expect(field.labelUr.trim(), isNotEmpty);
        expect(field.arbKey.trim(), isNotEmpty);
        if (field.type == MeasurementFieldType.choice) {
          expect(field.choices, isNotEmpty);
          final Set<String> codes = field.choices
              .map((choice) => choice.code)
              .toSet();
          expect(codes, hasLength(field.choices.length));
          for (final MeasurementChoice choice in field.choices) {
            expect(choice.labelEn.trim(), isNotEmpty);
            expect(choice.labelUr.trim(), isNotEmpty);
            expect(choice.arbKey.trim(), isNotEmpty);
          }
        }
      }
    }
  });

  test('field order matches the step-2 specification', () {
    expect(
      MeasurementCatalog.qameezFields.map((field) => field.key).toList(),
      <String>[
        'length',
        'teera',
        'sleeve',
        'armpit',
        'width',
        'chest',
        'frontPocketCount',
        'frontPocketSize',
        'sidePocketCount',
        'chaak',
        'collarSize',
        'collarType',
        'cuffSize',
        'cuffType',
        'sherwaniNote',
      ],
    );

    expect(
      MeasurementCatalog.shalwarFields.map((field) => field.key).toList(),
      <String>['style', 'pocketType', 'length', 'pancha', 'width', 'notes'],
    );

    expect(
      MeasurementCatalog.featureFields.map((field) => field.key).toList(),
      <String>[
        'button',
        'thread',
        'stitch',
        'hem',
        'doublePatti',
        'embroidery',
        'chaakPattiButton',
      ],
    );
    expect(MeasurementCatalog.featureBlocks, hasLength(1));
  });

  test('option lists match the supplied values', () {
    List<String> codes(String key) {
      final String garment = _garmentFor(key);
      expect(garment, isNotEmpty, reason: 'No garment owns $key');
      return MeasurementCatalog.field(
        garment,
        key,
      )!.choices.map((choice) => choice.code).toList();
    }

    expect(codes('collarType'), <String>[
      'collar',
      'ban',
      'half_ban',
      'double_collar',
      'fancy',
      'maghazi',
    ]);
    expect(codes('cuffType'), <String>[
      'rounded',
      'square',
      'gol_bazo',
      'ban_patti',
    ]);
    expect(codes('style'), <String>[
      'simple',
      'trouser',
      'kudaywali',
      'capri_pajama',
    ]);
    expect(codes('pocketType'), <String>['zip_1', 'zip_2', 'side']);
    expect(codes('button'), <String>[
      'simple',
      'plastic',
      'ring',
      'loop',
      'single_stud',
    ]);
    expect(codes('thread'), <String>['simple', 'silky']);
    expect(codes('stitch'), <String>[
      'single_stitch',
      'double_stitch',
      'triple_stitch',
    ]);
    expect(codes('hem'), <String>['round_daman', 'square_daman']);
  });

  test('older saved codes are mapped to the new option lists', () {
    expect(MeasurementCatalog.canonicalChoiceCode('button', 'plain'), 'simple');
    expect(MeasurementCatalog.canonicalChoiceCode('thread', 'silk'), 'silky');
    expect(
      MeasurementCatalog.canonicalChoiceCode('cuffType', 'round_sleeve'),
      'rounded',
    );
    expect(
      MeasurementCatalog.canonicalChoiceCode('hem', 'round'),
      'round_daman',
    );
    expect(
      MeasurementCatalog.canonicalChoiceCode('stitch', 'double'),
      'double_stitch',
    );
    expect(MeasurementCatalog.canonicalChoiceCode('ban', 'ban'), 'ban');
  });

  test('legacy waist is not a form field', () {
    expect(
      MeasurementCatalog.qameezFields.map((field) => field.key).toList(),
      isNot(contains('waist')),
    );
  });

  test('field lookup works and misses return null', () {
    expect(
      MeasurementCatalog.field(MeasurementGarment.qameez, 'length'),
      isNotNull,
    );
    expect(
      MeasurementCatalog.field(MeasurementGarment.qameez, 'missing'),
      isNull,
    );
  });

  test('English and Urdu ARB files have the same keys', () async {
    final Map<String, Object?> english = await _readArb('app_en.arb');
    final Map<String, Object?> urdu = await _readArb('app_ur.arb');
    expect(_labels(english).difference(_labels(urdu)), isEmpty);
    expect(_labels(urdu).difference(_labels(english)), isEmpty);
  });

  test('every catalog label exists in both ARB files', () async {
    final Map<String, Object?> english = await _readArb('app_en.arb');
    final Map<String, Object?> urdu = await _readArb('app_ur.arb');

    for (final List<MeasurementFieldDef> fields in _sections) {
      for (final MeasurementFieldDef field in fields) {
        expect(
          english[field.arbKey],
          isNotNull,
          reason: 'Missing English key ${field.arbKey}',
        );
        expect(
          urdu[field.arbKey],
          isNotNull,
          reason: 'Missing Urdu key ${field.arbKey}',
        );
        for (final MeasurementChoice choice in field.choices) {
          expect(
            english[choice.arbKey],
            isNotNull,
            reason: 'Missing English key ${choice.arbKey}',
          );
          expect(
            urdu[choice.arbKey],
            isNotNull,
            reason: 'Missing Urdu key ${choice.arbKey}',
          );
        }
      }
    }
  });
}

/// Finds which garment owns a choice key, for the option-list test.
String _garmentFor(String key) {
  for (final String garment in MeasurementCatalog.garmentTypes) {
    if (MeasurementCatalog.field(garment, key) != null) return garment;
  }
  return '';
}

Future<Map<String, Object?>> _readArb(String name) async {
  final File file = File('lib/l10n/$name');
  return jsonDecode(await file.readAsString()) as Map<String, Object?>;
}

Set<String> _labels(Map<String, Object?> arb) {
  return arb.keys.where((String key) => !key.startsWith('@')).toSet();
}
