import 'measurement_set.dart';

/// The kinds of value a measurement field can hold.
enum MeasurementFieldType {
  /// A length in inches, entered with a whole number and fraction chips.
  inches,

  /// A small whole number shown by a `− / +` stepper.
  count,

  /// One value from a fixed list of stable codes.
  choice,

  /// A checkbox.
  flag,

  /// Free text.
  text,
}

/// One selectable option for a [MeasurementFieldType.choice] field.
class MeasurementChoice {
  const MeasurementChoice({
    required this.code,
    required this.labelEn,
    required this.labelUr,
    required this.arbKey,
  });

  /// Stable code stored in the database.
  final String code;

  final String labelEn;
  final String labelUr;

  /// Key of the same label in `app_en.arb` / `app_ur.arb`.
  final String arbKey;
}

/// Definition of one measurement, style or feature field.
class MeasurementFieldDef {
  const MeasurementFieldDef({
    required this.key,
    required this.labelEn,
    required this.labelUr,
    required this.arbKey,
    required this.type,
    this.required = false,
    this.min,
    this.max,
    this.fractionStep = 0.25,
    this.choices = const <MeasurementChoice>[],
  });

  /// Key used inside `values_json` / `styles_json`.
  final String key;

  final String labelEn;
  final String labelUr;
  final String arbKey;

  final MeasurementFieldType type;
  final bool required;
  final double? min;
  final double? max;
  final double fractionStep;
  final List<MeasurementChoice> choices;
}

/// Ordered field definitions for every measurement section.
///
/// The order here follows the current step-2 specification. Option lists use
/// stable English codes; the visible labels come from the ARB files.
class MeasurementCatalog {
  const MeasurementCatalog._();

  // --- Collar types ---------------------------------------------------------

  static const MeasurementChoice _collarCollar = MeasurementChoice(
    code: 'collar',
    labelEn: 'Collar',
    labelUr: 'کالر',
    arbKey: 'collarTypeCollar',
  );
  static const MeasurementChoice _collarBan = MeasurementChoice(
    code: 'ban',
    labelEn: 'Ban',
    labelUr: 'بین',
    arbKey: 'collarTypeBan',
  );
  static const MeasurementChoice _collarHalfBan = MeasurementChoice(
    code: 'half_ban',
    labelEn: 'Half ban',
    labelUr: 'آدھا بین',
    arbKey: 'collarTypeHalfBan',
  );
  static const MeasurementChoice _collarDouble = MeasurementChoice(
    code: 'double_collar',
    labelEn: 'Double collar',
    labelUr: 'ڈبل کالر',
    arbKey: 'collarTypeDoubleCollar',
  );
  static const MeasurementChoice _collarFancy = MeasurementChoice(
    code: 'fancy',
    labelEn: 'Fancy',
    labelUr: 'فینسی',
    arbKey: 'collarTypeFancy',
  );
  static const MeasurementChoice _collarMaghazi = MeasurementChoice(
    code: 'maghazi',
    labelEn: 'Maghazi',
    labelUr: 'مغازی',
    arbKey: 'collarTypeMaghazi',
  );

  // --- Cuff types -----------------------------------------------------------

  static const MeasurementChoice _cuffRounded = MeasurementChoice(
    code: 'rounded',
    labelEn: 'Rounded',
    labelUr: 'گول',
    arbKey: 'cuffTypeRounded',
  );
  static const MeasurementChoice _cuffSquare = MeasurementChoice(
    code: 'square',
    labelEn: 'Square',
    labelUr: 'چورس',
    arbKey: 'cuffTypeSquare',
  );
  static const MeasurementChoice _cuffGolBazo = MeasurementChoice(
    code: 'gol_bazo',
    labelEn: 'Gol bazo',
    labelUr: 'گول بازو',
    arbKey: 'cuffTypeGolBazo',
  );
  static const MeasurementChoice _cuffBanPatti = MeasurementChoice(
    code: 'ban_patti',
    labelEn: 'Ban patti',
    labelUr: 'بین پٹی',
    arbKey: 'cuffTypeBanPatti',
  );

  // --- Shalwar options ------------------------------------------------------

  static const MeasurementChoice _shalwarSimple = MeasurementChoice(
    code: 'simple',
    labelEn: 'Simple',
    labelUr: 'سادہ',
    arbKey: 'shalwarStyleSimple',
  );
  static const MeasurementChoice _shalwarTrouser = MeasurementChoice(
    code: 'trouser',
    labelEn: 'Trouser',
    labelUr: 'پتلون',
    arbKey: 'shalwarStyleTrouser',
  );
  static const MeasurementChoice _shalwarKudaywali = MeasurementChoice(
    code: 'kudaywali',
    labelEn: 'Kudaywali',
    labelUr: 'کڈی والی',
    arbKey: 'shalwarStyleKudaywali',
  );
  static const MeasurementChoice _shalwarCapri = MeasurementChoice(
    code: 'capri_pajama',
    labelEn: 'Capri pajama',
    labelUr: 'کیپری پجامہ',
    arbKey: 'shalwarStyleCapriPajama',
  );
  static const MeasurementChoice _pocketZip1 = MeasurementChoice(
    code: 'zip_1',
    labelEn: 'Zip 1',
    labelUr: 'زپ 1',
    arbKey: 'pocketTypeZip1',
  );
  static const MeasurementChoice _pocketZip2 = MeasurementChoice(
    code: 'zip_2',
    labelEn: 'Zip 2',
    labelUr: 'زپ 2',
    arbKey: 'pocketTypeZip2',
  );
  static const MeasurementChoice _pocketSide = MeasurementChoice(
    code: 'side',
    labelEn: 'Side pocket',
    labelUr: 'سائڈ جیب',
    arbKey: 'pocketTypeSide',
  );

  // --- Feature options ------------------------------------------------------

  static const MeasurementChoice _buttonSimple = MeasurementChoice(
    code: 'simple',
    labelEn: 'Simple',
    labelUr: 'سادہ',
    arbKey: 'buttonSimple',
  );
  static const MeasurementChoice _buttonPlastic = MeasurementChoice(
    code: 'plastic',
    labelEn: 'Plastic',
    labelUr: 'پلاسٹک',
    arbKey: 'buttonPlastic',
  );
  static const MeasurementChoice _buttonRing = MeasurementChoice(
    code: 'ring',
    labelEn: 'Ring',
    labelUr: 'رنگ',
    arbKey: 'buttonRing',
  );
  static const MeasurementChoice _buttonLoop = MeasurementChoice(
    code: 'loop',
    labelEn: 'Loop',
    labelUr: 'لوپ',
    arbKey: 'buttonLoop',
  );
  static const MeasurementChoice _buttonStud = MeasurementChoice(
    code: 'single_stud',
    labelEn: 'Single stud',
    labelUr: 'سنگل اسٹڈ',
    arbKey: 'buttonSingleStud',
  );
  static const MeasurementChoice _threadSimple = MeasurementChoice(
    code: 'simple',
    labelEn: 'Simple',
    labelUr: 'سادہ',
    arbKey: 'threadSimple',
  );
  static const MeasurementChoice _threadSilky = MeasurementChoice(
    code: 'silky',
    labelEn: 'Silky',
    labelUr: 'ریشمی',
    arbKey: 'threadSilky',
  );
  static const MeasurementChoice _stitchSingle = MeasurementChoice(
    code: 'single_stitch',
    labelEn: 'Single stitch',
    labelUr: 'سنگل سلائی',
    arbKey: 'stitchSingle',
  );
  static const MeasurementChoice _stitchDouble = MeasurementChoice(
    code: 'double_stitch',
    labelEn: 'Double stitch',
    labelUr: 'ڈبل سلائی',
    arbKey: 'stitchDouble',
  );
  static const MeasurementChoice _stitchTriple = MeasurementChoice(
    code: 'triple_stitch',
    labelEn: 'Triple stitch',
    labelUr: 'ٹرپل سلائی',
    arbKey: 'stitchTriple',
  );
  static const MeasurementChoice _hemRound = MeasurementChoice(
    code: 'round_daman',
    labelEn: 'Round daman',
    labelUr: 'گول دامن',
    arbKey: 'hemRoundDaman',
  );
  static const MeasurementChoice _hemSquare = MeasurementChoice(
    code: 'square_daman',
    labelEn: 'Square daman',
    labelUr: 'چورس دامن',
    arbKey: 'hemSquareDaman',
  );

  // --- Qameez and collar / cuff --------------------------------------------

  static const List<MeasurementFieldDef> qameezFields = <MeasurementFieldDef>[
    MeasurementFieldDef(
      key: 'length',
      labelEn: 'Length',
      labelUr: 'لمبائی',
      arbKey: 'measurementLength',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'teera',
      labelEn: 'Shoulder (teera)',
      labelUr: 'تیرا',
      arbKey: 'measurementTeera',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'sleeve',
      labelEn: 'Sleeve',
      labelUr: 'بازو',
      arbKey: 'measurementSleeve',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'armpit',
      labelEn: 'Armhole',
      labelUr: 'بغل',
      arbKey: 'measurementArmpit',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'width',
      labelEn: 'Width',
      labelUr: 'چوڑائی',
      arbKey: 'measurementWidth',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'chest',
      labelEn: 'Chest',
      labelUr: 'سینہ',
      arbKey: 'measurementChest',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'frontPocketCount',
      labelEn: 'Front pocket count',
      labelUr: 'سامنے جیب',
      arbKey: 'measurementFrontPocket',
      type: MeasurementFieldType.count,
      min: 0,
      max: 20,
    ),
    MeasurementFieldDef(
      key: 'frontPocketSize',
      labelEn: 'Front pocket size',
      labelUr: 'سامنے جیب کی پیمائش',
      arbKey: 'measurementFrontPocketSize',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'sidePocketCount',
      labelEn: 'Side pocket count',
      labelUr: 'سائڈ جیب',
      arbKey: 'measurementSidePocket',
      type: MeasurementFieldType.count,
      min: 0,
      max: 20,
    ),
    MeasurementFieldDef(
      key: 'chaak',
      labelEn: 'Slit (chaak)',
      labelUr: 'چاک',
      arbKey: 'measurementChaak',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'collarSize',
      labelEn: 'Collar size',
      labelUr: 'گلا ناپ',
      arbKey: 'measurementCollarSize',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'collarType',
      labelEn: 'Collar type',
      labelUr: 'گلا قسم',
      arbKey: 'measurementCollarType',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[
        _collarCollar,
        _collarBan,
        _collarHalfBan,
        _collarDouble,
        _collarFancy,
        _collarMaghazi,
      ],
    ),
    MeasurementFieldDef(
      key: 'cuffSize',
      labelEn: 'Cuff size',
      labelUr: 'کف',
      arbKey: 'measurementCuff',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'cuffType',
      labelEn: 'Cuff type',
      labelUr: 'کف قسم',
      arbKey: 'measurementCuffType',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[
        _cuffRounded,
        _cuffSquare,
        _cuffGolBazo,
        _cuffBanPatti,
      ],
    ),
    MeasurementFieldDef(
      key: 'sherwaniNote',
      labelEn: 'Remarks',
      labelUr: 'تبصرے',
      arbKey: 'measurementSherwani',
      type: MeasurementFieldType.text,
    ),
  ];

  // --- Shalwar --------------------------------------------------------------

  static const List<MeasurementFieldDef> shalwarFields = <MeasurementFieldDef>[
    MeasurementFieldDef(
      key: 'style',
      labelEn: 'Shalwar',
      labelUr: 'شلوار',
      arbKey: 'measurementShalwarStyle',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[
        _shalwarSimple,
        _shalwarTrouser,
        _shalwarKudaywali,
        _shalwarCapri,
      ],
    ),
    MeasurementFieldDef(
      key: 'pocketType',
      labelEn: 'Pocket type',
      labelUr: 'جیب قسم',
      arbKey: 'measurementPocketType',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[_pocketZip1, _pocketZip2, _pocketSide],
    ),
    MeasurementFieldDef(
      key: 'length',
      labelEn: 'Length',
      labelUr: 'لمبائی',
      arbKey: 'measurementLength',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'pancha',
      labelEn: 'Ankle / pancha',
      labelUr: 'پانچہ',
      arbKey: 'measurementPancha',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'width',
      labelEn: 'Shalwar width',
      labelUr: 'شلوار چوڑائی',
      arbKey: 'measurementShalwarWidth',
      type: MeasurementFieldType.inches,
      min: 0,
      max: 120,
    ),
    MeasurementFieldDef(
      key: 'notes',
      labelEn: 'Remarks',
      labelUr: 'تبصرے',
      arbKey: 'measurementAdditionalInfo',
      type: MeasurementFieldType.text,
    ),
  ];

  // --- Features -------------------------------------------------------------

  static const List<MeasurementFieldDef> featureFields = <MeasurementFieldDef>[
    MeasurementFieldDef(
      key: 'button',
      labelEn: 'Button',
      labelUr: 'بٹن',
      arbKey: 'measurementButton',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[
        _buttonSimple,
        _buttonPlastic,
        _buttonRing,
        _buttonLoop,
        _buttonStud,
      ],
    ),
    MeasurementFieldDef(
      key: 'thread',
      labelEn: 'Thread',
      labelUr: 'دھاگہ',
      arbKey: 'measurementThread',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[_threadSimple, _threadSilky],
    ),
    MeasurementFieldDef(
      key: 'stitch',
      labelEn: 'Stitching',
      labelUr: 'سلائی',
      arbKey: 'measurementStitch',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[_stitchSingle, _stitchDouble, _stitchTriple],
    ),
    MeasurementFieldDef(
      key: 'hem',
      labelEn: 'Daman type',
      labelUr: 'دامن کی قسم',
      arbKey: 'measurementHem',
      type: MeasurementFieldType.choice,
      choices: <MeasurementChoice>[_hemRound, _hemSquare],
    ),
    MeasurementFieldDef(
      key: 'doublePatti',
      labelEn: 'Double placket',
      labelUr: 'ڈبل پلیٹ',
      arbKey: 'measurementDoublePatti',
      type: MeasurementFieldType.flag,
    ),
    MeasurementFieldDef(
      key: 'embroidery',
      labelEn: 'Embroidery',
      labelUr: 'کڑھائی',
      arbKey: 'measurementEmbroidery',
      type: MeasurementFieldType.flag,
    ),
    MeasurementFieldDef(
      key: 'chaakPattiButton',
      labelEn: 'Chaak patti button',
      labelUr: 'چاک پٹی بٹن',
      arbKey: 'measurementChaakPattiButton',
      type: MeasurementFieldType.flag,
    ),
  ];

  /// Kept as a list of blocks so the form can render sections uniformly.
  static const List<List<MeasurementFieldDef>> featureBlocks =
      <List<MeasurementFieldDef>>[featureFields];

  static List<MeasurementFieldDef> get suitFields => featureFields;

  static const List<String> garmentTypes = <String>[
    MeasurementGarment.qameez,
    MeasurementGarment.shalwar,
    MeasurementGarment.suit,
  ];

  static List<MeasurementFieldDef> forGarment(String garmentType) {
    switch (garmentType) {
      case MeasurementGarment.qameez:
        return qameezFields;
      case MeasurementGarment.shalwar:
        return shalwarFields;
      case MeasurementGarment.suit:
        return suitFields;
      default:
        return const <MeasurementFieldDef>[];
    }
  }

  static MeasurementFieldDef? field(String garmentType, String key) {
    for (final MeasurementFieldDef field in forGarment(garmentType)) {
      if (field.key == key) return field;
    }
    return null;
  }

  /// Maps older saved codes onto the new option lists so existing rows stay
  /// valid and editable after the option lists changed.
  static String canonicalChoiceCode(String key, String code) {
    switch (key) {
      case 'button':
        return code == 'plain' ? 'simple' : code;
      case 'thread':
        return code == 'silk' ? 'silky' : code;
      case 'cuffType':
        return code == 'round_sleeve' ? 'rounded' : code;
      case 'hem':
        return code == 'round' ? 'round_daman' : code;
      case 'stitch':
        return code == 'double' ? 'double_stitch' : code;
      default:
        return code;
    }
  }

  static String garmentLabelEn(String garmentType) {
    switch (garmentType) {
      case MeasurementGarment.qameez:
        return 'Qameez';
      case MeasurementGarment.shalwar:
        return 'Shalwar';
      case MeasurementGarment.suit:
        return 'Features';
      default:
        return 'Other';
    }
  }

  static String garmentLabelUr(String garmentType) {
    switch (garmentType) {
      case MeasurementGarment.qameez:
        return 'قمیض';
      case MeasurementGarment.shalwar:
        return 'شلوار';
      case MeasurementGarment.suit:
        return 'خصوصیات';
      default:
        return 'دیگر';
    }
  }
}
