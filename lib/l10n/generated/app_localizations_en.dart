// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Darzi Register';

  @override
  String get customersTab => 'Customers';

  @override
  String get addTab => 'Add';

  @override
  String get ordersTab => 'Orders';

  @override
  String get settingsTab => 'Settings';

  @override
  String get customersTitle => 'Customers';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get addCustomerTitle => 'Add Customer';

  @override
  String get editCustomerTitle => 'Edit Customer';

  @override
  String get customerDetailsTitle => 'Customer Details';

  @override
  String get customerBasicInfoSubtitle =>
      'Enter the customer\'s basic information';

  @override
  String get searchCustomersHint => 'Search by name or phone';

  @override
  String get noCustomers => 'No customers yet';

  @override
  String get noSearchResults => 'No matching customers';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get addressLabel => 'Address';

  @override
  String get notesLabel => 'Notes';

  @override
  String get measurementsSection => 'Measurements';

  @override
  String get lengthLabel => 'Length';

  @override
  String get chestLabel => 'Chest';

  @override
  String get waistLabel => 'Waist';

  @override
  String get shoulderLabel => 'Shoulder';

  @override
  String get sleeveLabel => 'Sleeve';

  @override
  String get neckLabel => 'Neck';

  @override
  String get shalwarLengthLabel => 'Shalwar Length';

  @override
  String get bottomOpeningLabel => 'Bottom Opening';

  @override
  String get saveButton => 'Save';

  @override
  String get editButton => 'Edit';

  @override
  String get deleteButton => 'Delete';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteCustomerTitle => 'Delete customer?';

  @override
  String get deleteCustomerMessage =>
      'This customer, their orders and payments will be permanently deleted.';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get ordersKhataSection => 'Orders / Khata';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String get addedOnLabel => 'Added on';

  @override
  String get saveFailed => 'Could not save the customer. Please try again.';

  @override
  String get deleteFailed => 'Could not delete the customer. Please try again.';

  @override
  String get searchOrdersHint => 'Search by customer name';

  @override
  String get filterAll => 'All';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusLabel => 'Status';

  @override
  String get newOrderButton => 'New Order';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get noOrderSearchResults => 'No matching orders found';

  @override
  String garmentQuantity(String garment, String quantity) {
    return '$garment × $quantity';
  }

  @override
  String get deliveryLabel => 'Delivery';

  @override
  String get balanceLabel => 'Balance';

  @override
  String get totalBalanceLabel => 'Total balance';

  @override
  String get orderDetailsTitle => 'Order Details';

  @override
  String get orderInfoSection => 'Order';

  @override
  String get customerLabel => 'Customer';

  @override
  String get garmentTypeLabel => 'Garment type';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get priceLabel => 'Price';

  @override
  String get advanceLabel => 'Advance paid';

  @override
  String get deliveryDateLabel => 'Delivery date';

  @override
  String get paymentsSection => 'Payments';

  @override
  String get noPayments => 'No payments yet';

  @override
  String get addPaymentButton => 'Add Payment';

  @override
  String get paidLabel => 'Paid';

  @override
  String get remainingLabel => 'Remaining';

  @override
  String remainingAmount(String amount) {
    return 'Remaining: Rs $amount';
  }

  @override
  String get paymentAmountLabel => 'Amount';

  @override
  String get paymentDateLabel => 'Date';

  @override
  String get paymentNoteLabel => 'Note';

  @override
  String get newOrderTitle => 'New Order';

  @override
  String get editOrderTitle => 'Edit Order';

  @override
  String get selectCustomerHint => 'Select a customer';

  @override
  String get searchCustomersPickerHint => 'Search customers';

  @override
  String get garmentRequired => 'Select a garment type';

  @override
  String get priceRequired => 'Enter a valid price';

  @override
  String get quantityRequired => 'Enter a valid quantity';

  @override
  String get advanceTooHigh => 'Advance cannot be more than the price';

  @override
  String get amountRequired => 'Enter a valid amount';

  @override
  String get amountTooHigh =>
      'Amount cannot be more than the remaining balance';

  @override
  String get deliveryDateRequired => 'Select a delivery date';

  @override
  String get garmentShalwarKameez => 'Shalwar Kameez';

  @override
  String get garmentWaistcoat => 'Waistcoat';

  @override
  String get garmentPantShirt => 'Pant Shirt';

  @override
  String get garmentCoat => 'Coat';

  @override
  String get garmentOther => 'Other';

  @override
  String get saveOrderFailed => 'Could not save the order. Please try again.';

  @override
  String get deleteOrderTitle => 'Delete order?';

  @override
  String get deleteOrderMessage =>
      'This order and all its payments will be permanently deleted.';

  @override
  String get deleteOrderFailed =>
      'Could not delete the order. Please try again.';

  @override
  String get deletingOrder => 'Deleting order…';

  @override
  String get statusUpdateFailed =>
      'Could not change the status. Please try again.';

  @override
  String get savePaymentFailed =>
      'Could not save the payment. Please try again.';

  @override
  String get deletePaymentTitle => 'Delete payment?';

  @override
  String get deletePaymentMessage =>
      'This payment will be permanently deleted.';

  @override
  String get deletePaymentFailed =>
      'Could not delete the payment. Please try again.';

  @override
  String get noCustomerOrders => 'No orders for this customer yet.';

  @override
  String get noCustomersForOrder => 'No customers found. Add a customer first.';

  @override
  String get dueSoonTooltip => 'Due within 2 days';

  @override
  String get overdueTooltip => 'Overdue';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get stepCustomer => 'Customer';

  @override
  String get stepMeasurement => 'Measurement';

  @override
  String get stepOrder => 'Order';

  @override
  String stepSemanticsCompleted(int step, int total, String label) {
    return 'Step $step of $total, $label, completed';
  }

  @override
  String stepSemanticsCurrent(int step, int total, String label) {
    return 'Step $step of $total, $label, current';
  }

  @override
  String stepSemanticsUpcoming(int step, int total, String label) {
    return 'Step $step of $total, $label, not completed';
  }

  @override
  String get nextButton => 'Next';

  @override
  String get previousButton => 'Previous';

  @override
  String get saveAllButton => 'Save All';

  @override
  String get skipOrderButton => 'Save customer only';

  @override
  String get moreDetailsSection => 'More details';

  @override
  String get phoneRequired => 'Mobile number is required';

  @override
  String get noMobileCheckbox => 'Customer has no mobile number';

  @override
  String get lastModifiedLabel => 'Last modified';

  @override
  String get receivedLabel => 'Received';

  @override
  String get totalAmountLabel => 'Total amount';

  @override
  String get moreInstructionsLabel => 'More instructions';

  @override
  String get orderNumberLabel => 'Order number';

  @override
  String get featuresSection => 'Features';

  @override
  String get addGarmentButton => 'Add garment';

  @override
  String get measurementDateLabel => 'Measurement date';

  @override
  String get garmentQameez => 'Qameez';

  @override
  String get garmentShalwar => 'Shalwar';

  @override
  String get garmentSuit => 'Suit';

  @override
  String get measurementLength => 'Length';

  @override
  String get measurementTeera => 'Shoulder (teera)';

  @override
  String get measurementSleeve => 'Sleeve';

  @override
  String get measurementArmpit => 'Armhole';

  @override
  String get measurementWidth => 'Width';

  @override
  String get measurementChest => 'Chest';

  @override
  String get measurementFrontPocket => 'Front pocket count';

  @override
  String get measurementFrontPocketNote => 'Front pocket note';

  @override
  String get measurementSidePocket => 'Side pocket count';

  @override
  String get measurementChaak => 'Slit (chaak)';

  @override
  String get measurementSherwani => 'Remarks';

  @override
  String get measurementCollarSize => 'Collar size';

  @override
  String get measurementCollarType => 'Collar type';

  @override
  String get measurementCuff => 'Cuff size';

  @override
  String get measurementCuffType => 'Cuff type';

  @override
  String get measurementAdditionalInfo => 'Remarks';

  @override
  String get measurementShalwarStyle => 'Shalwar';

  @override
  String get measurementPocketType => 'Pocket type';

  @override
  String get measurementPancha => 'Ankle / pancha';

  @override
  String get measurementShalwarWidth => 'Shalwar width';

  @override
  String get measurementButton => 'Button';

  @override
  String get measurementThread => 'Thread';

  @override
  String get measurementStitch => 'Stitching';

  @override
  String get measurementHem => 'Daman type';

  @override
  String get measurementDoublePatti => 'Double placket';

  @override
  String get measurementEmbroidery => 'Embroidery';

  @override
  String get measurementChaakPattiButton => 'Chaak placket button';

  @override
  String get collarTypeBan => 'Ban';

  @override
  String get cuffTypeRoundSleeve => 'Round sleeve';

  @override
  String get shalwarStyleSimple => 'Simple';

  @override
  String get pocketTypeSide => 'Side pocket';

  @override
  String get buttonPlain => 'Plain';

  @override
  String get threadSilk => 'Silk';

  @override
  String get stitchDouble => 'Double stitch';

  @override
  String get hemRound => 'Round hem';

  @override
  String get measurementUnitInches => 'in';

  @override
  String get increaseTooltip => 'Increase';

  @override
  String get decreaseTooltip => 'Decrease';

  @override
  String get clearTooltip => 'Clear';

  @override
  String get measurementRequired => 'Measurement is required';

  @override
  String get measurementInvalid => 'Enter a valid measurement';

  @override
  String get measurementTooSmall => 'Measurement is too small';

  @override
  String get measurementTooLarge => 'Measurement is too large';

  @override
  String get measurementFrontPocketSize => 'Front pocket size';

  @override
  String get sherwaniCollarCuffSection => 'Sherwani / collar & cuff';

  @override
  String get collarTypeCollar => 'Collar';

  @override
  String get collarTypeHalfBan => 'Half ban';

  @override
  String get collarTypeDoubleCollar => 'Double collar';

  @override
  String get collarTypeFancy => 'Fancy';

  @override
  String get collarTypeMaghazi => 'Maghazi';

  @override
  String get cuffTypeRounded => 'Rounded';

  @override
  String get cuffTypeSquare => 'Square';

  @override
  String get cuffTypeGolBazo => 'Gol bazo';

  @override
  String get cuffTypeBanPatti => 'Ban patti';

  @override
  String get shalwarStyleTrouser => 'Trouser';

  @override
  String get shalwarStyleKudaywali => 'Kudaywali';

  @override
  String get shalwarStyleCapriPajama => 'Capri pajama';

  @override
  String get pocketTypeZip1 => 'Zip 1';

  @override
  String get pocketTypeZip2 => 'Zip 2';

  @override
  String get buttonSimple => 'Simple';

  @override
  String get buttonPlastic => 'Plastic';

  @override
  String get buttonRing => 'Ring';

  @override
  String get buttonLoop => 'Loop';

  @override
  String get buttonSingleStud => 'Single stud';

  @override
  String get threadSimple => 'Simple';

  @override
  String get threadSilky => 'Silky';

  @override
  String get stitchSingle => 'Single stitch';

  @override
  String get stitchTriple => 'Triple stitch';

  @override
  String get hemRoundDaman => 'Round daman';

  @override
  String get hemSquareDaman => 'Square daman';

  @override
  String get customerSaved => 'Customer saved';

  @override
  String get customerUpdated => 'Customer updated';

  @override
  String get customerDeleted => 'Customer deleted';

  @override
  String get orderSaved => 'Order saved';

  @override
  String get orderUpdated => 'Order updated';

  @override
  String get orderDeleted => 'Order deleted';

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String get paymentDeleted => 'Payment deleted';

  @override
  String get garmentKameez => 'Kameez';

  @override
  String get saveWithoutOrder => 'Save without order';

  @override
  String get customerAndOrderSaved => 'Customer and order saved';

  @override
  String get customerNameHint => 'Customer name';

  @override
  String get mobileNumberHint => 'Mobile number';

  @override
  String get mobileNumberFormatHint => '03XX-XXXXXXX';

  @override
  String get noPhone => 'No phone';

  @override
  String get noPhoneNumber => 'No phone number';

  @override
  String get lastChangedLabel => 'Last changed';

  @override
  String get measurementTab => 'Measurement';

  @override
  String get callButton => 'Call';

  @override
  String get messageButton => 'Message';

  @override
  String get shareButton => 'Share';

  @override
  String get noMeasurements => 'No measurements recorded yet';

  @override
  String get launchFailed => 'Could not open the link';

  @override
  String get shareFailed => 'Could not share the summary';

  @override
  String get shopProfileTitle => 'Shop profile';

  @override
  String get profileInformation => 'Profile information';

  @override
  String get shopNameHint => 'Shop name';

  @override
  String get emailHint => 'Email';

  @override
  String get saved => 'Saved';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountMessage =>
      'This permanently deletes all customers, measurements, orders, payments, the shop profile and the saved photo on this phone. It cannot be undone. Type DELETE to confirm.';

  @override
  String get deleteConfirmHint => 'Type DELETE';

  @override
  String get logout => 'Logout';

  @override
  String get logoutTitle => 'Logout?';

  @override
  String get logoutMessage =>
      'You can sign in again with the same Google account. Local data stays on this phone.';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get englishPreview => 'Customers · Orders · Settings';

  @override
  String get urduPreview => 'گاہک · آرڈرز · ترتیبات';

  @override
  String get microphoneButton => 'Voice input';

  @override
  String get listening => 'Listening…';

  @override
  String get speechFailed => 'Voice input is not available';

  @override
  String get speechPermissionDenied =>
      'Microphone permission was denied. Enable it in your phone settings.';

  @override
  String get speechUnavailable => 'Voice input is not available on this device';

  @override
  String get measurementSlipTitle => 'Measurement slip';

  @override
  String measurementShareCaption(String name) {
    return 'Measurement - $name';
  }

  @override
  String get settingsShopSection => 'Shop';

  @override
  String get settingsPreferencesSection => 'Preferences';

  @override
  String get settingsDataSection => 'Data';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get shopProfileSubtitle => 'Name, address, photo';

  @override
  String get languageLabel => 'Language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get backupLabel => 'Backup';

  @override
  String get backupSubtitle => 'Available after Google sign-in';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutMessage =>
      'A simple register for customers, measurements and orders.';

  @override
  String versionText(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get yourShop => 'Your shop';

  @override
  String get logoutRow => 'Log out';

  @override
  String get logoutPlaceholder =>
      'No account is connected yet. This only closes the local session.';

  @override
  String get shopPhotoTitle => 'Shop photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoRemoved => 'Photo removed';

  @override
  String get photoCancelled => 'Cancelled';

  @override
  String get photoPermissionDenied => 'Camera permission denied';

  @override
  String get photoSaveFailed => 'Could not save photo';

  @override
  String get orderPhotosLabel => 'Photos (optional)';

  @override
  String get orderPhotosTitle => 'Photos';

  @override
  String get orderPhotosHint =>
      'Photos help you remember the chosen cloth and design.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get photoLimitReached => 'You can add up to 3 photos per order.';

  @override
  String get deletePhotoTitle => 'Delete photo?';

  @override
  String get deletePhotoMessage => 'This photo will be permanently deleted.';

  @override
  String get photoDeleted => 'Photo deleted';

  @override
  String get noOrderPhotos => 'No photos yet';

  @override
  String photosCount(int count) {
    return '$count photos';
  }

  @override
  String get closeButton => 'Close';

  @override
  String get viewPhoto => 'View photo';

  @override
  String get shopSaveFailed => 'Could not save shop profile';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'You have unsaved changes. Discard them?';

  @override
  String get discardChanges => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get dateToday => 'Today';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String dateDaysLate(int count) {
    return '$count days late';
  }

  @override
  String dateInDays(int count) {
    return 'In $count days';
  }

  @override
  String get noDate => 'No date';

  @override
  String rsDue(String amount) {
    return 'Rs $amount due';
  }

  @override
  String get paid => 'Paid';

  @override
  String get groupOverdue => 'Overdue';

  @override
  String get groupToday => 'Today';

  @override
  String get groupTomorrow => 'Tomorrow';

  @override
  String get groupThisWeek => 'This week';

  @override
  String get groupLater => 'Later';

  @override
  String get groupDelivered => 'Delivered';

  @override
  String get searchOrdersNewHint => 'Search by customer or order no.';

  @override
  String ordersSummary(int count, String amount) {
    return '$count active · Rs $amount due';
  }

  @override
  String get noMatchingOrders => 'No matching orders';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noOrdersLine => 'Add your first order to get started.';

  @override
  String get statusChangeTitle => 'Change status';

  @override
  String get statusUpdated => 'Status updated';

  @override
  String get receivePaymentAndDeliver => 'Receive payment and deliver';

  @override
  String get deliverOnly => 'Deliver only';

  @override
  String get paidAtDelivery => 'Paid at delivery';

  @override
  String get deliveryTitle => 'Delivery';

  @override
  String get paymentAndDeliverySuccess =>
      'Payment received and order delivered';

  @override
  String get deliveryOnlySuccess => 'Order delivered';

  @override
  String get deliveryConfirm => 'Mark this order as delivered?';

  @override
  String get confirm => 'Confirm';

  @override
  String get deliveryDueAmount => 'Amount due';

  @override
  String get customerNumberLabel => 'Customer number';

  @override
  String get customerNumberHint => 'Customer number';

  @override
  String get customerNumberInvalid => 'Enter a number between 1 and 999999';

  @override
  String numberAlreadyUsed(String name) {
    return 'Number already used by $name';
  }

  @override
  String customersCount(int count) {
    return '$count customers';
  }

  @override
  String get oneCustomer => '1 customer';

  @override
  String get searchCustomersNewHint => 'Search by name, number or phone';

  @override
  String get noCustomersLine => 'Add your first customer to get started.';

  @override
  String get addCustomerButton => 'Add customer';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get dueShortLabel => 'due';

  @override
  String get homeTab => 'Home';

  @override
  String readyMessage(
    String name,
    String number,
    String garment,
    String shop,
    String balance,
  ) {
    return 'Assalam o Alaikum $name, your $garment order #$number is ready for pickup. $shop$balance';
  }

  @override
  String remindMessage(String name, String amount, String shop) {
    return 'Assalam o Alaikum $name, the remaining amount for your order is $amount. $shop';
  }

  @override
  String get dashboardToday => 'Today';

  @override
  String get deliveriesDue => 'deliveries due';

  @override
  String deliveredToGo(int delivered, int toGo) {
    return '$delivered delivered · $toGo to go';
  }

  @override
  String get readyShort => 'Ready';

  @override
  String get toCollectShort => 'To collect';

  @override
  String get nothingDueToday => 'Nothing due today';

  @override
  String ordersInProgress(int count) {
    return '$count orders in progress';
  }

  @override
  String get addFirstOrderLine => 'Add your first order to see your day here';

  @override
  String get newOrderAction => 'New order';

  @override
  String progressRingLabel(int done, int total) {
    return '$done of $total delivered today';
  }

  @override
  String get next7Days => 'Next 7 days';

  @override
  String piecesCount(int count) {
    return '$count pieces';
  }

  @override
  String busiestDay(String day, int pieces) {
    return 'Busiest day: $day, $pieces pieces';
  }

  @override
  String get noPiecesDue => 'No pieces due in the next 7 days';

  @override
  String dayOrdersTitle(String day) {
    return 'Orders for $day';
  }

  @override
  String get noOrdersThisDay => 'No orders due on this day.';

  @override
  String get receivePaymentAction => 'Receive payment';

  @override
  String get findCustomerAction => 'Find customer';

  @override
  String get readyForPickup => 'Ready for pickup';

  @override
  String get dueSoon => 'Due soon';

  @override
  String get moneyToCollect => 'Money to collect';

  @override
  String get seeAll => 'See all';

  @override
  String get notifyButton => 'Notify';

  @override
  String get remindButton => 'Remind';

  @override
  String readySince(int quantity, String garment, String when) {
    return '$quantity × $garment · since $when';
  }

  @override
  String get sinceToday => 'today';

  @override
  String get sinceYesterday => 'yesterday';

  @override
  String sinceDays(int count) {
    return '$count days';
  }

  @override
  String get thisMonth => 'This month';

  @override
  String get collectedLabel => 'Collected';

  @override
  String todayCollected(String amount) {
    return 'Today: Rs $amount';
  }

  @override
  String get nothingToCollect => 'Nothing to collect';

  @override
  String get noPendingBalance => 'No pending balance';

  @override
  String customerNoPrefix(String number) {
    return 'Customer no. $number';
  }

  @override
  String get shopTiming => 'Shop timing';

  @override
  String get openingTime => 'Opening time';

  @override
  String get closingTime => 'Closing time';

  @override
  String get lastBackup => 'Last backup';

  @override
  String get never => 'Never';

  @override
  String get notSetUp => 'Not set up';

  @override
  String get contactSupport => 'Contact support';

  @override
  String supportMessage(String version, String shop) {
    return 'Hi, I need help with Darzi Register. Version $version, Shop: $shop';
  }

  @override
  String get changePhoto => 'Change photo';

  @override
  String get edit => 'Edit';

  @override
  String get appVersion => 'App version';

  @override
  String get khata => 'Khata';

  @override
  String get noDues => 'No dues';

  @override
  String get fullBalance => 'Full balance';

  @override
  String get halfBalance => 'Half';

  @override
  String get editPayment => 'Edit payment';

  @override
  String get notifyReady => 'Notify on WhatsApp';

  @override
  String get overdueShort => 'Overdue';

  @override
  String get clearedLabel => 'Cleared';

  @override
  String get noOrdersForCustomer => 'No orders yet';

  @override
  String get orderDateLabel => 'Order date';

  @override
  String get itemsCountLabel => 'Items';

  @override
  String get splashTagline => 'Measurements, orders and payments in one place.';

  @override
  String get loginInternetNote => 'Internet is needed only the first time.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get signInCancelled => 'Sign in cancelled.';

  @override
  String get signInNoInternet => 'No internet connection. Please try again.';

  @override
  String get signInNotEnabled =>
      'Google sign-in is not enabled for this app yet.';

  @override
  String get signInConfigMissing =>
      'Google sign-in is not set up correctly. Please contact support.';

  @override
  String get signInRecentLogin => 'Please sign in again to continue.';

  @override
  String get signInFailed => 'Could not sign in. Please try again.';

  @override
  String get driveAccessDenied =>
      'Google Drive access was not granted. Backup is unavailable until you allow it.';

  @override
  String get accountConflictTitle => 'This phone has data from another account';

  @override
  String get accountConflictMessage =>
      'Sign in with the account that owns this phone\'s data, or erase the local data and continue with this account. Data from the two accounts is never merged.';

  @override
  String get eraseLocalData => 'Erase local data and continue';

  @override
  String get restorePromptTitle => 'Restore your data from Google Drive?';

  @override
  String get restorePromptMessage =>
      'A backup was found for this account. Restore it now, or start with an empty register.';

  @override
  String get restoreNow => 'Restore now';

  @override
  String get startFresh => 'Start fresh';

  @override
  String get restoring => 'Restoring your data...';

  @override
  String get restoreSuccess => 'Data restored from Google Drive.';

  @override
  String get restoreNoBackup => 'No backup was found on Google Drive.';

  @override
  String get restoreTooNew =>
      'This backup was made by a newer version of the app. Update the app to restore it.';

  @override
  String get restoreInvalid =>
      'The backup file is damaged and cannot be restored.';

  @override
  String get restoreDriveAccess => 'Google Drive access was not granted.';

  @override
  String get restoreFailed =>
      'Could not restore the backup. Your local data is unchanged.';

  @override
  String get setupTitle => 'Set up your shop';

  @override
  String get setupSubtitle =>
      'This information is shown on your shop profile and printed slips.';

  @override
  String get finishSetup => 'Finish setup';

  @override
  String get logoutPendingBackupTitle => 'Backup pending';

  @override
  String get logoutPendingBackupMessage =>
      'Your latest changes are not backed up yet. Log out anyway?';

  @override
  String get logoutAnyway => 'Log out anyway';

  @override
  String get googleAccountLabel => 'Google account';

  @override
  String get notConnected => 'Not connected';

  @override
  String get backUpNow => 'Back up now';

  @override
  String get restoreFromDrive => 'Restore from Google Drive';

  @override
  String get restoreConfirmTitle => 'Restore from Google Drive?';

  @override
  String get restoreConfirmMessage =>
      'This replaces the data on this phone with the latest Drive backup. The current data is kept as a safety copy.';

  @override
  String get backupUpToDate => 'Up to date';

  @override
  String get backupInProgress => 'Backing up...';

  @override
  String get backupPending => 'Pending';

  @override
  String get backupFailed => 'Failed';

  @override
  String get backupWaitingForInternet => 'Waiting for internet';

  @override
  String get backupTapToRetry => 'Tap to retry';

  @override
  String get backupFailureDriveNotEnabled => 'Drive API not enabled';

  @override
  String get backupFailurePermission =>
      'Permission not granted, please sign in again';

  @override
  String get backupFailureNoInternet => 'No internet';

  @override
  String get backupFailureSignInExpired => 'Sign-in expired';

  @override
  String get backupFirstRun => 'First backup';

  @override
  String backupLastBackup(String when) {
    return 'Last backup $when';
  }

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get backupManualSuccess => 'Backup completed.';

  @override
  String get backupManualFailed => 'Backup failed. Please try again.';
}
