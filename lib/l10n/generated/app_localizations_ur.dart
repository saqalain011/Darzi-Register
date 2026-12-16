// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'درزی رجسٹر';

  @override
  String get customersTab => 'گاہک';

  @override
  String get addTab => 'شامل کریں';

  @override
  String get ordersTab => 'آرڈرز';

  @override
  String get settingsTab => 'ترتیبات';

  @override
  String get customersTitle => 'گاہک';

  @override
  String get ordersTitle => 'آرڈرز';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get addCustomerTitle => 'گاہک شامل کریں';

  @override
  String get editCustomerTitle => 'گاہک میں ترمیم کریں';

  @override
  String get customerDetailsTitle => 'گاہک کی تفصیلات';

  @override
  String get customerBasicInfoSubtitle => 'گاہک کی بنیادی معلومات درج کریں';

  @override
  String get searchCustomersHint => 'نام یا فون سے تلاش کریں';

  @override
  String get noCustomers => 'ابھی کوئی گاہک نہیں';

  @override
  String get noSearchResults => 'کوئی مماثل گاہک نہیں';

  @override
  String get nameLabel => 'نام';

  @override
  String get phoneLabel => 'فون';

  @override
  String get addressLabel => 'پتہ';

  @override
  String get notesLabel => 'نوٹس';

  @override
  String get measurementsSection => 'پیمائشیں';

  @override
  String get lengthLabel => 'لمبائی';

  @override
  String get chestLabel => 'سینہ';

  @override
  String get waistLabel => 'کمر';

  @override
  String get shoulderLabel => 'کندھا';

  @override
  String get sleeveLabel => 'آستین';

  @override
  String get neckLabel => 'گلا';

  @override
  String get shalwarLengthLabel => 'شلوار کی لمبائی';

  @override
  String get bottomOpeningLabel => 'پائنچہ';

  @override
  String get saveButton => 'محفوظ کریں';

  @override
  String get editButton => 'ترمیم کریں';

  @override
  String get deleteButton => 'حذف کریں';

  @override
  String get cancelButton => 'منسوخ کریں';

  @override
  String get deleteCustomerTitle => 'گاہک حذف کریں؟';

  @override
  String get deleteCustomerMessage =>
      'یہ گاہک، اس کے آرڈرز اور ادائیگیاں مستقل طور پر حذف ہو جائیں گی۔';

  @override
  String get nameRequired => 'نام درکار ہے';

  @override
  String get invalidNumber => 'درست نمبر درج کریں';

  @override
  String get ordersKhataSection => 'آرڈرز / کھاتہ';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String get notRecorded => 'درج نہیں';

  @override
  String get addedOnLabel => 'شامل کردہ تاریخ';

  @override
  String get saveFailed => 'گاہک محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get deleteFailed => 'گاہک حذف نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get searchOrdersHint => 'گاہک کے نام سے تلاش کریں';

  @override
  String get filterAll => 'تمام';

  @override
  String get statusPending => 'زیر التوا';

  @override
  String get statusReady => 'تیار';

  @override
  String get statusDelivered => 'ڈیلیور شدہ';

  @override
  String get statusLabel => 'حالت';

  @override
  String get newOrderButton => 'نیا آرڈر';

  @override
  String get noOrders => 'ابھی کوئی آرڈر نہیں';

  @override
  String get noOrderSearchResults => 'کوئی مماثل آرڈر نہیں ملا';

  @override
  String garmentQuantity(String garment, String quantity) {
    return '$garment × $quantity';
  }

  @override
  String get deliveryLabel => 'ڈیلیوری';

  @override
  String get balanceLabel => 'بقایا';

  @override
  String get totalBalanceLabel => 'کل بقایا';

  @override
  String get orderDetailsTitle => 'آرڈر کی تفصیلات';

  @override
  String get orderInfoSection => 'آرڈر';

  @override
  String get customerLabel => 'گاہک';

  @override
  String get garmentTypeLabel => 'کپڑے کی قسم';

  @override
  String get quantityLabel => 'تعداد';

  @override
  String get priceLabel => 'قیمت';

  @override
  String get advanceLabel => 'پیشگی ادائیگی';

  @override
  String get deliveryDateLabel => 'ڈیلیوری کی تاریخ';

  @override
  String get paymentsSection => 'ادائیگیاں';

  @override
  String get noPayments => 'ابھی کوئی ادائیگی نہیں';

  @override
  String get addPaymentButton => 'ادائیگی شامل کریں';

  @override
  String get paidLabel => 'ادا شدہ';

  @override
  String get remainingLabel => 'باقی';

  @override
  String remainingAmount(String amount) {
    return 'باقی: Rs $amount';
  }

  @override
  String get paymentAmountLabel => 'رقم';

  @override
  String get paymentDateLabel => 'تاریخ';

  @override
  String get paymentNoteLabel => 'نوٹ';

  @override
  String get newOrderTitle => 'نیا آرڈر';

  @override
  String get editOrderTitle => 'آرڈر میں ترمیم کریں';

  @override
  String get selectCustomerHint => 'گاہک منتخب کریں';

  @override
  String get searchCustomersPickerHint => 'گاہک تلاش کریں';

  @override
  String get garmentRequired => 'کپڑے کی قسم منتخب کریں';

  @override
  String get priceRequired => 'درست قیمت درج کریں';

  @override
  String get quantityRequired => 'درست تعداد درج کریں';

  @override
  String get advanceTooHigh => 'پیشگی قیمت سے زیادہ نہیں ہو سکتی';

  @override
  String get amountRequired => 'درست رقم درج کریں';

  @override
  String get amountTooHigh => 'رقم باقی بقایا سے زیادہ نہیں ہو سکتی';

  @override
  String get deliveryDateRequired => 'ڈیلیوری کی تاریخ منتخب کریں';

  @override
  String get garmentShalwarKameez => 'شلوار قمیض';

  @override
  String get garmentWaistcoat => 'واسکٹ';

  @override
  String get garmentPantShirt => 'پتلون شرٹ';

  @override
  String get garmentCoat => 'کوٹ';

  @override
  String get garmentOther => 'دیگر';

  @override
  String get saveOrderFailed => 'آرڈر محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get deleteOrderTitle => 'آرڈر حذف کریں؟';

  @override
  String get deleteOrderMessage =>
      'یہ آرڈر اور اس کی تمام ادائیگیاں مستقل طور پر حذف ہو جائیں گی۔';

  @override
  String get deleteOrderFailed => 'آرڈر حذف نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get deletingOrder => 'آرڈر حذف ہو رہا ہے…';

  @override
  String get statusUpdateFailed => 'حالت تبدیل نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get savePaymentFailed =>
      'ادائیگی محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get deletePaymentTitle => 'ادائیگی حذف کریں؟';

  @override
  String get deletePaymentMessage => 'یہ ادائیگی مستقل طور پر حذف ہو جائے گی۔';

  @override
  String get deletePaymentFailed =>
      'ادائیگی حذف نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get noCustomerOrders => 'اس گاہک کا ابھی کوئی آرڈر نہیں۔';

  @override
  String get noCustomersForOrder => 'کوئی گاہک نہیں ملا۔ پہلے گاہک شامل کریں۔';

  @override
  String get dueSoonTooltip => 'دو دن میں واجب الادا';

  @override
  String get overdueTooltip => 'تاخیر شدہ';

  @override
  String get statusInProgress => 'سل رہا';

  @override
  String get stepCustomer => 'گاہک';

  @override
  String get stepMeasurement => 'پیمائش';

  @override
  String get stepOrder => 'آرڈر';

  @override
  String stepSemanticsCompleted(int step, int total, String label) {
    return 'مرحلہ $step کا $total، $label، مکمل';
  }

  @override
  String stepSemanticsCurrent(int step, int total, String label) {
    return 'مرحلہ $step کا $total، $label، موجودہ';
  }

  @override
  String stepSemanticsUpcoming(int step, int total, String label) {
    return 'مرحلہ $step کا $total، $label، ابھی مکمل نہیں';
  }

  @override
  String get nextButton => 'اگلا';

  @override
  String get previousButton => 'پچھلا';

  @override
  String get saveAllButton => 'سب محفوظ کریں';

  @override
  String get skipOrderButton => 'صرف گاہک محفوظ کریں';

  @override
  String get moreDetailsSection => 'مزید تفصیلات';

  @override
  String get phoneRequired => 'موبائل نمبر درکار ہے';

  @override
  String get noMobileCheckbox => 'کسٹمر کے پاس موبائل نمبر نہیں ہے';

  @override
  String get lastModifiedLabel => 'آخری تبدیلی';

  @override
  String get receivedLabel => 'وصول شدہ';

  @override
  String get totalAmountLabel => 'کل رقم';

  @override
  String get moreInstructionsLabel => 'مزید ہدایات';

  @override
  String get orderNumberLabel => 'آرڈر نمبر';

  @override
  String get featuresSection => 'خصوصیات';

  @override
  String get addGarmentButton => 'کپڑا شامل کریں';

  @override
  String get measurementDateLabel => 'پیمائش کی تاریخ';

  @override
  String get garmentQameez => 'قمیض';

  @override
  String get garmentShalwar => 'شلوار';

  @override
  String get garmentSuit => 'سوٹ';

  @override
  String get measurementLength => 'لمبائی';

  @override
  String get measurementTeera => 'تیرا';

  @override
  String get measurementSleeve => 'بازو';

  @override
  String get measurementArmpit => 'بغل';

  @override
  String get measurementWidth => 'چوڑائی';

  @override
  String get measurementChest => 'سینہ';

  @override
  String get measurementFrontPocket => 'سامنے جیب';

  @override
  String get measurementFrontPocketNote => 'سامنے جیب کی تفصیل';

  @override
  String get measurementSidePocket => 'سائڈ جیب';

  @override
  String get measurementChaak => 'چاک';

  @override
  String get measurementSherwani => 'تبصرے';

  @override
  String get measurementCollarSize => 'گلا ناپ';

  @override
  String get measurementCollarType => 'گلا قسم';

  @override
  String get measurementCuff => 'کف';

  @override
  String get measurementCuffType => 'کف قسم';

  @override
  String get measurementAdditionalInfo => 'تبصرے';

  @override
  String get measurementShalwarStyle => 'شلوار';

  @override
  String get measurementPocketType => 'جیب قسم';

  @override
  String get measurementPancha => 'پانچہ';

  @override
  String get measurementShalwarWidth => 'شلوار چوڑائی';

  @override
  String get measurementButton => 'بٹن';

  @override
  String get measurementThread => 'دھاگہ';

  @override
  String get measurementStitch => 'سلائی';

  @override
  String get measurementHem => 'دامن کی قسم';

  @override
  String get measurementDoublePatti => 'ڈبل پلیٹ';

  @override
  String get measurementEmbroidery => 'کڑھائی';

  @override
  String get measurementChaakPattiButton => 'چاک پٹی بٹن';

  @override
  String get collarTypeBan => 'بین';

  @override
  String get cuffTypeRoundSleeve => 'گول بازو';

  @override
  String get shalwarStyleSimple => 'سادہ';

  @override
  String get pocketTypeSide => 'سائڈ جیب';

  @override
  String get buttonPlain => 'سادہ';

  @override
  String get threadSilk => 'ریشمی';

  @override
  String get stitchDouble => 'ڈبل سلائی';

  @override
  String get hemRound => 'گول دامن';

  @override
  String get measurementUnitInches => 'انچ';

  @override
  String get increaseTooltip => 'بڑھائیں';

  @override
  String get decreaseTooltip => 'کم کریں';

  @override
  String get clearTooltip => 'صاف کریں';

  @override
  String get measurementRequired => 'پیمائش درکار ہے';

  @override
  String get measurementInvalid => 'درست پیمائش درج کریں';

  @override
  String get measurementTooSmall => 'پیمائش بہت کم ہے';

  @override
  String get measurementTooLarge => 'پیمائش بہت زیادہ ہے';

  @override
  String get measurementFrontPocketSize => 'سامنے جیب کی پیمائش';

  @override
  String get sherwaniCollarCuffSection => 'شیروانی / کالر اور کف';

  @override
  String get collarTypeCollar => 'کالر';

  @override
  String get collarTypeHalfBan => 'آدھا بین';

  @override
  String get collarTypeDoubleCollar => 'ڈبل کالر';

  @override
  String get collarTypeFancy => 'فینسی';

  @override
  String get collarTypeMaghazi => 'مغازی';

  @override
  String get cuffTypeRounded => 'گول';

  @override
  String get cuffTypeSquare => 'چورس';

  @override
  String get cuffTypeGolBazo => 'گول بازو';

  @override
  String get cuffTypeBanPatti => 'بین پٹی';

  @override
  String get shalwarStyleTrouser => 'پتلون';

  @override
  String get shalwarStyleKudaywali => 'کڈی والی';

  @override
  String get shalwarStyleCapriPajama => 'کیپری پجامہ';

  @override
  String get pocketTypeZip1 => 'زپ 1';

  @override
  String get pocketTypeZip2 => 'زپ 2';

  @override
  String get buttonSimple => 'سادہ';

  @override
  String get buttonPlastic => 'پلاسٹک';

  @override
  String get buttonRing => 'رنگ';

  @override
  String get buttonLoop => 'لوپ';

  @override
  String get buttonSingleStud => 'سنگل اسٹڈ';

  @override
  String get threadSimple => 'سادہ';

  @override
  String get threadSilky => 'ریشمی';

  @override
  String get stitchSingle => 'سنگل سلائی';

  @override
  String get stitchTriple => 'ٹرپل سلائی';

  @override
  String get hemRoundDaman => 'گول دامن';

  @override
  String get hemSquareDaman => 'چورس دامن';

  @override
  String get customerSaved => 'گاہک محفوظ ہو گیا';

  @override
  String get customerUpdated => 'گاہک اپ ڈیٹ ہو گیا';

  @override
  String get customerDeleted => 'گاہک حذف ہو گیا';

  @override
  String get orderSaved => 'آرڈر محفوظ ہو گیا';

  @override
  String get orderUpdated => 'آرڈر اپ ڈیٹ ہو گیا';

  @override
  String get orderDeleted => 'آرڈر حذف ہو گیا';

  @override
  String get paymentSaved => 'ادائیگی محفوظ ہو گئی';

  @override
  String get paymentDeleted => 'ادائیگی حذف ہو گئی';

  @override
  String get garmentKameez => 'قمیض';

  @override
  String get saveWithoutOrder => 'آرڈر کے بغیر محفوظ کریں';

  @override
  String get customerAndOrderSaved => 'گاہک اور آرڈر محفوظ ہو گئے';

  @override
  String get customerNameHint => 'گاہک کا نام';

  @override
  String get mobileNumberHint => 'موبائل نمبر';

  @override
  String get mobileNumberFormatHint => '03XX-XXXXXXX';

  @override
  String get noPhone => 'فون نہیں';

  @override
  String get noPhoneNumber => 'فون نمبر نہیں';

  @override
  String get lastChangedLabel => 'آخری تبدیلی';

  @override
  String get measurementTab => 'پیمائش';

  @override
  String get callButton => 'کال';

  @override
  String get messageButton => 'پیغام';

  @override
  String get shareButton => 'شیئر';

  @override
  String get noMeasurements => 'ابھی کوئی پیمائش درج نہیں';

  @override
  String get launchFailed => 'لنک نہیں کھل سکا';

  @override
  String get shareFailed => 'خلاصہ شیئر نہیں ہو سکا';

  @override
  String get shopProfileTitle => 'دکان کی پروفائل';

  @override
  String get profileInformation => 'پروفائل کی معلومات';

  @override
  String get shopNameHint => 'دکان کا نام';

  @override
  String get emailHint => 'ای میل';

  @override
  String get saved => 'محفوظ';

  @override
  String get deleteAccount => 'اکاؤنٹ حذف کریں';

  @override
  String get deleteAccountTitle => 'اکاؤنٹ حذف کریں؟';

  @override
  String get deleteAccountMessage =>
      'یہ اس فون پر تمام گاہک، پیمائشیں، آرڈرز، ادائیگیاں، دکان کی پروفائل اور محفوظ تصویر مستقل طور پر حذف کر دے گا۔ اسے واپس نہیں لایا جا سکتا۔ تصدیق کے لیے DELETE لکھیں۔';

  @override
  String get deleteConfirmHint => 'DELETE لکھیں';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get logoutTitle => 'لاگ آؤٹ؟';

  @override
  String get logoutMessage =>
      'آپ اسی گوگل اکاؤنٹ سے دوبارہ سائن ان کر سکتے ہیں۔ لوکل ڈیٹا اس فون پر محفوظ رہے گا۔';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get invalidEmail => 'درست ای میل درج کریں';

  @override
  String get englishPreview => 'Customers · Orders · Settings';

  @override
  String get urduPreview => 'گاہک · آرڈرز · ترتیبات';

  @override
  String get microphoneButton => 'آواز سے درج کریں';

  @override
  String get listening => 'سن رہا ہے…';

  @override
  String get speechFailed => 'آواز سے درج کرنا دستیاب نہیں';

  @override
  String get speechPermissionDenied =>
      'مائیکروفون کی اجازت نہیں ملی۔ براہِ کرم فون کی ترتیبات میں اجازت دیں۔';

  @override
  String get speechUnavailable => 'اس ڈیوائس پر آواز سے درج کرنا دستیاب نہیں';

  @override
  String get measurementSlipTitle => 'پیمائش کی سلپ';

  @override
  String measurementShareCaption(String name) {
    return 'پیمائش - $name';
  }

  @override
  String get settingsShopSection => 'دکان';

  @override
  String get settingsPreferencesSection => 'ترجیحات';

  @override
  String get settingsDataSection => 'ڈیٹا';

  @override
  String get settingsAboutSection => 'تعارف';

  @override
  String get settingsAccountSection => 'اکاؤنٹ';

  @override
  String get shopProfileSubtitle => 'نام، پتہ، تصویر';

  @override
  String get languageLabel => 'زبان';

  @override
  String get themeLabel => 'تھیم';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشنی';

  @override
  String get themeDark => 'تاریکی';

  @override
  String get backupLabel => 'بیک اپ';

  @override
  String get backupSubtitle => 'Google سائن ان کے بعد دستیاب';

  @override
  String get aboutTitle => 'تعارف';

  @override
  String get aboutMessage => 'گاہک، پیمائش اور آرڈرز کے لیے سادہ رجسٹر۔';

  @override
  String versionText(String version, String build) {
    return 'ورژن $version ($build)';
  }

  @override
  String get yourShop => 'آپ کی دکان';

  @override
  String get logoutRow => 'لاگ آؤٹ';

  @override
  String get logoutPlaceholder =>
      'ابھی کوئی اکاؤنٹ منسلک نہیں۔ یہ صرف مقامی سیشن بند کرتا ہے۔';

  @override
  String get shopPhotoTitle => 'دکان کی تصویر';

  @override
  String get takePhoto => 'تصویر لیں';

  @override
  String get chooseFromGallery => 'گیلری سے منتخب کریں';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get photoRemoved => 'تصویر ہٹا دی گئی';

  @override
  String get photoCancelled => 'منسوخ';

  @override
  String get photoPermissionDenied => 'کیمرا کی اجازت نہیں ملی';

  @override
  String get photoSaveFailed => 'تصویر محفوظ نہیں ہو سکی';

  @override
  String get orderPhotosLabel => 'تصاویر (اختیاری)';

  @override
  String get orderPhotosTitle => 'تصاویر';

  @override
  String get orderPhotosHint =>
      'تصاویر منتخب کپڑے اور ڈیزائن کو یاد رکھنے میں مدد دیتی ہیں۔';

  @override
  String get addPhoto => 'تصویر شامل کریں';

  @override
  String get photoLimitReached =>
      'فی آرڈر زیادہ سے زیادہ 3 تصاویر شامل کی جا سکتی ہیں۔';

  @override
  String get deletePhotoTitle => 'تصویر حذف کریں؟';

  @override
  String get deletePhotoMessage => 'یہ تصویر مستقل طور پر حذف ہو جائے گی۔';

  @override
  String get photoDeleted => 'تصویر حذف ہو گئی';

  @override
  String get noOrderPhotos => 'ابھی کوئی تصویر نہیں';

  @override
  String photosCount(int count) {
    return '$count تصاویر';
  }

  @override
  String get closeButton => 'بند کریں';

  @override
  String get viewPhoto => 'تصویر دیکھیں';

  @override
  String get shopSaveFailed => 'دکان کی پروفائل محفوظ نہیں ہو سکی';

  @override
  String get discardChangesTitle => 'تبدیلیاں ضائع کریں؟';

  @override
  String get discardChangesMessage =>
      'آپ کے پاس محفوظ نہ کی گئی تبدیلیاں ہیں۔ کیا انہیں ضائع کریں؟';

  @override
  String get discardChanges => 'ضائع کریں';

  @override
  String get keepEditing => 'ترمیم جاری رکھیں';

  @override
  String get dateToday => 'آج';

  @override
  String get dateTomorrow => 'کل';

  @override
  String dateDaysLate(int count) {
    return '$count دن تاخیر';
  }

  @override
  String dateInDays(int count) {
    return '$count دن میں';
  }

  @override
  String get noDate => 'تاریخ نہیں';

  @override
  String rsDue(String amount) {
    return 'Rs $amount بقایا';
  }

  @override
  String get paid => 'ادا شدہ';

  @override
  String get groupOverdue => 'تاخیر شدہ';

  @override
  String get groupToday => 'آج';

  @override
  String get groupTomorrow => 'کل';

  @override
  String get groupThisWeek => 'اس ہفتے';

  @override
  String get groupLater => 'بعد میں';

  @override
  String get groupDelivered => 'ڈیلیور شدہ';

  @override
  String get searchOrdersNewHint => 'گاہک یا آرڈر نمبر سے تلاش کریں';

  @override
  String ordersSummary(int count, String amount) {
    return '$countفعال · Rs $amount بقایا';
  }

  @override
  String get noMatchingOrders => 'کوئی مماثل آرڈر نہیں';

  @override
  String get clearFilters => 'فلٹر صاف کریں';

  @override
  String get noOrdersLine => 'پہلا آرڈر بنانے کے لیے نیا آرڈر دبائیں۔';

  @override
  String get statusChangeTitle => 'حالت تبدیل کریں';

  @override
  String get statusUpdated => 'حالت اپ ڈیٹ ہو گئی';

  @override
  String get receivePaymentAndDeliver => 'ادائیگی وصول کریں اور ڈیلیور کریں';

  @override
  String get deliverOnly => 'صرف ڈیلیور کریں';

  @override
  String get paidAtDelivery => 'ڈیلیوری پر ادا شدہ';

  @override
  String get deliveryTitle => 'ڈیلیوری';

  @override
  String get paymentAndDeliverySuccess =>
      'ادائیگی وصول ہو گئی اور آرڈر ڈیلیور ہو گیا';

  @override
  String get deliveryOnlySuccess => 'آرڈر ڈیلیور ہو گیا';

  @override
  String get deliveryConfirm => 'کیا اس آرڈر کو ڈیلیور نشان زد کریں؟';

  @override
  String get confirm => 'تصدیق';

  @override
  String get deliveryDueAmount => 'بقایا رقم';

  @override
  String get customerNumberLabel => 'گاہک نمبر';

  @override
  String get customerNumberHint => 'گاہک نمبر';

  @override
  String get customerNumberInvalid => '1 سے 999999 کے درمیان نمبر درج کریں';

  @override
  String numberAlreadyUsed(String name) {
    return 'یہ نمبر $name کے پاس پہلے سے ہے';
  }

  @override
  String customersCount(int count) {
    return '$count گاہک';
  }

  @override
  String get oneCustomer => '1 گاہک';

  @override
  String get searchCustomersNewHint => 'نام، نمبر یا فون سے تلاش کریں';

  @override
  String get noCustomersLine => 'پہلا گاہک شامل کرنے کے لیے شامل کریں دبائیں۔';

  @override
  String get addCustomerButton => 'گاہک شامل کریں';

  @override
  String get clearSearch => 'تلاش صاف کریں';

  @override
  String get dueShortLabel => 'بقایا';

  @override
  String get homeTab => 'ہوم';

  @override
  String readyMessage(
    String name,
    String number,
    String garment,
    String shop,
    String balance,
  ) {
    return 'السلام علیکم $name، آپ کا $garment آرڈر نمبر $number تیار ہے۔ $shop$balance';
  }

  @override
  String remindMessage(String name, String amount, String shop) {
    return 'السلام علیکم $name، آپ کے آرڈر کی بقایہ رقم $amount ہے۔ $shop';
  }

  @override
  String get dashboardToday => 'آج';

  @override
  String get deliveriesDue => 'ڈیلیوریاں باقی';

  @override
  String deliveredToGo(int delivered, int toGo) {
    return '$delivered ڈیلیور · $toGo باقی';
  }

  @override
  String get readyShort => 'تیار';

  @override
  String get toCollectShort => 'وصول کرنا';

  @override
  String get nothingDueToday => 'آج کچھ نہیں';

  @override
  String ordersInProgress(int count) {
    return '$count آرڈر جاری ہیں';
  }

  @override
  String get addFirstOrderLine =>
      'اپنا پہلا آرڈر شامل کریں تاکہ آج کا دن یہاں دکھ سکے';

  @override
  String get newOrderAction => 'نیا آرڈر';

  @override
  String progressRingLabel(int done, int total) {
    return 'آج $total میں سے $done ڈیلیور';
  }

  @override
  String get next7Days => 'اگلے 7 دن';

  @override
  String piecesCount(int count) {
    return '$count ٹکڑے';
  }

  @override
  String busiestDay(String day, int pieces) {
    return 'سب سے مصروف دن: $day، $pieces ٹکڑے';
  }

  @override
  String get noPiecesDue => 'اگلے 7 دن میں کوئی ٹکڑہ نہیں';

  @override
  String dayOrdersTitle(String day) {
    return '$day کے آرڈر';
  }

  @override
  String get noOrdersThisDay => 'اس دن کوئی آرڈر نہیں۔';

  @override
  String get receivePaymentAction => 'رقم وصول کریں';

  @override
  String get findCustomerAction => 'گاہک تلاش کریں';

  @override
  String get readyForPickup => 'پک اپ کے لیے تیار';

  @override
  String get dueSoon => 'قریب کی ڈیلیوری';

  @override
  String get moneyToCollect => 'وصولی رقم';

  @override
  String get seeAll => 'سب دیکھیں';

  @override
  String get notifyButton => 'مطلع کریں';

  @override
  String get remindButton => 'یاد دہانی';

  @override
  String readySince(int quantity, String garment, String when) {
    return '$quantity × $garment · $when سے';
  }

  @override
  String get sinceToday => 'آج';

  @override
  String get sinceYesterday => 'کل';

  @override
  String sinceDays(int count) {
    return '$count دن';
  }

  @override
  String get thisMonth => 'اس مہینے';

  @override
  String get collectedLabel => 'وصول کی گئی';

  @override
  String todayCollected(String amount) {
    return 'آج: Rs $amount';
  }

  @override
  String get nothingToCollect => 'کچھ وصول نہیں';

  @override
  String get noPendingBalance => 'کوئی باقی رقم نہیں';

  @override
  String customerNoPrefix(String number) {
    return 'گاہک نمبر $number';
  }

  @override
  String get shopTiming => 'دکان کا وقت';

  @override
  String get openingTime => 'کھلنے کا وقت';

  @override
  String get closingTime => 'بند ہونے کا وقت';

  @override
  String get lastBackup => 'آخری بیک اپ';

  @override
  String get never => 'کبھی نہیں';

  @override
  String get notSetUp => 'ابھی ترتیب نہیں';

  @override
  String get contactSupport => 'مدد کے لیے رابطہ کریں';

  @override
  String supportMessage(String version, String shop) {
    return 'السلام علیکم، مجھے ڈارزی رجسٹر میں مدد چاہیے۔ ورژن $version، دکان: $shop';
  }

  @override
  String get changePhoto => 'تصویر تبدیل کریں';

  @override
  String get edit => 'ترمیم';

  @override
  String get appVersion => 'ایپ ورژن';

  @override
  String get khata => 'حاتہ';

  @override
  String get noDues => 'کوئی بقایا نہیں';

  @override
  String get fullBalance => 'مکمل بقایا';

  @override
  String get halfBalance => 'آدھا';

  @override
  String get editPayment => 'ادائیگی میں ترمیم';

  @override
  String get notifyReady => 'واٹس ایپ پر مطلع کریں';

  @override
  String get overdueShort => 'تاخیر';

  @override
  String get clearedLabel => 'صاف';

  @override
  String get noOrdersForCustomer => 'ابھی کوئی آرڈر نہیں';

  @override
  String get orderDateLabel => 'آرڈر کی تاریخ';

  @override
  String get itemsCountLabel => 'تعداد';

  @override
  String get splashTagline => 'پیمائش، آرڈر اور ادائیگیاں ایک جگہ۔';

  @override
  String get loginInternetNote => 'انٹرنیٹ صرف پہلی بار درکار ہے۔';

  @override
  String get continueWithGoogle => 'گوگل کے ساتھ جاری رکھیں';

  @override
  String get signInCancelled => 'سائن ان منسوخ ہو گیا۔';

  @override
  String get signInNoInternet => 'انٹرنیٹ کنکشن نہیں۔ دوبارہ کوشش کریں۔';

  @override
  String get signInNotEnabled => 'اس ایپ کے لیے گوگل سائن ان ابھی فعال نہیں۔';

  @override
  String get signInConfigMissing =>
      'گوگل سائن ان درست طریقے سے ترتیب نہیں دیا گیا۔ مدد کے لیے رابطہ کریں۔';

  @override
  String get signInRecentLogin => 'جاری رکھنے کے لیے دوبارہ سائن ان کریں۔';

  @override
  String get signInFailed => 'سائن ان نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get driveAccessDenied =>
      'گوگل ڈرائیو تک رسائی نہیں دی گئی۔ اجازت تک بیک اپ دستیاب نہیں۔';

  @override
  String get accountConflictTitle => 'اس فون میں دوسرے اکاؤنٹ کا ڈیٹا موجود ہے';

  @override
  String get accountConflictMessage =>
      'جس اکاؤنٹ کا یہ فون کا ڈیٹا ہے اسی سے سائن ان کریں، یا لوکل ڈیٹا مٹا کر اس اکاؤنٹ کے ساتھ جاری رکھیں۔ دونوں اکاؤنٹس کا ڈیٹا کبھی نہیں ملایا جاتا۔';

  @override
  String get eraseLocalData => 'لوکل ڈیٹا مٹا کر جاری رکھیں';

  @override
  String get restorePromptTitle => 'گوگل ڈرائیو سے اپنا ڈیٹا بحال کریں؟';

  @override
  String get restorePromptMessage =>
      'اس اکاؤنٹ کے لیے بیک اپ ملا ہے۔ ابھی بحال کریں یا خالی رجسٹر سے شروع کریں۔';

  @override
  String get restoreNow => 'ابھی بحال کریں';

  @override
  String get startFresh => 'نئے سرے سے شروع کریں';

  @override
  String get restoring => 'آپ کا ڈیٹا بحال ہو رہا ہے...';

  @override
  String get restoreSuccess => 'ڈیٹا گوگل ڈرائیو سے بحال ہو گیا۔';

  @override
  String get restoreNoBackup => 'گوگل ڈرائیو پر کوئی بیک اپ نہیں ملا۔';

  @override
  String get restoreTooNew =>
      'یہ بیک اپ ایپ کے نئے ورژن سے بنایا گیا ہے۔ بحالی کے لیے ایپ اپ ڈیٹ کریں۔';

  @override
  String get restoreInvalid => 'بیک اپ فائل خراب ہے اور بحال نہیں ہو سکتی۔';

  @override
  String get restoreDriveAccess => 'گوگل ڈرائیو تک رسائی نہیں دی گئی۔';

  @override
  String get restoreFailed =>
      'بیک اپ بحال نہیں ہو سکا۔ آپ کا لوکل ڈیٹا محفوظ ہے۔';

  @override
  String get setupTitle => 'اپنی دکان ترتیب دیں';

  @override
  String get setupSubtitle =>
      'یہ معلومات آپ کی دکان کی پروفائل اور پرنٹ سلپس پر دکھائی جاتی ہیں۔';

  @override
  String get finishSetup => 'سیٹ اپ مکمل کریں';

  @override
  String get logoutPendingBackupTitle => 'بیک اپ باقی ہے';

  @override
  String get logoutPendingBackupMessage =>
      'آپ کی تازہ تبدیلیوں کا بیک اپ ابھی نہیں ہوا۔ پھر بھی لاگ آؤٹ کریں؟';

  @override
  String get logoutAnyway => 'پھر بھی لاگ آؤٹ کریں';

  @override
  String get googleAccountLabel => 'گوگل اکاؤنٹ';

  @override
  String get notConnected => 'منسلک نہیں';

  @override
  String get backUpNow => 'ابھی بیک اپ کریں';

  @override
  String get restoreFromDrive => 'گوگل ڈرائیو سے بحال کریں';

  @override
  String get restoreConfirmTitle => 'گوگل ڈرائیو سے بحال کریں؟';

  @override
  String get restoreConfirmMessage =>
      'یہ اس فون کا ڈیٹا تازہ ترین ڈرائیو بیک اپ سے بدل دے گا۔ موجودہ ڈیٹا حفاظتی کاپی کے طور پر رکھا جائے گا۔';

  @override
  String get backupUpToDate => 'اپ ٹو ڈیٹ';

  @override
  String get backupInProgress => 'بیک اپ ہو رہا ہے...';

  @override
  String get backupPending => 'باقی';

  @override
  String get backupFailed => 'ناکام';

  @override
  String get backupWaitingForInternet => 'انٹرنیٹ کا انتظار';

  @override
  String get backupTapToRetry => 'دوبارہ کوشش کے لیے ٹیپ کریں';

  @override
  String get backupFailureDriveNotEnabled => 'Drive API فعال نہیں ہے';

  @override
  String get backupFailurePermission =>
      'اجازت نہیں ملی، براہ کرم دوبارہ سائن ان کریں';

  @override
  String get backupFailureNoInternet => 'انٹرنیٹ نہیں ہے';

  @override
  String get backupFailureSignInExpired => 'سائن ان کی مدت ختم ہو گئی';

  @override
  String get backupFirstRun => 'پہلا بیک اپ';

  @override
  String backupLastBackup(String when) {
    return 'آخری بیک اپ $when';
  }

  @override
  String get timeJustNow => 'ابھی';

  @override
  String timeMinutesAgo(int count) {
    return '$count منٹ پہلے';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count گھنٹے پہلے';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count دن پہلے';
  }

  @override
  String get backupManualSuccess => 'بیک اپ مکمل ہو گیا۔';

  @override
  String get backupManualFailed => 'بیک اپ ناکام۔ دوبارہ کوشش کریں۔';
}
