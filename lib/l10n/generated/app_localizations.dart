import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// Application name shown in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'Darzi Register'**
  String get appTitle;

  /// Label for the Customers tab.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTab;

  /// Label for the center Add button.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addTab;

  /// Label for the Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTab;

  /// Label for the Settings tab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// Title of the Customers screen.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// Title of the Orders placeholder screen.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// Title of the Settings placeholder screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Title of the screen used to create a customer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomerTitle;

  /// Title of the screen used to edit a customer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomerTitle;

  /// Title of the customer detail screen.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetailsTitle;

  /// No description provided for @customerBasicInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s basic information'**
  String get customerBasicInfoSubtitle;

  /// Hint text of the customer search field.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchCustomersHint;

  /// Empty state shown when the customer list is empty.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomers;

  /// Empty state shown when a search returns nothing.
  ///
  /// In en, this message translates to:
  /// **'No matching customers'**
  String get noSearchResults;

  /// Label for the customer name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// Label for the customer phone field.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// Label for the customer address field.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// Label for the customer notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// Heading for the measurement fields and section.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurementsSection;

  /// Measurement label for length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get lengthLabel;

  /// Measurement label for chest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get chestLabel;

  /// Measurement label for waist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get waistLabel;

  /// Measurement label for shoulder.
  ///
  /// In en, this message translates to:
  /// **'Shoulder'**
  String get shoulderLabel;

  /// Measurement label for sleeve.
  ///
  /// In en, this message translates to:
  /// **'Sleeve'**
  String get sleeveLabel;

  /// Measurement label for neck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get neckLabel;

  /// Measurement label for shalwar length.
  ///
  /// In en, this message translates to:
  /// **'Shalwar Length'**
  String get shalwarLengthLabel;

  /// Measurement label for the bottom opening.
  ///
  /// In en, this message translates to:
  /// **'Bottom Opening'**
  String get bottomOpeningLabel;

  /// Label of the save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// Label/tooltip of the edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// Label of the delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// Label of the cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Title of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete customer?'**
  String get deleteCustomerTitle;

  /// Body of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This customer, their orders and payments will be permanently deleted.'**
  String get deleteCustomerMessage;

  /// Validation message when the name field is empty.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// Validation message for a non-numeric measurement.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// Heading of the future orders and khata section.
  ///
  /// In en, this message translates to:
  /// **'Orders / Khata'**
  String get ordersKhataSection;

  /// Placeholder text for features that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// Shown when a customer has no measurements saved.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get notRecorded;

  /// Label for the date a customer was added.
  ///
  /// In en, this message translates to:
  /// **'Added on'**
  String get addedOnLabel;

  /// Error shown when saving a customer fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save the customer. Please try again.'**
  String get saveFailed;

  /// Error shown when deleting a customer fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the customer. Please try again.'**
  String get deleteFailed;

  /// Hint text of the orders search field.
  ///
  /// In en, this message translates to:
  /// **'Search by customer name'**
  String get searchOrdersHint;

  /// Order filter chip that shows every order.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Label for a pending order.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// Label for a ready order.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// Label for a delivered order.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// Heading of the order status control.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// Button that opens the new order form.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrderButton;

  /// Empty state shown when the order list is empty.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrders;

  /// Empty state shown when an order search returns nothing.
  ///
  /// In en, this message translates to:
  /// **'No matching orders found'**
  String get noOrderSearchResults;

  /// Garment type and quantity, e.g. Shalwar Kameez × 2.
  ///
  /// In en, this message translates to:
  /// **'{garment} × {quantity}'**
  String garmentQuantity(String garment, String quantity);

  /// Short label for the delivery date on order cards.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryLabel;

  /// Label for the amount still owed (baqaya).
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceLabel;

  /// Label for a customer's total balance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalanceLabel;

  /// Title of the order detail screen.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailsTitle;

  /// Heading of the order information card.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderInfoSection;

  /// Label for a customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerLabel;

  /// Label for the garment type field.
  ///
  /// In en, this message translates to:
  /// **'Garment type'**
  String get garmentTypeLabel;

  /// Label for the order quantity field.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// Label for the order price field.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// Label for the advance payment entered with a new order.
  ///
  /// In en, this message translates to:
  /// **'Advance paid'**
  String get advanceLabel;

  /// Label for the delivery date field.
  ///
  /// In en, this message translates to:
  /// **'Delivery date'**
  String get deliveryDateLabel;

  /// Heading of the payments (khata) section.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsSection;

  /// Shown when an order has no payments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get noPayments;

  /// Button that opens the add payment sheet.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get addPaymentButton;

  /// Label for the amount already paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLabel;

  /// Label for the remaining balance.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remainingLabel;

  /// Live remaining amount under total and advance fields.
  ///
  /// In en, this message translates to:
  /// **'Remaining: Rs {amount}'**
  String remainingAmount(String amount);

  /// Label for the payment amount field.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get paymentAmountLabel;

  /// Label for the payment date field.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentDateLabel;

  /// Label for the optional payment note field.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get paymentNoteLabel;

  /// Title of the screen used to create an order.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrderTitle;

  /// Title of the screen used to edit an order.
  ///
  /// In en, this message translates to:
  /// **'Edit Order'**
  String get editOrderTitle;

  /// Hint and validation message for the order customer field.
  ///
  /// In en, this message translates to:
  /// **'Select a customer'**
  String get selectCustomerHint;

  /// Hint of the customer search field in the order picker.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get searchCustomersPickerHint;

  /// Validation message when no garment type is selected.
  ///
  /// In en, this message translates to:
  /// **'Select a garment type'**
  String get garmentRequired;

  /// Validation message for an invalid order price.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get priceRequired;

  /// Validation message for an invalid order quantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get quantityRequired;

  /// Validation message when the advance is larger than the price.
  ///
  /// In en, this message translates to:
  /// **'Advance cannot be more than the price'**
  String get advanceTooHigh;

  /// Validation message for an invalid payment amount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get amountRequired;

  /// Validation message when a payment is larger than the balance.
  ///
  /// In en, this message translates to:
  /// **'Amount cannot be more than the remaining balance'**
  String get amountTooHigh;

  /// Validation message when no delivery date is selected.
  ///
  /// In en, this message translates to:
  /// **'Select a delivery date'**
  String get deliveryDateRequired;

  /// Garment type: shalwar kameez.
  ///
  /// In en, this message translates to:
  /// **'Shalwar Kameez'**
  String get garmentShalwarKameez;

  /// Garment type: waistcoat.
  ///
  /// In en, this message translates to:
  /// **'Waistcoat'**
  String get garmentWaistcoat;

  /// Garment type: pant shirt.
  ///
  /// In en, this message translates to:
  /// **'Pant Shirt'**
  String get garmentPantShirt;

  /// Garment type: coat.
  ///
  /// In en, this message translates to:
  /// **'Coat'**
  String get garmentCoat;

  /// Garment type: other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get garmentOther;

  /// Error shown when saving an order fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save the order. Please try again.'**
  String get saveOrderFailed;

  /// Title of the delete order dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete order?'**
  String get deleteOrderTitle;

  /// Body of the delete order dialog.
  ///
  /// In en, this message translates to:
  /// **'This order and all its payments will be permanently deleted.'**
  String get deleteOrderMessage;

  /// Error shown when deleting an order fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the order. Please try again.'**
  String get deleteOrderFailed;

  /// Message of the full screen loader while an order is deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleting order…'**
  String get deletingOrder;

  /// Error shown when changing an order's status fails.
  ///
  /// In en, this message translates to:
  /// **'Could not change the status. Please try again.'**
  String get statusUpdateFailed;

  /// Error shown when saving a payment fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save the payment. Please try again.'**
  String get savePaymentFailed;

  /// Title of the delete payment dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete payment?'**
  String get deletePaymentTitle;

  /// Body of the delete payment dialog.
  ///
  /// In en, this message translates to:
  /// **'This payment will be permanently deleted.'**
  String get deletePaymentMessage;

  /// Error shown when deleting a payment fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the payment. Please try again.'**
  String get deletePaymentFailed;

  /// Shown on a customer's detail screen when they have no orders.
  ///
  /// In en, this message translates to:
  /// **'No orders for this customer yet.'**
  String get noCustomerOrders;

  /// Empty state of the customer picker in the order form.
  ///
  /// In en, this message translates to:
  /// **'No customers found. Add a customer first.'**
  String get noCustomersForOrder;

  /// Tooltip for a delivery date that is due soon.
  ///
  /// In en, this message translates to:
  /// **'Due within 2 days'**
  String get dueSoonTooltip;

  /// Tooltip for an overdue delivery date.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueTooltip;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @stepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get stepCustomer;

  /// No description provided for @stepMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get stepMeasurement;

  /// No description provided for @stepOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get stepOrder;

  /// Accessibility label for a completed wizard step.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}, {label}, completed'**
  String stepSemanticsCompleted(int step, int total, String label);

  /// Accessibility label for the current wizard step.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}, {label}, current'**
  String stepSemanticsCurrent(int step, int total, String label);

  /// Accessibility label for a future wizard step.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}, {label}, not completed'**
  String stepSemanticsUpcoming(int step, int total, String label);

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @previousButton.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousButton;

  /// No description provided for @saveAllButton.
  ///
  /// In en, this message translates to:
  /// **'Save All'**
  String get saveAllButton;

  /// No description provided for @skipOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Save customer only'**
  String get skipOrderButton;

  /// No description provided for @moreDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get moreDetailsSection;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is required'**
  String get phoneRequired;

  /// No description provided for @noMobileCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Customer has no mobile number'**
  String get noMobileCheckbox;

  /// No description provided for @lastModifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get lastModifiedLabel;

  /// No description provided for @receivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receivedLabel;

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get totalAmountLabel;

  /// No description provided for @moreInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'More instructions'**
  String get moreInstructionsLabel;

  /// No description provided for @orderNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumberLabel;

  /// No description provided for @featuresSection.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get featuresSection;

  /// No description provided for @addGarmentButton.
  ///
  /// In en, this message translates to:
  /// **'Add garment'**
  String get addGarmentButton;

  /// No description provided for @measurementDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Measurement date'**
  String get measurementDateLabel;

  /// No description provided for @garmentQameez.
  ///
  /// In en, this message translates to:
  /// **'Qameez'**
  String get garmentQameez;

  /// No description provided for @garmentShalwar.
  ///
  /// In en, this message translates to:
  /// **'Shalwar'**
  String get garmentShalwar;

  /// No description provided for @garmentSuit.
  ///
  /// In en, this message translates to:
  /// **'Suit'**
  String get garmentSuit;

  /// No description provided for @measurementLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get measurementLength;

  /// No description provided for @measurementTeera.
  ///
  /// In en, this message translates to:
  /// **'Shoulder (teera)'**
  String get measurementTeera;

  /// No description provided for @measurementSleeve.
  ///
  /// In en, this message translates to:
  /// **'Sleeve'**
  String get measurementSleeve;

  /// No description provided for @measurementArmpit.
  ///
  /// In en, this message translates to:
  /// **'Armhole'**
  String get measurementArmpit;

  /// No description provided for @measurementWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get measurementWidth;

  /// No description provided for @measurementChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get measurementChest;

  /// No description provided for @measurementFrontPocket.
  ///
  /// In en, this message translates to:
  /// **'Front pocket count'**
  String get measurementFrontPocket;

  /// No description provided for @measurementFrontPocketNote.
  ///
  /// In en, this message translates to:
  /// **'Front pocket note'**
  String get measurementFrontPocketNote;

  /// No description provided for @measurementSidePocket.
  ///
  /// In en, this message translates to:
  /// **'Side pocket count'**
  String get measurementSidePocket;

  /// No description provided for @measurementChaak.
  ///
  /// In en, this message translates to:
  /// **'Slit (chaak)'**
  String get measurementChaak;

  /// No description provided for @measurementSherwani.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get measurementSherwani;

  /// No description provided for @measurementCollarSize.
  ///
  /// In en, this message translates to:
  /// **'Collar size'**
  String get measurementCollarSize;

  /// No description provided for @measurementCollarType.
  ///
  /// In en, this message translates to:
  /// **'Collar type'**
  String get measurementCollarType;

  /// No description provided for @measurementCuff.
  ///
  /// In en, this message translates to:
  /// **'Cuff size'**
  String get measurementCuff;

  /// No description provided for @measurementCuffType.
  ///
  /// In en, this message translates to:
  /// **'Cuff type'**
  String get measurementCuffType;

  /// No description provided for @measurementAdditionalInfo.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get measurementAdditionalInfo;

  /// No description provided for @measurementShalwarStyle.
  ///
  /// In en, this message translates to:
  /// **'Shalwar'**
  String get measurementShalwarStyle;

  /// No description provided for @measurementPocketType.
  ///
  /// In en, this message translates to:
  /// **'Pocket type'**
  String get measurementPocketType;

  /// No description provided for @measurementPancha.
  ///
  /// In en, this message translates to:
  /// **'Ankle / pancha'**
  String get measurementPancha;

  /// No description provided for @measurementShalwarWidth.
  ///
  /// In en, this message translates to:
  /// **'Shalwar width'**
  String get measurementShalwarWidth;

  /// No description provided for @measurementButton.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get measurementButton;

  /// No description provided for @measurementThread.
  ///
  /// In en, this message translates to:
  /// **'Thread'**
  String get measurementThread;

  /// No description provided for @measurementStitch.
  ///
  /// In en, this message translates to:
  /// **'Stitching'**
  String get measurementStitch;

  /// No description provided for @measurementHem.
  ///
  /// In en, this message translates to:
  /// **'Daman type'**
  String get measurementHem;

  /// No description provided for @measurementDoublePatti.
  ///
  /// In en, this message translates to:
  /// **'Double placket'**
  String get measurementDoublePatti;

  /// No description provided for @measurementEmbroidery.
  ///
  /// In en, this message translates to:
  /// **'Embroidery'**
  String get measurementEmbroidery;

  /// No description provided for @measurementChaakPattiButton.
  ///
  /// In en, this message translates to:
  /// **'Chaak placket button'**
  String get measurementChaakPattiButton;

  /// No description provided for @collarTypeBan.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get collarTypeBan;

  /// No description provided for @cuffTypeRoundSleeve.
  ///
  /// In en, this message translates to:
  /// **'Round sleeve'**
  String get cuffTypeRoundSleeve;

  /// No description provided for @shalwarStyleSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get shalwarStyleSimple;

  /// No description provided for @pocketTypeSide.
  ///
  /// In en, this message translates to:
  /// **'Side pocket'**
  String get pocketTypeSide;

  /// No description provided for @buttonPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get buttonPlain;

  /// No description provided for @threadSilk.
  ///
  /// In en, this message translates to:
  /// **'Silk'**
  String get threadSilk;

  /// No description provided for @stitchDouble.
  ///
  /// In en, this message translates to:
  /// **'Double stitch'**
  String get stitchDouble;

  /// No description provided for @hemRound.
  ///
  /// In en, this message translates to:
  /// **'Round hem'**
  String get hemRound;

  /// No description provided for @measurementUnitInches.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get measurementUnitInches;

  /// No description provided for @increaseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increaseTooltip;

  /// No description provided for @decreaseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decreaseTooltip;

  /// No description provided for @clearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearTooltip;

  /// No description provided for @measurementRequired.
  ///
  /// In en, this message translates to:
  /// **'Measurement is required'**
  String get measurementRequired;

  /// No description provided for @measurementInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid measurement'**
  String get measurementInvalid;

  /// No description provided for @measurementTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Measurement is too small'**
  String get measurementTooSmall;

  /// No description provided for @measurementTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Measurement is too large'**
  String get measurementTooLarge;

  /// No description provided for @measurementFrontPocketSize.
  ///
  /// In en, this message translates to:
  /// **'Front pocket size'**
  String get measurementFrontPocketSize;

  /// No description provided for @sherwaniCollarCuffSection.
  ///
  /// In en, this message translates to:
  /// **'Sherwani / collar & cuff'**
  String get sherwaniCollarCuffSection;

  /// No description provided for @collarTypeCollar.
  ///
  /// In en, this message translates to:
  /// **'Collar'**
  String get collarTypeCollar;

  /// No description provided for @collarTypeHalfBan.
  ///
  /// In en, this message translates to:
  /// **'Half ban'**
  String get collarTypeHalfBan;

  /// No description provided for @collarTypeDoubleCollar.
  ///
  /// In en, this message translates to:
  /// **'Double collar'**
  String get collarTypeDoubleCollar;

  /// No description provided for @collarTypeFancy.
  ///
  /// In en, this message translates to:
  /// **'Fancy'**
  String get collarTypeFancy;

  /// No description provided for @collarTypeMaghazi.
  ///
  /// In en, this message translates to:
  /// **'Maghazi'**
  String get collarTypeMaghazi;

  /// No description provided for @cuffTypeRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get cuffTypeRounded;

  /// No description provided for @cuffTypeSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cuffTypeSquare;

  /// No description provided for @cuffTypeGolBazo.
  ///
  /// In en, this message translates to:
  /// **'Gol bazo'**
  String get cuffTypeGolBazo;

  /// No description provided for @cuffTypeBanPatti.
  ///
  /// In en, this message translates to:
  /// **'Ban patti'**
  String get cuffTypeBanPatti;

  /// No description provided for @shalwarStyleTrouser.
  ///
  /// In en, this message translates to:
  /// **'Trouser'**
  String get shalwarStyleTrouser;

  /// No description provided for @shalwarStyleKudaywali.
  ///
  /// In en, this message translates to:
  /// **'Kudaywali'**
  String get shalwarStyleKudaywali;

  /// No description provided for @shalwarStyleCapriPajama.
  ///
  /// In en, this message translates to:
  /// **'Capri pajama'**
  String get shalwarStyleCapriPajama;

  /// No description provided for @pocketTypeZip1.
  ///
  /// In en, this message translates to:
  /// **'Zip 1'**
  String get pocketTypeZip1;

  /// No description provided for @pocketTypeZip2.
  ///
  /// In en, this message translates to:
  /// **'Zip 2'**
  String get pocketTypeZip2;

  /// No description provided for @buttonSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get buttonSimple;

  /// No description provided for @buttonPlastic.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get buttonPlastic;

  /// No description provided for @buttonRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get buttonRing;

  /// No description provided for @buttonLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get buttonLoop;

  /// No description provided for @buttonSingleStud.
  ///
  /// In en, this message translates to:
  /// **'Single stud'**
  String get buttonSingleStud;

  /// No description provided for @threadSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get threadSimple;

  /// No description provided for @threadSilky.
  ///
  /// In en, this message translates to:
  /// **'Silky'**
  String get threadSilky;

  /// No description provided for @stitchSingle.
  ///
  /// In en, this message translates to:
  /// **'Single stitch'**
  String get stitchSingle;

  /// No description provided for @stitchTriple.
  ///
  /// In en, this message translates to:
  /// **'Triple stitch'**
  String get stitchTriple;

  /// No description provided for @hemRoundDaman.
  ///
  /// In en, this message translates to:
  /// **'Round daman'**
  String get hemRoundDaman;

  /// No description provided for @hemSquareDaman.
  ///
  /// In en, this message translates to:
  /// **'Square daman'**
  String get hemSquareDaman;

  /// No description provided for @customerSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer saved'**
  String get customerSaved;

  /// No description provided for @customerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Customer updated'**
  String get customerUpdated;

  /// No description provided for @customerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerDeleted;

  /// No description provided for @orderSaved.
  ///
  /// In en, this message translates to:
  /// **'Order saved'**
  String get orderSaved;

  /// No description provided for @orderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order updated'**
  String get orderUpdated;

  /// No description provided for @orderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Order deleted'**
  String get orderDeleted;

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get paymentSaved;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get paymentDeleted;

  /// No description provided for @garmentKameez.
  ///
  /// In en, this message translates to:
  /// **'Kameez'**
  String get garmentKameez;

  /// No description provided for @saveWithoutOrder.
  ///
  /// In en, this message translates to:
  /// **'Save without order'**
  String get saveWithoutOrder;

  /// No description provided for @customerAndOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer and order saved'**
  String get customerAndOrderSaved;

  /// No description provided for @customerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerNameHint;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberHint;

  /// No description provided for @mobileNumberFormatHint.
  ///
  /// In en, this message translates to:
  /// **'03XX-XXXXXXX'**
  String get mobileNumberFormatHint;

  /// No description provided for @noPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone'**
  String get noPhone;

  /// No description provided for @noPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get noPhoneNumber;

  /// No description provided for @lastChangedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last changed'**
  String get lastChangedLabel;

  /// No description provided for @measurementTab.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get measurementTab;

  /// No description provided for @callButton.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callButton;

  /// No description provided for @messageButton.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageButton;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @noMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements recorded yet'**
  String get noMeasurements;

  /// No description provided for @launchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get launchFailed;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the summary'**
  String get shareFailed;

  /// No description provided for @shopProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop profile'**
  String get shopProfileTitle;

  /// No description provided for @profileInformation.
  ///
  /// In en, this message translates to:
  /// **'Profile information'**
  String get profileInformation;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopNameHint;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes all customers, measurements, orders, payments, the shop profile and the saved photo on this phone. It cannot be undone. Type DELETE to confirm.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get deleteConfirmHint;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout?'**
  String get logoutTitle;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'You can sign in again with the same Google account. Local data stays on this phone.'**
  String get logoutMessage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get urdu;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @englishPreview.
  ///
  /// In en, this message translates to:
  /// **'Customers · Orders · Settings'**
  String get englishPreview;

  /// No description provided for @urduPreview.
  ///
  /// In en, this message translates to:
  /// **'گاہک · آرڈرز · ترتیبات'**
  String get urduPreview;

  /// No description provided for @microphoneButton.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get microphoneButton;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listening;

  /// No description provided for @speechFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available'**
  String get speechFailed;

  /// No description provided for @speechPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission was denied. Enable it in your phone settings.'**
  String get speechPermissionDenied;

  /// No description provided for @speechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this device'**
  String get speechUnavailable;

  /// No description provided for @measurementSlipTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement slip'**
  String get measurementSlipTitle;

  /// Caption used when sharing a measurement slip.
  ///
  /// In en, this message translates to:
  /// **'Measurement - {name}'**
  String measurementShareCaption(String name);

  /// No description provided for @settingsShopSection.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get settingsShopSection;

  /// No description provided for @settingsPreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferencesSection;

  /// No description provided for @settingsDataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsDataSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @shopProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, address, photo'**
  String get shopProfileSubtitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @backupLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupLabel;

  /// No description provided for @backupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Available after Google sign-in'**
  String get backupSubtitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutMessage.
  ///
  /// In en, this message translates to:
  /// **'A simple register for customers, measurements and orders.'**
  String get aboutMessage;

  /// App version and build number.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String versionText(String version, String build);

  /// No description provided for @yourShop.
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get yourShop;

  /// No description provided for @logoutRow.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutRow;

  /// No description provided for @logoutPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No account is connected yet. This only closes the local session.'**
  String get logoutPlaceholder;

  /// No description provided for @shopPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop photo'**
  String get shopPhotoTitle;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get photoRemoved;

  /// No description provided for @photoCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get photoCancelled;

  /// No description provided for @photoPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied'**
  String get photoPermissionDenied;

  /// No description provided for @photoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save photo'**
  String get photoSaveFailed;

  /// No description provided for @orderPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos (optional)'**
  String get orderPhotosLabel;

  /// No description provided for @orderPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get orderPhotosTitle;

  /// No description provided for @orderPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Photos help you remember the chosen cloth and design.'**
  String get orderPhotosHint;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @photoLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 3 photos per order.'**
  String get photoLimitReached;

  /// No description provided for @deletePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete photo?'**
  String get deletePhotoTitle;

  /// No description provided for @deletePhotoMessage.
  ///
  /// In en, this message translates to:
  /// **'This photo will be permanently deleted.'**
  String get deletePhotoMessage;

  /// No description provided for @photoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Photo deleted'**
  String get photoDeleted;

  /// No description provided for @noOrderPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get noOrderPhotos;

  /// Number of cloth photos on an order.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String photosCount(int count);

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get viewPhoto;

  /// No description provided for @shopSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save shop profile'**
  String get shopSaveFailed;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Discard them?'**
  String get discardChangesMessage;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChanges;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// Late order date label.
  ///
  /// In en, this message translates to:
  /// **'{count} days late'**
  String dateDaysLate(int count);

  /// Upcoming order date label within a week.
  ///
  /// In en, this message translates to:
  /// **'In {count} days'**
  String dateInDays(int count);

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// Remaining amount shown on an order card.
  ///
  /// In en, this message translates to:
  /// **'Rs {amount} due'**
  String rsDue(String amount);

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @groupOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get groupOverdue;

  /// No description provided for @groupToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get groupToday;

  /// No description provided for @groupTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get groupTomorrow;

  /// No description provided for @groupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get groupThisWeek;

  /// No description provided for @groupLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get groupLater;

  /// No description provided for @groupDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get groupDelivered;

  /// No description provided for @searchOrdersNewHint.
  ///
  /// In en, this message translates to:
  /// **'Search by customer or order no.'**
  String get searchOrdersNewHint;

  /// Orders header summary.
  ///
  /// In en, this message translates to:
  /// **'{count} active · Rs {amount} due'**
  String ordersSummary(int count, String amount);

  /// No description provided for @noMatchingOrders.
  ///
  /// In en, this message translates to:
  /// **'No matching orders'**
  String get noMatchingOrders;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noOrdersLine.
  ///
  /// In en, this message translates to:
  /// **'Add your first order to get started.'**
  String get noOrdersLine;

  /// No description provided for @statusChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get statusChangeTitle;

  /// No description provided for @statusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get statusUpdated;

  /// No description provided for @receivePaymentAndDeliver.
  ///
  /// In en, this message translates to:
  /// **'Receive payment and deliver'**
  String get receivePaymentAndDeliver;

  /// No description provided for @deliverOnly.
  ///
  /// In en, this message translates to:
  /// **'Deliver only'**
  String get deliverOnly;

  /// No description provided for @paidAtDelivery.
  ///
  /// In en, this message translates to:
  /// **'Paid at delivery'**
  String get paidAtDelivery;

  /// No description provided for @deliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryTitle;

  /// No description provided for @paymentAndDeliverySuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment received and order delivered'**
  String get paymentAndDeliverySuccess;

  /// No description provided for @deliveryOnlySuccess.
  ///
  /// In en, this message translates to:
  /// **'Order delivered'**
  String get deliveryOnlySuccess;

  /// No description provided for @deliveryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this order as delivered?'**
  String get deliveryConfirm;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @deliveryDueAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get deliveryDueAmount;

  /// No description provided for @customerNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer number'**
  String get customerNumberLabel;

  /// No description provided for @customerNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Customer number'**
  String get customerNumberHint;

  /// No description provided for @customerNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 999999'**
  String get customerNumberInvalid;

  /// Inline duplicate customer number error.
  ///
  /// In en, this message translates to:
  /// **'Number already used by {name}'**
  String numberAlreadyUsed(String name);

  /// Number of customers in the header.
  ///
  /// In en, this message translates to:
  /// **'{count} customers'**
  String customersCount(int count);

  /// No description provided for @oneCustomer.
  ///
  /// In en, this message translates to:
  /// **'1 customer'**
  String get oneCustomer;

  /// No description provided for @searchCustomersNewHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, number or phone'**
  String get searchCustomersNewHint;

  /// No description provided for @noCustomersLine.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer to get started.'**
  String get noCustomersLine;

  /// No description provided for @addCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomerButton;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @dueShortLabel.
  ///
  /// In en, this message translates to:
  /// **'due'**
  String get dueShortLabel;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// WhatsApp message for a ready order.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name}, your {garment} order #{number} is ready for pickup. {shop}{balance}'**
  String readyMessage(
    String name,
    String number,
    String garment,
    String shop,
    String balance,
  );

  /// WhatsApp payment reminder.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name}, the remaining amount for your order is {amount}. {shop}'**
  String remindMessage(String name, String amount, String shop);

  /// No description provided for @dashboardToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashboardToday;

  /// No description provided for @deliveriesDue.
  ///
  /// In en, this message translates to:
  /// **'deliveries due'**
  String get deliveriesDue;

  /// Hero sub-line with delivered and remaining counts.
  ///
  /// In en, this message translates to:
  /// **'{delivered} delivered · {toGo} to go'**
  String deliveredToGo(int delivered, int toGo);

  /// No description provided for @readyShort.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyShort;

  /// No description provided for @toCollectShort.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollectShort;

  /// No description provided for @nothingDueToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get nothingDueToday;

  /// Shown in the hero when nothing is due today.
  ///
  /// In en, this message translates to:
  /// **'{count} orders in progress'**
  String ordersInProgress(int count);

  /// No description provided for @addFirstOrderLine.
  ///
  /// In en, this message translates to:
  /// **'Add your first order to see your day here'**
  String get addFirstOrderLine;

  /// No description provided for @newOrderAction.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get newOrderAction;

  /// Accessibility label for the hero progress ring.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} delivered today'**
  String progressRingLabel(int done, int total);

  /// No description provided for @next7Days.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get next7Days;

  /// Total pieces bar label.
  ///
  /// In en, this message translates to:
  /// **'{count} pieces'**
  String piecesCount(int count);

  /// Caption under the weekly bars.
  ///
  /// In en, this message translates to:
  /// **'Busiest day: {day}, {pieces} pieces'**
  String busiestDay(String day, int pieces);

  /// No description provided for @noPiecesDue.
  ///
  /// In en, this message translates to:
  /// **'No pieces due in the next 7 days'**
  String get noPiecesDue;

  /// Bottom sheet title for one week day.
  ///
  /// In en, this message translates to:
  /// **'Orders for {day}'**
  String dayOrdersTitle(String day);

  /// No description provided for @noOrdersThisDay.
  ///
  /// In en, this message translates to:
  /// **'No orders due on this day.'**
  String get noOrdersThisDay;

  /// No description provided for @receivePaymentAction.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receivePaymentAction;

  /// No description provided for @findCustomerAction.
  ///
  /// In en, this message translates to:
  /// **'Find customer'**
  String get findCustomerAction;

  /// No description provided for @readyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get readyForPickup;

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoon;

  /// No description provided for @moneyToCollect.
  ///
  /// In en, this message translates to:
  /// **'Money to collect'**
  String get moneyToCollect;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @notifyButton.
  ///
  /// In en, this message translates to:
  /// **'Notify'**
  String get notifyButton;

  /// No description provided for @remindButton.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remindButton;

  /// Ready row subtitle.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {garment} · since {when}'**
  String readySince(int quantity, String garment, String when);

  /// No description provided for @sinceToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get sinceToday;

  /// No description provided for @sinceYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get sinceYesterday;

  /// Relative day count for a ready order.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String sinceDays(int count);

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @collectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collectedLabel;

  /// Today's collected amount in the month card.
  ///
  /// In en, this message translates to:
  /// **'Today: Rs {amount}'**
  String todayCollected(String amount);

  /// No description provided for @nothingToCollect.
  ///
  /// In en, this message translates to:
  /// **'Nothing to collect'**
  String get nothingToCollect;

  /// No description provided for @noPendingBalance.
  ///
  /// In en, this message translates to:
  /// **'No pending balance'**
  String get noPendingBalance;

  /// Customer number line in detail and slip.
  ///
  /// In en, this message translates to:
  /// **'Customer no. {number}'**
  String customerNoPrefix(String number);

  /// No description provided for @shopTiming.
  ///
  /// In en, this message translates to:
  /// **'Shop timing'**
  String get shopTiming;

  /// No description provided for @openingTime.
  ///
  /// In en, this message translates to:
  /// **'Opening time'**
  String get openingTime;

  /// No description provided for @closingTime.
  ///
  /// In en, this message translates to:
  /// **'Closing time'**
  String get closingTime;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get lastBackup;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @notSetUp.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get notSetUp;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// Prefilled WhatsApp message for support.
  ///
  /// In en, this message translates to:
  /// **'Hi, I need help with Darzi Register. Version {version}, Shop: {shop}'**
  String supportMessage(String version, String shop);

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @khata.
  ///
  /// In en, this message translates to:
  /// **'Khata'**
  String get khata;

  /// No description provided for @noDues.
  ///
  /// In en, this message translates to:
  /// **'No dues'**
  String get noDues;

  /// No description provided for @fullBalance.
  ///
  /// In en, this message translates to:
  /// **'Full balance'**
  String get fullBalance;

  /// No description provided for @halfBalance.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get halfBalance;

  /// No description provided for @editPayment.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get editPayment;

  /// No description provided for @notifyReady.
  ///
  /// In en, this message translates to:
  /// **'Notify on WhatsApp'**
  String get notifyReady;

  /// No description provided for @overdueShort.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueShort;

  /// No description provided for @clearedLabel.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get clearedLabel;

  /// No description provided for @noOrdersForCustomer.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersForCustomer;

  /// No description provided for @orderDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get orderDateLabel;

  /// No description provided for @itemsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsCountLabel;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Measurements, orders and payments in one place.'**
  String get splashTagline;

  /// No description provided for @loginInternetNote.
  ///
  /// In en, this message translates to:
  /// **'Internet is needed only the first time.'**
  String get loginInternetNote;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @signInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign in cancelled.'**
  String get signInCancelled;

  /// No description provided for @signInNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please try again.'**
  String get signInNoInternet;

  /// No description provided for @signInNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not enabled for this app yet.'**
  String get signInNotEnabled;

  /// No description provided for @signInConfigMissing.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up correctly. Please contact support.'**
  String get signInConfigMissing;

  /// No description provided for @signInRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get signInRecentLogin;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Please try again.'**
  String get signInFailed;

  /// No description provided for @driveAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Google Drive access was not granted. Backup is unavailable until you allow it.'**
  String get driveAccessDenied;

  /// No description provided for @accountConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'This phone has data from another account'**
  String get accountConflictTitle;

  /// No description provided for @accountConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the account that owns this phone\'s data, or erase the local data and continue with this account. Data from the two accounts is never merged.'**
  String get accountConflictMessage;

  /// No description provided for @eraseLocalData.
  ///
  /// In en, this message translates to:
  /// **'Erase local data and continue'**
  String get eraseLocalData;

  /// No description provided for @restorePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore your data from Google Drive?'**
  String get restorePromptTitle;

  /// No description provided for @restorePromptMessage.
  ///
  /// In en, this message translates to:
  /// **'A backup was found for this account. Restore it now, or start with an empty register.'**
  String get restorePromptMessage;

  /// No description provided for @restoreNow.
  ///
  /// In en, this message translates to:
  /// **'Restore now'**
  String get restoreNow;

  /// No description provided for @startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get startFresh;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring your data...'**
  String get restoring;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored from Google Drive.'**
  String get restoreSuccess;

  /// No description provided for @restoreNoBackup.
  ///
  /// In en, this message translates to:
  /// **'No backup was found on Google Drive.'**
  String get restoreNoBackup;

  /// No description provided for @restoreTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app to restore it.'**
  String get restoreTooNew;

  /// No description provided for @restoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged and cannot be restored.'**
  String get restoreInvalid;

  /// No description provided for @restoreDriveAccess.
  ///
  /// In en, this message translates to:
  /// **'Google Drive access was not granted.'**
  String get restoreDriveAccess;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the backup. Your local data is unchanged.'**
  String get restoreFailed;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your shop'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This information is shown on your shop profile and printed slips.'**
  String get setupSubtitle;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get finishSetup;

  /// No description provided for @logoutPendingBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup pending'**
  String get logoutPendingBackupTitle;

  /// No description provided for @logoutPendingBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes are not backed up yet. Log out anyway?'**
  String get logoutPendingBackupMessage;

  /// No description provided for @logoutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Log out anyway'**
  String get logoutAnyway;

  /// No description provided for @googleAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get googleAccountLabel;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backUpNow;

  /// No description provided for @restoreFromDrive.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive'**
  String get restoreFromDrive;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This replaces the data on this phone with the latest Drive backup. The current data is kept as a safety copy.'**
  String get restoreConfirmMessage;

  /// No description provided for @backupUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get backupUpToDate;

  /// No description provided for @backupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Backing up...'**
  String get backupInProgress;

  /// No description provided for @backupPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get backupPending;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get backupFailed;

  /// No description provided for @backupWaitingForInternet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for internet'**
  String get backupWaitingForInternet;

  /// No description provided for @backupTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get backupTapToRetry;

  /// No description provided for @backupFailureDriveNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Drive API not enabled'**
  String get backupFailureDriveNotEnabled;

  /// No description provided for @backupFailurePermission.
  ///
  /// In en, this message translates to:
  /// **'Permission not granted, please sign in again'**
  String get backupFailurePermission;

  /// No description provided for @backupFailureNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get backupFailureNoInternet;

  /// No description provided for @backupFailureSignInExpired.
  ///
  /// In en, this message translates to:
  /// **'Sign-in expired'**
  String get backupFailureSignInExpired;

  /// No description provided for @backupFirstRun.
  ///
  /// In en, this message translates to:
  /// **'First backup'**
  String get backupFirstRun;

  /// Backup row subtitle with a relative time.
  ///
  /// In en, this message translates to:
  /// **'Last backup {when}'**
  String backupLastBackup(String when);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @backupManualSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup completed.'**
  String get backupManualSuccess;

  /// No description provided for @backupManualFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Please try again.'**
  String get backupManualFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
