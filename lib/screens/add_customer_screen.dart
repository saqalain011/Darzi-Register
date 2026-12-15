import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:sqflite/sqflite.dart';

import '../db/database_helper.dart';
import '../features/customers/customers_refresh.dart';
import '../features/orders/overdue_count.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/customer.dart';
import '../models/measurement_catalog.dart';
import '../models/measurement_set.dart';
import '../services/order_photo_service.dart';
import '../ui/design/app_icons.dart';
import '../ui/design/design_tokens.dart';
import '../utils/formatters.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_spacing.dart';
import '../widgets/count_stepper.dart';
import '../widgets/form_width.dart';
import '../widgets/input_checkbox.dart';
import '../widgets/loading_button.dart';
import '../widgets/measurement_input.dart';
import '../widgets/remarks_field.dart';
import '../widgets/skeleton_scope.dart';
import '../widgets/measurement_spacing.dart';
import '../widgets/order_form.dart';
import '../widgets/order_photo_strip.dart';

/// Three-step wizard used both to add a customer and to edit an existing one.
///
/// Step 1 collects customer details, step 2 measurements, and the optional
/// step 3 an order using the shared [OrderForm].
class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({
    super.key,
    this.customer,
    this.initialStep = 0,
    this.nextNumber,
    this.usedNumbers,
  });

  final Customer? customer;
  final int initialStep;

  /// Optional synchronous values used by widget tests; production loads them
  /// from the database in [State.initState].
  final int? nextNumber;
  final Map<int, String>? usedNumbers;

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen>
    with TickerProviderStateMixin {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final OrderPhotoService _photoService = OrderPhotoService.instance;
  final GlobalKey<FormState> _customerFormKey = GlobalKey<FormState>();
  final GlobalKey<OrderFormState> _orderFormKey = GlobalKey<OrderFormState>();
  final stt.SpeechToText _speech = stt.SpeechToText();
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final FocusNode _nameFocusNode;
  late final FocusNode _phoneFocusNode;
  late final FocusNode _customerNumberFocusNode;
  late final FocusNode _addressFocusNode;
  late final FocusNode _notesFocusNode;
  bool _isListening = false;

  /// 0 = name field, 1 = notes field.
  int _voiceTarget = 0;
  String _voiceBaseText = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _customerNumberController =
      TextEditingController();
  Map<int, String> _usedNumbers = <int, String>{};

  /// Controllers and values for the measurement step. Keys are catalog keys;
  /// `notes` is keyed per section (`qameez.notes`, `shalwar.notes`, ...).
  final Map<String, TextEditingController> _textControllers =
      <String, TextEditingController>{};
  final Map<String, double?> _measurements = <String, double?>{};
  final Map<String, int> _counts = <String, int>{};
  final Map<String, String?> _choices = <String, String?>{};
  final Map<String, bool> _flags = <String, bool>{};
  final Map<String, FocusNode> _pickerFocusNodes = <String, FocusNode>{};
  final Set<String> _registeredKeys = <String>{};

  int _step = 0;
  bool _noMobile = false;
  bool _moreDetailsExpanded = false;
  bool _isSaving = false;
  bool _isLoadingMeasurements = false;
  bool _isPickingPhoto = false;

  /// Compressed photos waiting to be moved into the saved order.
  final List<String> _photoPaths = <String>[];
  DateTime _measuredOn = dateOnly(DateTime.now());
  List<Object?> _savedValues = <Object?>[];

  bool get _isEditing => widget.customer != null;

  FocusNode _fieldFocus() => FocusNode()..addListener(() => setState(() {}));

  /// Rebuilds so [PopScope.canPop] reflects the latest edited values.
  void _onEdited() {
    if (mounted) setState(() {});
  }

  /// Values captured after the last load/save. Comparing them to the current
  /// values drives the "Discard changes?" dialog without duplicate state.
  List<Object?> _currentValues() => <Object?>[
    _nameController.text,
    _phoneController.text,
    _addressController.text,
    _notesController.text,
    _customerNumberController.text,
    _noMobile,
    _measuredOn.toIso8601String(),
    ..._photoPaths,
    ..._measurements.values,
    ..._counts.values,
    ..._choices.values,
    ..._flags.values,
    ..._textControllers.values.map((TextEditingController c) => c.text),
  ];

  void _rememberValues() => _savedValues = _currentValues();

  bool _hasUnsavedEdits() {
    final List<Object?> current = _currentValues();
    if (current.length != _savedValues.length) return true;
    for (int index = 0; index < current.length; index++) {
      if (current[index] != _savedValues[index]) return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, _isEditing ? 1 : 2);
    final Customer? customer = widget.customer;

    _nameController.text = cleanName(customer?.name ?? '');
    _phoneController.text = formatPhone(customer?.phone ?? '');
    _nameFocusNode = _fieldFocus();
    _phoneFocusNode = _fieldFocus();
    _customerNumberFocusNode = _fieldFocus();
    _addressFocusNode = _fieldFocus();
    _notesFocusNode = _fieldFocus();
    for (final TextEditingController controller in <TextEditingController>[
      _nameController,
      _phoneController,
      _addressController,
      _notesController,
      _customerNumberController,
    ]) {
      controller.addListener(_onEdited);
    }
    _addressController.text = customer?.address ?? '';
    _notesController.text = customer?.notes ?? '';
    _customerNumberController.text = customer?.customerNo.toString() ?? '';
    if (widget.usedNumbers != null) {
      _usedNumbers = Map<int, String>.from(widget.usedNumbers!);
    }
    if (widget.nextNumber != null && !_isEditing) {
      _customerNumberController.text = '${widget.nextNumber}';
    }
    if (widget.nextNumber == null || widget.usedNumbers == null) {
      _prepareCustomerNumber();
    }
    _noMobile =
        customer != null && (customer.phone == null || customer.phone!.isEmpty);

    _initializeMeasurementFields();
    _isLoadingMeasurements = _isEditing;
    if (_isEditing) {
      _loadExistingMeasurements();
    } else {
      _rememberValues();
    }
  }

  Future<void> _prepareCustomerNumber() async {
    try {
      final List<Customer> customers = await _database.getAllCustomers();
      final int? editingId = widget.customer?.id;
      final Map<int, String> used = <int, String>{
        for (final Customer item in customers)
          if (item.id != editingId) item.customerNo: item.name,
      };
      final String next = '${await _database.nextCustomerNumber()}';
      if (!mounted) return;
      setState(() {
        _usedNumbers = used;
        if (!_isEditing && _customerNumberController.text.isEmpty) {
          _customerNumberController.text = next;
        }
        _rememberValues();
      });
    } catch (error) {
      debugPrint('Failed to prepare customer number: $error');
    }
  }

  String? _validateCustomerNumber() {
    final String text = _customerNumberController.text.trim();
    final int? number = int.tryParse(text);
    if (text.isEmpty || number == null || number < 1 || number > 999999) {
      return AppLocalizations.of(context).customerNumberInvalid;
    }
    final String? owner = _usedNumbers[number];
    if (owner != null) {
      return AppLocalizations.of(context).numberAlreadyUsed(owner);
    }
    return null;
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _nameController,
      _phoneController,
      _addressController,
      _notesController,
      _customerNumberController,
    ]) {
      controller.removeListener(_onEdited);
    }
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _customerNumberController.dispose();
    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _customerNumberFocusNode.dispose();
    _addressFocusNode.dispose();
    _notesFocusNode.dispose();
    _pulseController.dispose();
    _speech.cancel();
    // Unsaved wizard photos are thrown away when the wizard is closed.
    _photoService.deleteTempFiles(_photoPaths);
    for (final TextEditingController controller in _textControllers.values) {
      controller.dispose();
    }
    for (final FocusNode node in _pickerFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  // --- Wizard state ---------------------------------------------------------

  static const String _qameez = MeasurementGarment.qameez;
  static const String _shalwar = MeasurementGarment.shalwar;
  static const String _suit = MeasurementGarment.suit;

  /// Measurement keys are scoped per section: qameez and shalwar both have a
  /// `length`/`width` field, so sharing a key would make one field overwrite
  /// the other and save duplicate section sets.
  String _stateKey(String section, MeasurementFieldDef field) =>
      '$section.${field.key}';

  /// Creates one piece of state for every distinct measurement field.
  void _initializeMeasurementFields() {
    for (final MeasurementFieldDef field in MeasurementCatalog.qameezFields) {
      _registerField(field, _qameez);
    }
    for (final MeasurementFieldDef field in MeasurementCatalog.shalwarFields) {
      _registerField(field, _shalwar);
    }
    for (final List<MeasurementFieldDef> block
        in MeasurementCatalog.featureBlocks) {
      for (final MeasurementFieldDef field in block) {
        _registerField(field, _suit);
      }
    }
  }

  void _registerField(MeasurementFieldDef field, String section) {
    final String key = _stateKey(section, field);
    if (!_registeredKeys.add(key)) return;

    switch (field.type) {
      case MeasurementFieldType.inches:
        _measurements[key] = null;
      case MeasurementFieldType.count:
        _counts[key] = 0;
      case MeasurementFieldType.choice:
        _choices[key] = null;
      case MeasurementFieldType.flag:
        _flags[key] = false;
      case MeasurementFieldType.text:
        _textControllers[key] = TextEditingController();
    }
  }

  List<MeasurementFieldDef> _fieldsForSection(String section) {
    switch (section) {
      case _qameez:
        return MeasurementCatalog.qameezFields;
      case _shalwar:
        return MeasurementCatalog.shalwarFields;
      case _suit:
        return MeasurementCatalog.suitFields;
      default:
        return const <MeasurementFieldDef>[];
    }
  }

  /// Prefills the measurement step from saved sets (or the legacy fallback).
  /// Realistic placeholder values so the skeleton uses the same widget sizes
  /// as the loaded measurement step.
  void _fillSkeletonValues() {
    for (final MapEntry<String, double?> entry in _measurements.entries) {
      _measurements[entry.key] = 38.5;
    }
    for (final String key in _counts.keys.toList()) {
      _counts[key] = 2;
    }
    for (final MapEntry<String, String?> entry in _choices.entries) {
      final MeasurementFieldDef? field = _fieldForKey(entry.key);
      if (field != null && field.choices.isNotEmpty) {
        _choices[entry.key] = field.choices.first.code;
      }
    }
    for (final String key in _flags.keys.toList()) {
      _flags[key] = true;
    }
    for (final TextEditingController controller in _textControllers.values) {
      controller.text = 'Sample measurement note';
    }
  }

  void _clearSkeletonValues() {
    for (final String key in _measurements.keys.toList()) {
      _measurements[key] = null;
    }
    for (final String key in _counts.keys.toList()) {
      _counts[key] = 0;
    }
    for (final String key in _choices.keys.toList()) {
      _choices[key] = null;
    }
    for (final String key in _flags.keys.toList()) {
      _flags[key] = false;
    }
    for (final TextEditingController controller in _textControllers.values) {
      controller.clear();
    }
  }

  MeasurementFieldDef? _fieldForKey(String key) {
    for (final MeasurementFieldDef field in MeasurementCatalog.qameezFields) {
      if (field.key == key) return field;
    }
    for (final MeasurementFieldDef field in MeasurementCatalog.shalwarFields) {
      if (field.key == key) return field;
    }
    for (final MeasurementFieldDef field in MeasurementCatalog.suitFields) {
      if (field.key == key) return field;
    }
    return null;
  }

  Future<void> _loadExistingMeasurements() async {
    final int? id = widget.customer?.id;
    if (id == null) {
      if (mounted) setState(() => _isLoadingMeasurements = false);
      return;
    }

    _fillSkeletonValues();
    try {
      final List<MeasurementSet> sets = await _database.getMeasurementSets(id);
      if (!mounted) return;
      _clearSkeletonValues();
      for (final MeasurementSet set in sets) {
        _applySet(set.garmentType, set);
      }
      final DateTime? measured = sets.isEmpty ? null : sets.first.measuredOn;
      if (measured != null) _measuredOn = dateOnly(measured);
    } catch (error) {
      debugPrint('Failed to load measurements: $error');
      _clearSkeletonValues();
    }

    if (mounted) {
      setState(() {
        _isLoadingMeasurements = false;
        _rememberValues();
      });
    }
  }

  void _applySet(String section, MeasurementSet set) {
    for (final MapEntry<String, double> entry in set.values.entries) {
      final MeasurementFieldDef? def = MeasurementCatalog.field(
        section,
        entry.key,
      );
      if (def == null) continue; // e.g. the preserved `legacyWaist` key.
      _applyValue(section, def, entry.value);
    }

    for (final MapEntry<String, Object?> entry in set.styles.entries) {
      final MeasurementFieldDef? def = MeasurementCatalog.field(
        section,
        entry.key,
      );
      if (def == null) continue;
      _applyValue(section, def, entry.value);
    }

    // Older qameez rows stored their free text in `notes`; the current form
    // shows that text as the remarks field beside collar and cuff.
    final String notesKey = section == MeasurementGarment.qameez
        ? 'sherwaniNote'
        : '$section.notes';
    final TextEditingController? notes = _textControllers[notesKey];
    if (notes != null && set.notes != null && set.notes!.isNotEmpty) {
      notes.text = set.notes!;
    }
  }

  void _applyValue(String section, MeasurementFieldDef def, Object? value) {
    final String key = _stateKey(section, def);
    switch (def.type) {
      case MeasurementFieldType.inches:
        if (value is num) _measurements[key] = value.toDouble();
      case MeasurementFieldType.count:
        if (value is num) {
          _measurements[key] = value.toDouble();
          _counts[key] = value.round();
        }
      case MeasurementFieldType.choice:
        if (value is String) {
          final String canonical = MeasurementCatalog.canonicalChoiceCode(
            def.key,
            value,
          );
          if (def.choices.any(
            (MeasurementChoice choice) => choice.code == canonical,
          )) {
            _choices[key] = canonical;
          }
        }
      case MeasurementFieldType.flag:
        if (value is bool) _flags[key] = value;
      case MeasurementFieldType.text:
        final TextEditingController? controller = _textControllers[key];
        if (controller != null && value != null) {
          controller.text = value.toString();
        }
    }
  }

  // --- Navigation and saving ------------------------------------------------

  void _next() {
    if (_step == 0) {
      final Set<FormFieldState<Object?>> invalid =
          _customerFormKey.currentState?.validateGranularly() ??
          <FormFieldState<Object?>>{};
      if (invalid.isNotEmpty) {
        final BuildContext context = invalid.first.context;
        if (context.mounted) {
          Scrollable.ensureVisible(
            context,
            duration: DesignTokens.motion,
            curve: Curves.easeOut,
            alignment: 0.35,
          );
        }
        return;
      }
    }
    setState(() => _step = _step + 1);
  }

  Widget _voiceIcon({required BuildContext context, required bool listening}) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Widget glyph = Icon(
      listening ? Icons.mic : Icons.mic_none,
      color: listening ? colors.error : null,
    );
    if (!listening) return glyph;

    final Widget ring = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.error.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      return Stack(
        alignment: Alignment.center,
        children: <Widget>[ring, glyph],
      );
    }
    final Animation<double> animation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        ScaleTransition(
          scale: Tween<double>(begin: 0.82, end: 1.15).animate(animation),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.75, end: 0.2).animate(animation),
            child: ring,
          ),
        ),
        glyph,
      ],
    );
  }

  void _setListening(bool listening) {
    if (!mounted) return;
    setState(() => _isListening = listening);
    if (listening) {
      if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
    }
  }

  String _speechErrorMessage(
    SpeechRecognitionError error,
    AppLocalizations l10n,
  ) {
    final String kind = error.errorMsg.toLowerCase();
    if (kind.contains('not_available') || kind.contains('unavailable')) {
      return l10n.speechUnavailable;
    }
    if (kind.contains('permission') || kind.contains('sound')) {
      return l10n.speechPermissionDenied;
    }
    return l10n.speechFailed;
  }

  Future<void> _startVoiceInput(int target) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String localeId = Localizations.localeOf(context).toLanguageTag();

    if (_isListening) {
      try {
        await _speech.stop();
      } catch (error) {
        debugPrint('Voice input stop failed: $error');
      }
      _setListening(false);
      return;
    }

    try {
      final bool available = await _speech.initialize(
        onError: (SpeechRecognitionError error) {
          _setListening(false);
          if (mounted) {
            AppSnackbar.error(context, _speechErrorMessage(error, l10n));
          }
        },
        onStatus: (String status) {
          if (status == 'done' || status == 'notListening') {
            _setListening(false);
          }
        },
      );
      if (!mounted) return;
      if (!available) {
        AppSnackbar.error(context, l10n.speechUnavailable);
        return;
      }
      final bool permitted = await _speech.hasPermission;
      if (!mounted) return;
      if (!permitted) {
        AppSnackbar.error(context, l10n.speechPermissionDenied);
        return;
      }

      _voiceTarget = target;
      _voiceBaseText = target == 0
          ? _nameController.text
          : _notesController.text;
      _setListening(true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,
          partialResults: true,
          pauseFor: const Duration(seconds: 3),
        ),
        onResult: (SpeechRecognitionResult result) {
          if (!mounted) return;
          setState(() {
            final String spoken = _voiceTarget == 0
                ? cleanName(result.recognizedWords)
                : result.recognizedWords.trim();
            final TextEditingController targetController = _voiceTarget == 0
                ? _nameController
                : _notesController;
            final String separator =
                _voiceBaseText.isNotEmpty && !_voiceBaseText.endsWith(' ')
                ? ' '
                : '';
            targetController.text = _voiceTarget == 0
                ? cleanName('$_voiceBaseText$separator$spoken')
                : '$_voiceBaseText$separator$spoken';
            if (result.finalResult) _isListening = false;
          });
          if (result.finalResult) _pulseController.stop();
        },
      );
    } catch (error) {
      debugPrint('Voice input failed: $error');
      _setListening(false);
      if (mounted) AppSnackbar.error(context, l10n.speechFailed);
    }
  }

  /// The step-1 Form is unmounted while step 2 is visible, so its FormState
  /// is null there. Validate the controllers directly when saving.
  bool _customerFieldsAreValid() {
    if (_nameController.text.trim().isEmpty) return false;
    if (!_noMobile && _phoneController.text.trim().isEmpty) return false;
    if (_validateCustomerNumber() != null) return false;
    return true;
  }

  Future<void> _save({required bool includeOrder}) async {
    if (!_customerFieldsAreValid()) {
      setState(() => _step = 0);
      return;
    }

    final OrderFormState? orderForm = _orderFormKey.currentState;
    final bool createOrder =
        includeOrder && orderForm != null && !orderForm.isUntouched;
    if (createOrder && !orderForm.validate()) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _isSaving = true);

    final Customer? old = widget.customer;
    final Customer customer = Customer(
      id: old?.id,
      customerNo: int.tryParse(_customerNumberController.text.trim()) ?? 0,
      name: _nameController.text.trim(),
      phone: _noMobile ? null : phoneDigits(_phoneController.text),
      address: _valueOrNull(_addressController.text),
      notes: _valueOrNull(_notesController.text),
      createdAt: old?.createdAt ?? DateTime.now(),
      updatedAt: old?.updatedAt,
      // Keep the legacy columns untouched for safety.
      length: old?.length,
      chest: old?.chest,
      waist: old?.waist,
      shoulder: old?.shoulder,
      sleeve: old?.sleeve,
      neck: old?.neck,
      shalwarLength: old?.shalwarLength,
      bottomOpening: old?.bottomOpening,
    );

    final List<MeasurementSet> sets = _buildMeasurementSets(
      customerId: old?.id ?? 0,
    );

    try {
      await _database.saveCustomerBundle(
        customer: customer,
        measurements: sets,
        order: createOrder ? orderForm.buildOrder(customerId: 0) : null,
        advance: createOrder ? orderForm.advance : 0,
        onOrderCreated: createOrder && _photoPaths.isNotEmpty
            ? (Transaction txn, int orderId) async {
                // Photos move and their rows insert inside the save transaction.
                final List<String> names = await _photoService
                    .moveTempIntoOrder(orderId, List<String>.of(_photoPaths));
                await _database.insertOrderPhotoFiles(txn, orderId, names);
              }
            : null,
      );
    } catch (error) {
      debugPrint('Failed to save customer: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, l10n.saveFailed);
      return;
    }

    CustomersRefreshNotifier.notify();
    if (createOrder) await OverdueCountNotifier.refresh();
    if (!mounted) return;
    AppSnackbar.success(context, l10n.customerSaved);
    _rememberValues();
    Navigator.of(context).pop(true);
  }

  /// Picks one cloth photo into the temporary wizard folder.
  Future<void> _pickOrderPhoto() async {
    if (_isPickingPhoto || _isSaving || !mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_photoPaths.length >= OrderPhotoService.maxPhotos) {
      AppSnackbar.info(context, l10n.photoLimitReached);
      return;
    }

    final ImageSource? source = await showOrderPhotoSourceSheet(context);
    if (source == null || !mounted) return;

    setState(() => _isPickingPhoto = true);
    try {
      final String path = await _photoService.pickTempPhoto(source);
      if (!mounted) {
        await _photoService.deleteTempFiles(<String>[path]);
        return;
      }
      setState(() {
        _photoPaths.add(path);
        _isPickingPhoto = false;
      });
    } on OrderPhotoCancelled {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
        AppSnackbar.info(context, l10n.photoCancelled);
      }
    } on OrderPhotoDenied {
      if (!mounted) return;
      setState(() => _isPickingPhoto = false);
      AppSnackbar.error(context, l10n.photoPermissionDenied);
    } on Object catch (error) {
      debugPrint('Could not pick order photo: $error');
      if (!mounted) return;
      setState(() => _isPickingPhoto = false);
      AppSnackbar.error(context, l10n.photoSaveFailed);
    }
  }

  /// Removes one unsaved photo and its temporary file.
  void _removeOrderPhoto(int index) {
    if (index < 0 || index >= _photoPaths.length) return;
    final String path = _photoPaths.removeAt(index);
    setState(() {});
    _photoService.deleteTempFiles(<String>[path]);
  }

  Widget _buildPhotosSection(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.orderPhotosLabel, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.rowGap),
        OrderPhotoStrip(
          paths: _photoPaths,
          onAdd: _pickOrderPhoto,
          onRemove: _isPickingPhoto ? null : _removeOrderPhoto,
        ),
      ],
    );
  }

  /// Builds only the sets that have at least one filled field.
  List<MeasurementSet> _buildMeasurementSets({required int customerId}) {
    final DateTime now = DateTime.now();
    final List<MeasurementSet> sets = <MeasurementSet>[];

    for (final String section in <String>[_qameez, _shalwar, _suit]) {
      final Map<String, double> values = <String, double>{};
      final Map<String, Object?> styles = <String, Object?>{};
      String? notes;

      final Set<String> seen = <String>{};
      for (final MeasurementFieldDef field in _fieldsForSection(section)) {
        if (!seen.add(field.key)) continue;
        final String key = _stateKey(section, field);

        switch (field.type) {
          case MeasurementFieldType.inches:
            final double? value = _measurements[key];
            if (value != null) values[field.key] = value;
          case MeasurementFieldType.count:
            final int count = _counts[key] ?? 0;
            if (count > 0) values[field.key] = count.toDouble();
          case MeasurementFieldType.choice:
            final String? code = _choices[key];
            if (code != null) styles[field.key] = code;
          case MeasurementFieldType.flag:
            if (_flags[key] == true) styles[field.key] = true;
          case MeasurementFieldType.text:
            final String text = _textControllers[key]?.text.trim() ?? '';
            if (text.isEmpty) break;
            if (field.key == 'notes') {
              notes = text;
            } else {
              styles[field.key] = text;
            }
        }
      }

      if (values.isEmpty &&
          styles.isEmpty &&
          (notes == null || notes.isEmpty)) {
        continue;
      }

      sets.add(
        MeasurementSet(
          customerId: customerId,
          garmentType: section,
          measuredOn: dateOnly(_measuredOn),
          updatedAt: now,
          values: values,
          styles: styles,
          notes: notes,
        ),
      );
    }

    return sets;
  }

  static String? _valueOrNull(String text) {
    final String value = text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _pickMeasurementDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _measuredOn,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(() => _measuredOn = dateOnly(picked));
  }

  // --- Labels ---------------------------------------------------------------

  String _label(MeasurementFieldDef field) {
    final String language = Localizations.localeOf(context).languageCode;
    return language == 'ur' ? field.labelUr : field.labelEn;
  }

  String _choiceLabel(MeasurementChoice choice) {
    final String language = Localizations.localeOf(context).languageCode;
    return language == 'ur' ? choice.labelUr : choice.labelEn;
  }

  // --- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return PopScope<Object?>(
      canPop: !_hasUnsavedEdits() || _isSaving,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final NavigatorState navigator = Navigator.of(context);
        final bool? discard = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: Text(l10n.discardChangesTitle),
            content: Text(l10n.discardChangesMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.keepEditing),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.discardChanges),
              ),
            ],
          ),
        );
        if (discard == true && mounted) navigator.pop(true);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Text(
            _isEditing ? l10n.editCustomerTitle : l10n.addCustomerTitle,
          ),
        ),
        body: SafeArea(
          top: false,
          child: AbsorbPointer(
            absorbing: _isSaving,
            child: _step == 0
                ? _buildCustomerStep(l10n)
                : _step == 1
                ? _buildMeasurementStep(l10n)
                : _buildOrderStep(l10n),
          ),
        ),
      ),
    );
  }

  /// Centered, fixed-width buttons placed inside the scrolling content.
  Widget _wizardButton(
    String label,
    IconData icon,
    VoidCallback? onPressed, {
    bool outlined = false,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: 130,
      height: 48,
      child: LoadingButton(
        label: label,
        icon: icon,
        onPressed: onPressed,
        outlined: outlined,
        isLoading: isLoading,
      ),
    );
  }

  /// One centred group of equal-width buttons. Row mirrors itself in RTL.
  Widget _wizardButtonPair(List<Widget> buttons) => Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int index = 0; index < buttons.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: AppSpacing.columnGap),
          buttons[index],
        ],
      ],
    ),
  );

  Widget _buildFooter(AppLocalizations l10n) {
    if (_step == 0) {
      return _wizardButtonPair(<Widget>[
        _wizardButton(
          l10n.nextButton,
          Icons.arrow_forward,
          _isSaving ? null : _next,
          isLoading: _isSaving,
        ),
      ]);
    }

    final Widget previous = _wizardButton(
      l10n.previousButton,
      Icons.arrow_back,
      _isSaving ? null : () => setState(() => _step -= 1),
      outlined: true,
    );

    if (_step < 2) {
      return _wizardButtonPair(<Widget>[
        previous,
        _wizardButton(
          l10n.nextButton,
          Icons.arrow_forward,
          _isSaving ? null : _next,
          isLoading: _isSaving,
        ),
      ]);
    }

    final Widget save = _wizardButton(
      l10n.saveButton,
      Icons.save_outlined,
      _isSaving ? null : () => _save(includeOrder: true),
      isLoading: _isSaving,
    );

    if (_isEditing) {
      return _wizardButtonPair(<Widget>[previous, save]);
    }

    // Three actions: primary on top, the other two centred underneath.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        _wizardButtonPair(<Widget>[save]),
        const SizedBox(height: AppSpacing.columnGap),
        _wizardButtonPair(<Widget>[
          previous,
          SizedBox(
            width: 130,
            height: 48,
            child: TextButton(
              onPressed: _isSaving ? null : () => _save(includeOrder: false),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.saveWithoutOrder),
              ),
            ),
          ),
        ]),
      ],
    );
  }

  /// Shared scroll body: the step header is wider than the form column.
  Widget _stepContent(
    List<Widget> children,
    AppLocalizations l10n, {
    required Widget header,
    required String title,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.only(
          bottom:
              AppSpacing.buttonTopGap +
              MediaQuery.viewPaddingOf(context).bottom +
              MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              key: const ValueKey<String>('wizard_step_header'),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.stepHeaderHorizontalPadding,
              ),
              child: header,
            ),
            const SizedBox(height: 24),
            FormWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sectionGap),
                  ...children,
                  const SizedBox(height: AppSpacing.buttonTopGap),
                  _buildFooter(l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepHeader(AppLocalizations l10n) => _WizardProgress(
    step: _step,
    l10n: l10n,
    labels: <String>[l10n.stepCustomer, l10n.stepMeasurement, l10n.stepOrder],
  );

  Widget _buildCustomerStep(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Form(
      key: _customerFormKey,
      child: _stepContent(
        <Widget>[
          Text(
            l10n.customerBasicInfoSubtitle,
            textAlign: TextAlign.start,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          TextFormField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) => _phoneFocusNode.requestFocus(),
            inputFormatters: <TextInputFormatter>[const NameInputFormatter()],
            decoration: InputDecoration(
              labelText: l10n.customerNameHint,
              hintText: _isListening && _voiceTarget == 0
                  ? l10n.listening
                  : null,
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: IconButton(
                tooltip: _isListening && _voiceTarget == 0
                    ? l10n.listening
                    : l10n.microphoneButton,
                onPressed: () => _startVoiceInput(0),
                icon: _voiceIcon(
                  context: context,
                  listening: _isListening && _voiceTarget == 0,
                ),
              ),
            ),
            validator: (String? value) {
              final String cleaned = cleanName(value ?? '');
              final int letters = cleaned
                  .replaceAll(RegExp(r'[^\p{L}]', unicode: true), '')
                  .length;
              if (letters < 2) return l10n.nameRequired;
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          TextFormField(
            controller: _phoneController,
            focusNode: _phoneFocusNode,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            enabled: !_noMobile,
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) {
              if (_moreDetailsExpanded) {
                _customerNumberFocusNode.requestFocus();
              } else {
                FocusManager.instance.primaryFocus?.unfocus();
              }
            },
            inputFormatters: <TextInputFormatter>[const PhoneInputFormatter()],
            decoration: InputDecoration(
              labelText: l10n.mobileNumberHint,
              hintText:
                  _phoneFocusNode.hasFocus && _phoneController.text.isEmpty
                  ? l10n.mobileNumberFormatHint
                  : null,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            validator: (String? value) {
              if (_noMobile) return null;
              if (!isValidPhone(value ?? '')) return l10n.phoneRequired;
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          InputCheckbox(
            label: l10n.noMobileCheckbox,
            value: _noMobile,
            onChanged: (bool value) {
              setState(() {
                _noMobile = value;
                if (_noMobile) _phoneController.clear();
              });
            },
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          _buildMoreDetails(l10n),
        ],
        l10n,
        header: _stepHeader(l10n),
        title: l10n.customerDetailsTitle,
      ),
    );
  }

  /// Collapsible "More details" section: a rotating chevron with no dividers.
  Widget _buildMoreDetails(AppLocalizations l10n) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
          onTap: () =>
              setState(() => _moreDetailsExpanded = !_moreDetailsExpanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.rowGap),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.moreDetailsSection,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                AnimatedRotation(
                  turns: _moreDetailsExpanded ? 0.5 : 0,
                  duration: DesignTokens.motion,
                  child: Icon(AppIcons.chevron(context)),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: DesignTokens.motion,
          curve: Curves.easeOut,
          alignment: AlignmentDirectional.topCenter,
          child: _moreDetailsExpanded
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextFormField(
                      controller: _customerNumberController,
                      focusNode: _customerNumberFocusNode,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) => _addressFocusNode.requestFocus(),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.customerNumberLabel,
                      ),
                      validator: (_) => _validateCustomerNumber(),
                    ),
                    const SizedBox(height: AppSpacing.fieldGap),
                    TextFormField(
                      controller: _addressController,
                      focusNode: _addressFocusNode,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) => _notesFocusNode.requestFocus(),
                      minLines: 1,
                      maxLines: 2,
                      decoration: InputDecoration(labelText: l10n.addressLabel),
                    ),
                    const SizedBox(height: AppSpacing.fieldGap),
                    RemarksField(
                      label: l10n.notesLabel,
                      controller: _notesController,
                      focusNode: _notesFocusNode,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                    ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _buildOrderStep(AppLocalizations l10n) {
    return _stepContent(
      <Widget>[
        OrderForm(key: _orderFormKey),
        const SizedBox(height: AppSpacing.sectionGap),
        _buildPhotosSection(l10n),
      ],
      l10n,
      header: _stepHeader(l10n),
      title: l10n.orderDetailsTitle,
    );
  }

  Widget _buildMeasurementStep(AppLocalizations l10n) {
    return AppSkeleton(
      isLoading: _isLoadingMeasurements,
      child: Form(
        child: _stepContent(
          <Widget>[
            _buildMeasurementDateField(l10n),
            SizedBox(height: AppSpacing.fieldGap),
            _buildMeasurementCard(
              l10n.garmentQameez,
              Icons.straighten_outlined,
              <Widget>[..._buildQameezRows(), ..._buildCollarCuffRows()],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            _buildMeasurementCard(
              l10n.garmentShalwar,
              Icons.straighten_outlined,
              _buildShalwarRows(),
            ),
            SizedBox(height: AppSpacing.sectionGap),
            _buildMeasurementCard(
              l10n.featuresSection,
              Icons.checklist_outlined,
              _buildFeatureRows(),
            ),
          ],
          l10n,
          header: _stepHeader(l10n),
          title: l10n.measurementTab,
        ),
      ),
    );
  }

  Widget _buildMeasurementDateField(AppLocalizations l10n) {
    return InkWell(
      onTap: _isSaving ? null : _pickMeasurementDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.measurementDateLabel,

          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(formatShortDate(context, _measuredOn)),
      ),
    );
  }

  Widget _buildMeasurementCard(String title, IconData icon, List<Widget> rows) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // The date field and the section cards share FormWidth. The card has no
    // extra horizontal margin, so its outer edges match the date field's.
    return AppCard(
      verticalMargin: 0,
      horizontalMargin: 0,
      // No horizontal inset: fields align with the date field and other
      // form fields, which already carry the 16 dp screen margin.
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: AppSpacing.cardInnerPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 20, color: colors.primary),
              const SizedBox(width: AppSpacing.columnGap),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardTitleGap),
          ...rows,
        ],
      ),
    );
  }

  List<Widget> _buildQameezRows() {
    return <List<MeasurementFieldDef>>[
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'length')!,
        MeasurementCatalog.field(_qameez, 'teera')!,
      ],
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'sleeve')!,
        MeasurementCatalog.field(_qameez, 'armpit')!,
      ],
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'width')!,
        MeasurementCatalog.field(_qameez, 'chest')!,
      ],
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'frontPocketCount')!,
        MeasurementCatalog.field(_qameez, 'frontPocketSize')!,
      ],
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'sidePocketCount')!,
        MeasurementCatalog.field(_qameez, 'chaak')!,
      ],
    ].map((row) => _buildRow(row, section: _qameez)).toList();
  }

  List<Widget> _buildCollarCuffRows() {
    return <List<MeasurementFieldDef>>[
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'collarSize')!,
        MeasurementCatalog.field(_qameez, 'collarType')!,
      ],
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_qameez, 'cuffSize')!,
        MeasurementCatalog.field(_qameez, 'cuffType')!,
      ],
      <MeasurementFieldDef>[MeasurementCatalog.field(_qameez, 'sherwaniNote')!],
    ].map((row) => _buildRow(row, section: _qameez)).toList();
  }

  List<Widget> _buildShalwarRows() {
    return <List<MeasurementFieldDef>>[
      <MeasurementFieldDef>[MeasurementCatalog.field(_shalwar, 'style')!],
      <MeasurementFieldDef>[MeasurementCatalog.field(_shalwar, 'pocketType')!],
      <MeasurementFieldDef>[
        MeasurementCatalog.field(_shalwar, 'length')!,
        MeasurementCatalog.field(_shalwar, 'pancha')!,
      ],
      <MeasurementFieldDef>[MeasurementCatalog.field(_shalwar, 'width')!],
      <MeasurementFieldDef>[MeasurementCatalog.field(_shalwar, 'notes')!],
    ].map((row) => _buildRow(row, section: _shalwar)).toList();
  }

  List<Widget> _buildFeatureRows() {
    final List<MeasurementFieldDef> block = MeasurementCatalog.featureFields;
    return <List<MeasurementFieldDef>>[
      block.sublist(0, 2),
      block.sublist(2, 4),
      block.sublist(4, 6),
      block.sublist(6),
    ].map((row) => _buildRow(row, section: _suit)).toList();
  }

  /// No fixed block height: fields keep their natural height, and only the
  /// focused measurement field expands its chip row (see [MeasurementSpacing]).
  Widget _fieldSlot(MeasurementFieldDef field, String section) =>
      _buildField(field, section);

  Widget _buildRow(
    List<MeasurementFieldDef> fields, {
    required String section,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.rowGap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int index = 0; index < fields.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(width: AppSpacing.columnGap),
            Expanded(child: _fieldSlot(fields[index], section)),
          ],
        ],
      ),
    );
  }

  /// Builds one catalog field. [section] is only used to scope `notes`.
  Widget _buildField(MeasurementFieldDef field, [String? section]) {
    final String resolvedSection = section ?? _sectionFor(field);
    final String key = _stateKey(resolvedSection, field);
    final String label = _label(field);

    switch (field.type) {
      case MeasurementFieldType.inches:
        return MeasurementInput(
          label: label,
          initialValue: _measurements[key],
          onChanged: (double? value) =>
              setState(() => _measurements[key] = value),
          step: field.fractionStep,
          min: field.min ?? 0,
          max: field.max ?? 120,
          enabled: !_isSaving,
        );

      case MeasurementFieldType.count:
        return CountStepper(
          label: label,
          value: _counts[key] ?? 0,
          min: (field.min ?? 0).toInt(),
          max: (field.max ?? 99).toInt(),
          enabled: !_isSaving,
          onChanged: (int value) => setState(() {
            _counts[key] = value;
            _measurements[key] = value.toDouble();
          }),
        );

      case MeasurementFieldType.choice:
        if (field.key == 'collarType' ||
            field.key == 'cuffType' ||
            field.key == 'button') {
          return _buildDesignPicker(field, key, label);
        }
        return _buildListPicker(field, key, label);

      case MeasurementFieldType.flag:
        return InputCheckbox(
          label: label,
          value: _flags[key] ?? false,
          enabled: !_isSaving,
          onChanged: (bool value) => setState(() => _flags[key] = value),
        );

      case MeasurementFieldType.text:
        if (field.key == 'notes' || field.key == 'sherwaniNote') {
          return RemarksField(
            label: label,
            controller: _textControllers[key]!,
            enabled: !_isSaving,
          );
        }
        return TextFormField(
          controller: _textControllers[key],
          enabled: !_isSaving,
          minLines: 1,
          maxLines: 1,
          decoration: InputDecoration(labelText: label),
        );
    }
  }

  FocusNode _pickerFocus(String key) => _pickerFocusNodes.putIfAbsent(
    key,
    () => FocusNode()..addListener(() => setState(() {})),
  );

  Widget _buildDesignPicker(
    MeasurementFieldDef field,
    String key,
    String label,
  ) {
    final ThemeData theme = Theme.of(context);
    final MeasurementChoice? selected = field.choices
        .cast<MeasurementChoice?>()
        .firstWhere(
          (MeasurementChoice? choice) => choice?.code == _choices[key],
          orElse: () => null,
        );

    final FocusNode focusNode = _pickerFocus(key);
    return Builder(
      builder: (BuildContext fieldContext) => Focus(
        focusNode: focusNode,
        child: InkWell(
          onTap: _isSaving
              ? null
              : () {
                  focusNode.requestFocus();
                  _showOptionPopup(fieldContext, field, key);
                },
          child: InputDecorator(
            isFocused: focusNode.hasFocus,
            decoration: InputDecoration(
              labelText: label,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              selected == null ? '' : _choiceLabel(selected),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListPicker(MeasurementFieldDef field, String key, String label) {
    final ThemeData theme = Theme.of(context);
    final MeasurementChoice? selected = field.choices
        .cast<MeasurementChoice?>()
        .firstWhere(
          (MeasurementChoice? choice) => choice?.code == _choices[key],
          orElse: () => null,
        );

    final FocusNode focusNode = _pickerFocus(key);
    return Builder(
      builder: (BuildContext fieldContext) => Focus(
        focusNode: focusNode,
        child: InkWell(
          onTap: _isSaving
              ? null
              : () {
                  focusNode.requestFocus();
                  _showOptionPopup(fieldContext, field, key);
                },
          child: InputDecorator(
            isFocused: focusNode.hasFocus,
            decoration: InputDecoration(
              labelText: label,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              selected == null ? '' : _choiceLabel(selected),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }

  /// Small popup anchored under (or above) its own field. Never full screen.
  Future<void> _showOptionPopup(
    BuildContext fieldContext,
    MeasurementFieldDef field,
    String key,
  ) async {
    final RenderObject? renderObject = fieldContext.findRenderObject();
    if (renderObject is! RenderBox) return;

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Rect rect =
        renderObject.localToGlobal(Offset.zero) & renderObject.size;
    final Size screen = MediaQuery.sizeOf(context);

    const double itemHeight = 48;
    final double maxHeight = (field.choices.length * itemHeight).clamp(
      0.0,
      itemHeight * 5,
    );
    final bool opensBelow =
        screen.height - rect.bottom - 8 >= maxHeight || rect.top < maxHeight;
    final double top = opensBelow ? rect.bottom + 4 : rect.top - maxHeight - 4;
    final RelativeRect position = RelativeRect.fromLTRB(
      rect.left,
      top.clamp(8.0, screen.height - maxHeight - 8),
      screen.width - rect.right,
      8,
    );

    final String? code = await showMenu<String>(
      context: context,
      position: position,
      color: colors.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.popupRadius),
        side: BorderSide(color: colors.outlineVariant),
      ),
      constraints: BoxConstraints(
        minWidth: rect.width,
        maxWidth: rect.width,
        maxHeight: maxHeight,
      ),
      items: field.choices
          .map(
            (MeasurementChoice choice) => PopupMenuItem<String>(
              value: choice.code,
              height: itemHeight,
              child: _popupOption(choice, _choices[key] == choice.code),
            ),
          )
          .toList(),
    );

    if (code != null && mounted) {
      setState(() => _choices[key] = code);
    }
  }

  Widget _popupOption(MeasurementChoice choice, bool selected) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: selected
          ? BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.popupRadius),
            )
          : null,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              _choiceLabel(choice),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: selected ? colors.onPrimaryContainer : colors.onSurface,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (selected) Icon(Icons.check, size: 18, color: colors.primary),
        ],
      ),
    );
  }

  /// Guesses the section for a field when the caller did not provide one.
  /// Only `notes` is ambiguous; it defaults to the suit feature set.
  String _sectionFor(MeasurementFieldDef field) {
    if (field.key == 'notes') return _suit;
    if (MeasurementCatalog.qameezFields.contains(field)) return _qameez;
    if (MeasurementCatalog.shalwarFields.contains(field)) return _shalwar;
    return _suit;
  }
}

/// Small progress bar plus step indicators shown at the top of the wizard.
class _WizardProgress extends StatelessWidget {
  const _WizardProgress({
    required this.step,
    required this.labels,
    required this.l10n,
  });

  final int step;
  final List<String> labels;
  final AppLocalizations l10n;

  static const double _circleRadius = AppSpacing.stepCircleDiameter / 2;
  static const double _lineThickness = 2;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextDirection direction = Directionality.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double cell = constraints.maxWidth / labels.length;
        final double halfCell = cell / 2;

        // Directional coordinates: start is the first circle's side, so the
        // same numbers mirror automatically in Urdu RTL. The lines end exactly
        // on each circle's circumference; the circles are painted above them.
        final List<double> starts = <double>[
          _circleRadius * 2,
          cell + halfCell + _circleRadius,
        ];
        final List<double> ends = <double>[
          cell + halfCell - _circleRadius,
          cell * 3 - _circleRadius * 2,
        ];

        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            for (int index = 0; index < starts.length; index++)
              Positioned.directional(
                key: ValueKey<String>('progress_connector_$index'),
                textDirection: direction,
                start: starts[index],
                top: _circleRadius - _lineThickness / 2,
                child: _Connector(
                  id: index,
                  width: ends[index] - starts[index],
                  filled: step > index,
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int index = 0; index < labels.length; index++) ...<Widget>[
                  Expanded(
                    child: Align(
                      alignment: index == 0
                          ? AlignmentDirectional.centerStart
                          : index == labels.length - 1
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        // Align the circle itself to the cell edge/centre;
                        // connectors then end exactly on its circumference.
                        crossAxisAlignment: index == 0
                            ? CrossAxisAlignment.start
                            : index == labels.length - 1
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.center,
                        children: <Widget>[
                          Builder(
                            builder: (BuildContext context) {
                              final bool completed = index < step;
                              final bool current = index == step;
                              final String semanticsLabel = completed
                                  ? l10n.stepSemanticsCompleted(
                                      index + 1,
                                      labels.length,
                                      labels[index],
                                    )
                                  : current
                                  ? l10n.stepSemanticsCurrent(
                                      index + 1,
                                      labels.length,
                                      labels[index],
                                    )
                                  : l10n.stepSemanticsUpcoming(
                                      index + 1,
                                      labels.length,
                                      labels[index],
                                    );
                              return Semantics(
                                key: ValueKey<String>('step_circle_$index'),
                                container: true,
                                label: semanticsLabel,
                                child: Container(
                                  key: ValueKey<String>(
                                    'step_circle_shape_$index',
                                  ),
                                  width: _circleRadius * 2,
                                  height: _circleRadius * 2,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: completed
                                        ? colors.primary
                                        : colors.surface,
                                    border: Border.all(
                                      color: current
                                          ? colors.primary
                                          : colors.outlineVariant,
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: completed
                                        ? Icon(
                                            Icons.check,
                                            size: 13,
                                            color: colors.onPrimary,
                                          )
                                        : Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: current
                                                  ? colors.primary
                                                  : colors.onSurfaceVariant,
                                              fontWeight: current
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labels[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontSize: 13,
                                fontWeight: index == step
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: index <= step
                                    ? colors.onSurface
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}

/// One thin connector between two step circles. The grey base is always drawn;
/// the blue fill grows from the completed circle towards the next one.
class _Connector extends StatelessWidget {
  const _Connector({
    required this.id,
    required this.width,
    required this.filled,
  });

  final int id;
  final double width;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          key: ValueKey<String>('progress_connector_${id}_base'),
          width: width,
          height: _WizardProgress._lineThickness,
          color: colors.outlineVariant,
        ),
        Positioned.directional(
          textDirection: Directionality.of(context),
          start: 0,
          top: 0,
          child: AnimatedContainer(
            key: ValueKey<String>('progress_connector_${id}_fill'),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: filled ? width : 0,
            height: _WizardProgress._lineThickness,
            color: filled ? colors.primary : Colors.transparent,
          ),
        ),
      ],
    );
  }
}
