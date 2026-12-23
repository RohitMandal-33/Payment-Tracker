// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Business Payment Register';

  @override
  String get appShortTitle => 'Payment Register';

  @override
  String get navHome => 'Home';

  @override
  String get navPeople => 'People';

  @override
  String get navHistory => 'History';

  @override
  String get navReports => 'Reports';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get restore => 'Restore';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get undo => 'Undo';

  @override
  String get all => 'All';

  @override
  String get change => 'Change';

  @override
  String get seeAll => 'See all';

  @override
  String get continueLabel => 'Continue';

  @override
  String get notNow => 'Not now';

  @override
  String get optional => 'Optional';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get currencySymbol => 'Rs.';

  @override
  String get categoryDriver => 'Driver';

  @override
  String get categoryLabour => 'Labour';

  @override
  String get categoryClient => 'Client';

  @override
  String get categoryEmployee => 'Employee';

  @override
  String get categoryDrivers => 'Drivers';

  @override
  String get categoryLabourers => 'Labourers';

  @override
  String get categoryClients => 'Clients';

  @override
  String get categoryEmployees => 'Employees';

  @override
  String get allCategories => 'All categories';

  @override
  String get typeAdvance => 'Advance';

  @override
  String get typeNormal => 'Normal';

  @override
  String get typeAdvanceCaps => 'ADVANCE';

  @override
  String get typeNormalCaps => 'NORMAL';

  @override
  String get allTypes => 'All types';

  @override
  String get todaysOutgoing => 'Today\'s total outgoing';

  @override
  String get personPayments => 'Payments to people';

  @override
  String get businessExpenses => 'Business expenses';

  @override
  String get totalOutgoing => 'Total business outgoing';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
      zero: 'No transactions',
    );
    return '$_temp0';
  }

  @override
  String paymentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
      zero: 'No payments',
    );
    return '$_temp0';
  }

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'No expenses',
    );
    return '$_temp0';
  }

  @override
  String get addPayment => 'Add Payment';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get addPerson => 'Add Person';

  @override
  String get viewPeople => 'People';

  @override
  String get viewHistory => 'History';

  @override
  String get recentPayments => 'Recent payments';

  @override
  String get recentExpenses => 'Recent expenses';

  @override
  String get paymentsByCategory => 'Payments by category';

  @override
  String get noPaymentsToday => 'No payments recorded today yet.';

  @override
  String get backupNever => 'Your records have not been backed up yet.';

  @override
  String backupPendingShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are not backed up',
      one: '1 change is not backed up',
    );
    return '$_temp0';
  }

  @override
  String get backupFailedShort => 'The last backup did not succeed.';

  @override
  String get backupNow => 'Back up now';

  @override
  String get peopleTitle => 'People';

  @override
  String get searchPeople => 'Search by name or phone';

  @override
  String get showArchived => 'Show archived';

  @override
  String get archivedPeople => 'Archived people';

  @override
  String get noPeopleYet => 'No people added yet';

  @override
  String get noPeopleHint =>
      'Add the drivers, labourers, clients and employees you pay.';

  @override
  String get noResults => 'Nothing matches your search.';

  @override
  String get noArchivedPeople => 'No archived people.';

  @override
  String get totalPaid => 'Total paid';

  @override
  String lastPaid(String date) {
    return 'Last paid $date';
  }

  @override
  String get neverPaid => 'No payments yet';

  @override
  String get newPerson => 'New Person';

  @override
  String get editPerson => 'Edit Person';

  @override
  String get fullName => 'Full name';

  @override
  String get category => 'Category';

  @override
  String get phone => 'Phone number';

  @override
  String get address => 'Address';

  @override
  String get notes => 'Notes / description';

  @override
  String get savePerson => 'Save Person';

  @override
  String get nameRequiredError => 'Please enter a name.';

  @override
  String get sameNameTitle => 'Same name already exists';

  @override
  String sameNameWarning(String name) {
    return 'Someone named $name is already in your list. Save this as a different person?';
  }

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String personSaved(String name) {
    return '$name saved';
  }

  @override
  String get totalAdvance => 'Advance';

  @override
  String get totalNormal => 'Normal';

  @override
  String get transactions => 'Transactions';

  @override
  String get archivedBanner =>
      'This person is archived. They are hidden from lists, but every record is kept.';

  @override
  String get filterAllTime => 'All time';

  @override
  String get filterToday => 'Today';

  @override
  String get filterYesterday => 'Yesterday';

  @override
  String get filterLast7 => 'Last 7 days';

  @override
  String get filterThisWeek => 'This week';

  @override
  String get filterThisMonth => 'This month';

  @override
  String get filterCustom => 'Custom dates';

  @override
  String filteredTotal(String amount) {
    return 'Total for this period: $amount';
  }

  @override
  String get noPaymentsInPeriod => 'No payments in this period.';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportExcel => 'Export Excel';

  @override
  String get archivePerson => 'Archive person';

  @override
  String get unarchivePerson => 'Move back to active';

  @override
  String get deletePerson => 'Delete person';

  @override
  String personArchived(String name) {
    return '$name archived';
  }

  @override
  String personUnarchived(String name) {
    return '$name is active again';
  }

  @override
  String deletePersonTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deletePersonHasPayments(String name, int count, String amount) {
    return '$name has $count payments totalling $amount. Deleting removes the person and these payments from all totals and reports.\n\nArchiving is safer: it hides the person but keeps every record counted.';
  }

  @override
  String deletePersonNoPayments(String name) {
    return '$name has no payments. They will be moved to Deleted records.';
  }

  @override
  String get archiveInstead => 'Archive instead (recommended)';

  @override
  String get deleteWithPayments => 'Delete person and payments';

  @override
  String typeNameToConfirm(String name) {
    return 'To confirm, type the name: $name';
  }

  @override
  String personDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get restoreHint =>
      'You can restore it from Settings › Deleted records.';

  @override
  String get newPayment => 'New Payment';

  @override
  String get editPayment => 'Edit Payment';

  @override
  String get selectPerson => 'Paid to';

  @override
  String get tapToChoosePerson => 'Tap to choose who you paid';

  @override
  String get amount => 'Amount';

  @override
  String get invalidAmountError => 'Enter an amount greater than 0.';

  @override
  String get paymentType => 'Payment type';

  @override
  String get purpose => 'Purpose';

  @override
  String get purposeHint => 'What was this payment for?';

  @override
  String get purposeRequiredError => 'Please enter what this payment was for.';

  @override
  String get remarks => 'Remarks';

  @override
  String get remarksHint => 'Optional, e.g. Paid in cash';

  @override
  String get date => 'Date';

  @override
  String get savePayment => 'Save Payment';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String paymentSaved(String amount, String name) {
    return 'Saved: $amount to $name';
  }

  @override
  String get paymentUpdated => 'Payment updated';

  @override
  String get duplicateTitle => 'Possible duplicate';

  @override
  String duplicatePaymentWarning(String amount, String name) {
    return 'A payment of $amount to $name was saved a moment ago. Save another one?';
  }

  @override
  String get saveAgain => 'Save again';

  @override
  String get choosePersonFirst => 'Please choose who you paid.';

  @override
  String get purposeDailyWages => 'Daily wages';

  @override
  String get purposeSalary => 'Salary';

  @override
  String get purposeTravel => 'Travel expenses';

  @override
  String get purposeFuel => 'Diesel / Fuel';

  @override
  String get purposeFood => 'Food expenses';

  @override
  String get purposeLoading => 'Loading / Unloading';

  @override
  String get purposeTransport => 'Transport expenses';

  @override
  String get purposeMaterial => 'Material purchase';

  @override
  String get purposeAdvance => 'Advance payment';

  @override
  String get purposeOther => 'Other';

  @override
  String get choosePerson => 'Who did you pay?';

  @override
  String get recentPeople => 'Recent';

  @override
  String get allPeople => 'Everyone';

  @override
  String get addNewPerson => 'Add new person';

  @override
  String get paymentDetails => 'Payment details';

  @override
  String get paidTo => 'Paid to';

  @override
  String get time => 'Time';

  @override
  String get recordedAt => 'Recorded';

  @override
  String get lastEdited => 'Last edited';

  @override
  String get backupStatus => 'Backup';

  @override
  String get backedUp => 'Backed up';

  @override
  String get notBackedUp => 'Waiting for backup';

  @override
  String get deletePaymentTitle => 'Delete this payment?';

  @override
  String get deletePaymentMessage =>
      'It will be removed from all totals and reports. You can restore it from Settings › Deleted records.';

  @override
  String get paymentDeleted => 'Payment deleted';

  @override
  String get recordNotFound => 'This record no longer exists.';

  @override
  String get historyTitle => 'History';

  @override
  String get tabPayments => 'Payments';

  @override
  String get tabExpenses => 'Expenses';

  @override
  String get searchPayments => 'Search name, purpose or remarks';

  @override
  String get searchExpenses => 'Search description, shop or remarks';

  @override
  String get filterDate => 'Date';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterType => 'Type';

  @override
  String get filterPerson => 'Person';

  @override
  String get filterVendor => 'Shop';

  @override
  String get everyone => 'Everyone';

  @override
  String get allVendors => 'All shops';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noPaymentsFound => 'No payments found';

  @override
  String get noExpensesFound => 'No expenses found';

  @override
  String get export => 'Export';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get periodDay => 'Daily';

  @override
  String get periodWeek => 'Weekly';

  @override
  String get periodMonth => 'Monthly';

  @override
  String get advanceVsNormal => 'Advance vs normal';

  @override
  String get byCategory => 'By category';

  @override
  String get dailyBreakdown => 'Daily breakdown';

  @override
  String get highestPaymentDays => 'Highest payment days';

  @override
  String get noDataForPeriod => 'Nothing recorded in this period.';

  @override
  String get personReport => 'Report for one person';

  @override
  String weekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get newExpense => 'New Expense';

  @override
  String get editExpense => 'Edit Expense';

  @override
  String get expenseCategory => 'Category';

  @override
  String get chooseCategoryFirst => 'Please choose a category.';

  @override
  String get description => 'Description';

  @override
  String get descriptionHint => 'What was bought or paid for?';

  @override
  String get descriptionRequiredError => 'Please describe the expense.';

  @override
  String get vendor => 'Shop / vendor';

  @override
  String get saveExpense => 'Save Expense';

  @override
  String expenseSaved(String amount, String category) {
    return 'Saved: $amount for $category';
  }

  @override
  String get expenseUpdated => 'Expense updated';

  @override
  String duplicateExpenseWarning(String amount, String category) {
    return 'An expense of $amount for $category was saved a moment ago. Save another one?';
  }

  @override
  String get expenseDetails => 'Expense details';

  @override
  String get deleteExpenseTitle => 'Delete this expense?';

  @override
  String get deleteExpenseMessage =>
      'It will be removed from all totals and reports. You can restore it from Settings › Deleted records.';

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String get manageCategories => 'Manage';

  @override
  String get expenseCatFuel => 'Fuel (Petrol / Diesel)';

  @override
  String get expenseCatPackaging => 'Sacks and Packaging';

  @override
  String get expenseCatFood => 'Food and Refreshments';

  @override
  String get expenseCatTransport => 'Transport';

  @override
  String get expenseCatVehicle => 'Vehicle Maintenance';

  @override
  String get expenseCatMaterials => 'Business Materials';

  @override
  String get expenseCatOther => 'Other';

  @override
  String get suggestPetrol => 'Petrol';

  @override
  String get suggestDiesel => 'Diesel';

  @override
  String get suggestSacks => 'Sacks';

  @override
  String get suggestPlasticBags => 'Plastic bags';

  @override
  String get suggestRope => 'Rope / twine';

  @override
  String get suggestTea => 'Tea and snacks';

  @override
  String get suggestLunch => 'Lunch';

  @override
  String get suggestWater => 'Drinking water';

  @override
  String get suggestTruckRent => 'Truck rent';

  @override
  String get suggestTractorRent => 'Tractor rent';

  @override
  String get suggestBusFare => 'Bus fare';

  @override
  String get suggestTyre => 'Tyre repair';

  @override
  String get suggestEngineOil => 'Engine oil';

  @override
  String get suggestServicing => 'Servicing';

  @override
  String get suggestTools => 'Tools';

  @override
  String get suggestStationery => 'Stationery';

  @override
  String get expenseCategoriesTitle => 'Expense categories';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryName => 'Category name';

  @override
  String get icon => 'Icon';

  @override
  String get builtIn => 'Built-in';

  @override
  String get hidden => 'Hidden';

  @override
  String get hideCategory => 'Hide';

  @override
  String get showCategory => 'Show';

  @override
  String get categoryInUseMessage =>
      'This category has expenses, so it cannot be deleted. You can hide it instead; its history stays in reports.';

  @override
  String get deleteCategoryTitle => 'Delete this category?';

  @override
  String get categoryHiddenNote =>
      'Hidden categories are not offered when adding expenses.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get reminderSection => 'Evening reminder';

  @override
  String get dailyReminder => 'Daily payment summary';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderDescription =>
      'Get today\'s totals every evening, even without internet.';

  @override
  String get notificationsBlocked =>
      'Notifications are turned off for this app. Tap to allow them.';

  @override
  String get sendTestReminder => 'Show today\'s summary now';

  @override
  String get securitySection => 'Security';

  @override
  String get appPin => 'App PIN';

  @override
  String get appPinOn => 'On: PIN needed to open the app';

  @override
  String get appPinOff => 'Off';

  @override
  String get setPin => 'Set PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get removePin => 'Remove PIN';

  @override
  String get fingerprintUnlock => 'Unlock with fingerprint';

  @override
  String get fingerprintNeedsPin => 'Set a PIN first.';

  @override
  String get fingerprintUnavailable =>
      'Fingerprint is not set up on this phone.';

  @override
  String get backupSection => 'Backup & restore';

  @override
  String get dataSection => 'Records';

  @override
  String get deletedRecords => 'Deleted records';

  @override
  String get about => 'About';

  @override
  String get aboutText =>
      'All records are stored on this phone and work without internet. Back up regularly so nothing is lost if the phone is lost or damaged.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get createPin => 'Create a 4-digit PIN';

  @override
  String get confirmPin => 'Enter the same PIN again';

  @override
  String get currentPin => 'Enter your current PIN';

  @override
  String get pinMismatch => 'The PINs did not match. Try again.';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String tooManyAttempts(int seconds) {
    return 'Too many attempts. Try again in $seconds seconds.';
  }

  @override
  String get useFingerprint => 'Use fingerprint';

  @override
  String get pinSet => 'PIN set';

  @override
  String get pinRemoved => 'PIN removed';

  @override
  String get unlockReason => 'Unlock Business Payment Register';

  @override
  String get forgotPinHint =>
      'Forgot your PIN? Unlock with fingerprint if it is turned on. Otherwise the app must be reinstalled and restored from a backup.';

  @override
  String get backupTitle => 'Backup & restore';

  @override
  String get backupAllSafe => 'All records are backed up';

  @override
  String lastBackupAt(String when) {
    return 'Last backup: $when';
  }

  @override
  String get neverBackedUp => 'Not backed up to the cloud yet';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting for backup',
      one: '1 change waiting for backup',
    );
    return '$_temp0';
  }

  @override
  String lastBackupFailed(String reason) {
    return 'Last backup failed: $reason';
  }

  @override
  String get errorOffline => 'no internet connection';

  @override
  String get errorSignedOut => 'please sign in again';

  @override
  String get errorServer => 'the cloud server refused the request';

  @override
  String get errorIntegrity => 'some cloud data failed the safety check';

  @override
  String get errorUnknown => 'unexpected error';

  @override
  String get cloudBackup => 'Cloud backup';

  @override
  String get cloudNotConfigured =>
      'Cloud backup is not set up in this build of the app. Use a backup file below to keep a safe copy.';

  @override
  String get signInToBackup =>
      'Sign in to back up your records to the cloud. Sign in with the same account on a new phone to restore them.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get passwordTooShort => 'Password must be at least 8 characters.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get accountCreated =>
      'Account created. If asked, confirm your email, then sign in.';

  @override
  String signInFailed(String reason) {
    return 'Could not sign in: $reason';
  }

  @override
  String get autoBackup => 'Automatic backup';

  @override
  String get autoBackupDescription =>
      'Back up automatically whenever there is internet.';

  @override
  String get restoreFromCloud => 'Restore from cloud';

  @override
  String get restoreFromCloudMessage =>
      'Records from your cloud backup will be added to this phone. For each record the newest copy is kept, so newer data on this phone is never replaced.';

  @override
  String get backupSucceeded => 'Backup complete';

  @override
  String restoreSucceeded(int count) {
    return 'Restore complete: $count records added or updated';
  }

  @override
  String get backingUp => 'Backing up…';

  @override
  String get localBackup => 'Backup file';

  @override
  String get localBackupDescription =>
      'Save a complete copy of all records as a file. Keep it on Google Drive, a computer or a pen drive.';

  @override
  String get saveBackupFile => 'Save backup file';

  @override
  String get shareBackupFile => 'Share backup file';

  @override
  String get restoreFromFile => 'Restore from file';

  @override
  String get backupFileSaved => 'Backup file saved';

  @override
  String lastFileBackup(String when) {
    return 'Last backup file: $when';
  }

  @override
  String get restoreFileTitle => 'Restore this backup?';

  @override
  String restoreFileSummary(
    String date,
    int people,
    int payments,
    int expenses,
  ) {
    return 'Backup from $date\n$people people · $payments payments · $expenses expenses\n\nRecords are merged: for each record the newest copy is kept. Nothing on this phone is deleted.';
  }

  @override
  String get backupErrorNotABackup =>
      'This file is not a Payment Register backup.';

  @override
  String get backupErrorNewerVersion =>
      'This backup was made by a newer version of the app. Please update the app first.';

  @override
  String get backupErrorChecksum =>
      'This backup file is damaged or was changed. It cannot be restored safely.';

  @override
  String get backupErrorInvalid =>
      'This backup file contains invalid records. Nothing was restored.';

  @override
  String get restoreErrorIntegrity =>
      'This backup refers to records that are missing. Nothing was restored.';

  @override
  String get deletedRecordsTitle => 'Deleted records';

  @override
  String get deletedRecordsHint =>
      'Deleted items are kept here so they can be restored. They are not counted in any total.';

  @override
  String get nothingDeleted => 'Nothing has been deleted.';

  @override
  String deletedOn(String date) {
    return 'Deleted $date';
  }

  @override
  String get restored => 'Restored';

  @override
  String get restorePersonFirst =>
      'This person is deleted. Restore the person first (People tab here).';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get remindersIntroTitle => 'Evening summary';

  @override
  String get remindersIntroBody =>
      'Every evening at 8:00 PM you will get a summary of the day\'s payments and expenses, so nothing is missed.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get getStarted => 'Get started';

  @override
  String get reminderTitle => 'Today\'s Payment Summary';

  @override
  String get reminderChannelName => 'Daily summary';

  @override
  String get reminderChannelDescription =>
      'Evening summary of payments and expenses';

  @override
  String reminderTotalOutgoing(String amount) {
    return 'Total outgoing: $amount';
  }

  @override
  String reminderPayments(String amount) {
    return 'Payments to people: $amount';
  }

  @override
  String reminderExpenses(String amount) {
    return 'Business expenses: $amount';
  }

  @override
  String reminderRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions recorded.',
      one: '1 transaction recorded.',
    );
    return '$_temp0';
  }

  @override
  String get reminderEmpty =>
      'No payments or expenses recorded today. Please check that all of today\'s payments have been entered.';

  @override
  String get preparingFile => 'Preparing file…';

  @override
  String get exportFailed => 'Could not create the file. Please try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorPersonDeleted =>
      'This person was deleted. Restore them first.';

  @override
  String get errorCategoryMissing => 'This category is no longer available.';

  @override
  String get navSales => 'Sales';

  @override
  String get salesTitle => 'Sales';

  @override
  String get tabSales => 'Sales';

  @override
  String get tabCustomers => 'Customers';

  @override
  String get tabCheques => 'Cheques';

  @override
  String get add => 'Add';

  @override
  String get archived => 'Archived';

  @override
  String get status => 'Status';

  @override
  String get method => 'Method';

  @override
  String get customer => 'Customer';

  @override
  String get product => 'Product';

  @override
  String get quantity => 'Quantity';

  @override
  String get rate => 'Rate';

  @override
  String get unit => 'Unit';

  @override
  String get notYet => 'Not yet';

  @override
  String get noMatches => 'Nothing matches.';

  @override
  String get productsTitle => 'Products';

  @override
  String get productsHelp =>
      'The products you sell. Archive a product to hide it from new sales; old sales keep it.';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productName => 'Product name';

  @override
  String productSaved(String name) {
    return '$name saved';
  }

  @override
  String productArchived(String name) {
    return '$name archived';
  }

  @override
  String productActiveAgain(String name) {
    return '$name is active again';
  }

  @override
  String get archiveProduct => 'Archive product';

  @override
  String get unarchiveProduct => 'Make active again';

  @override
  String defaultUnitIs(String unit) {
    return 'Default unit: $unit';
  }

  @override
  String get manageProducts => 'Manage';

  @override
  String get chooseProduct => 'Choose product';

  @override
  String get productPaddy => 'Paddy';

  @override
  String get productMaize => 'Maize';

  @override
  String get productJute => 'Jute';

  @override
  String get productWheat => 'Wheat';

  @override
  String get productRice => 'Rice';

  @override
  String get unitKg => 'KG';

  @override
  String get unitQuintal => 'Quintal';

  @override
  String get unitMetricTon => 'Metric Ton';

  @override
  String get unitSack => 'Sack';

  @override
  String get chooseUnit => 'Choose unit';

  @override
  String get otherUnit => 'Other unit';

  @override
  String get otherUnitHint => 'e.g. Bundle, Drum';

  @override
  String get useUnit => 'Use';

  @override
  String get noUnitConversion =>
      'Quantities are never converted between units. Each unit is kept exactly as you enter it.';

  @override
  String get productReport => 'Product report';

  @override
  String get addCustomer => 'Add Customer';

  @override
  String get addNewCustomer => 'New customer';

  @override
  String get newCustomer => 'New Customer';

  @override
  String get editCustomer => 'Edit Customer';

  @override
  String get customerName => 'Customer / business name';

  @override
  String get contactPerson => 'Contact person';

  @override
  String get saveCustomer => 'Save Customer';

  @override
  String customerSaved(String name) {
    return '$name saved';
  }

  @override
  String get customerUpdated => 'Customer updated';

  @override
  String get chooseCustomer => 'Choose customer';

  @override
  String get chooseCustomerFirst => 'Please choose a customer.';

  @override
  String get tapToChooseCustomer => 'Tap to choose a customer';

  @override
  String get searchCustomers => 'Search by name, contact or phone';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get noCustomersYetHelp => 'Add the people and businesses you sell to.';

  @override
  String customersOweTotal(String amount) {
    return 'Customers still owe you $amount';
  }

  @override
  String get customersOweShort => 'Customers still owe';

  @override
  String customerSince(String date) {
    return 'Customer since $date';
  }

  @override
  String customerArchived(String name) {
    return '$name archived';
  }

  @override
  String customerActiveAgain(String name) {
    return '$name is active again';
  }

  @override
  String customerDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get customerArchivedBanner =>
      'This customer is archived. No new sales can be added, but every record is kept.';

  @override
  String get archiveCustomer => 'Archive customer';

  @override
  String get unarchiveCustomer => 'Move back to active';

  @override
  String get deleteCustomer => 'Delete customer';

  @override
  String deleteCustomerTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteCustomerMessage =>
      'This customer has no sales or payments. It can be restored from Deleted records.';

  @override
  String get cannotDeleteCustomerTitle => 'This customer cannot be deleted';

  @override
  String cannotDeleteCustomerMessage(String name) {
    return '$name has sales or payments, so they cannot be deleted. Archive them instead: they disappear from lists but every record is kept.';
  }

  @override
  String get customerLedger => 'Customer ledger';

  @override
  String get customerCredit => 'Customer credit';

  @override
  String get totalSales => 'Total sales';

  @override
  String get productsBought => 'Products bought';

  @override
  String get salesHistory => 'Sales history';

  @override
  String get paymentsReceivedHistory => 'Payments received';

  @override
  String get noIncomingYet => 'No payments received yet.';

  @override
  String get recordSale => 'Record Product Sale';

  @override
  String get newSale => 'New Sale';

  @override
  String get editSale => 'Edit Sale';

  @override
  String get saleDetails => 'Sale';

  @override
  String get productsSold => 'Products sold';

  @override
  String get addAnotherProduct => 'Add another product';

  @override
  String get removeLine => 'Remove this product';

  @override
  String ratePerUnit(String unit) {
    return 'Rate per $unit';
  }

  @override
  String get lineTotal => 'Line total';

  @override
  String get grandTotal => 'Grand total';

  @override
  String get invalidQuantityError => 'Enter a quantity.';

  @override
  String get saveSale => 'Save Sale';

  @override
  String saleSaved(String total) {
    return 'Sale of $total saved';
  }

  @override
  String get saleUpdated => 'Sale updated';

  @override
  String get saleSavedTitle => 'Sale saved';

  @override
  String recordPaymentNowQuestion(String total) {
    return 'The sale of $total is saved. Do you want to record a payment or cheque for it now?';
  }

  @override
  String get recordPaymentOrCheque => 'Record payment / cheque';

  @override
  String get saleTotal => 'Sale total';

  @override
  String saleOf(String amount) {
    return 'Sale of $amount';
  }

  @override
  String get customerLockedNote =>
      'The customer cannot be changed because payments are recorded for this sale.';

  @override
  String get deleteSale => 'Delete sale';

  @override
  String get deleteSaleTitle => 'Delete this sale?';

  @override
  String deleteSaleMessage(String name, String amount) {
    return 'Delete the sale of $amount to $name? It can be restored from Deleted records.';
  }

  @override
  String get saleDeleted => 'Sale deleted';

  @override
  String get searchSales => 'Search customer, product or remarks';

  @override
  String get noSalesYet => 'No sales yet';

  @override
  String get noSalesYetHelp => 'Tap \"Add\" to record the first sale.';

  @override
  String get noSalesInPeriod => 'No sales in this period.';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
      zero: 'No sales',
    );
    return '$_temp0';
  }

  @override
  String get fullyPaid => 'Fully paid';

  @override
  String owedAmount(String amount) {
    return 'Owed $amount';
  }

  @override
  String chequeWaitingAmount(String amount) {
    return 'Cheque waiting: $amount';
  }

  @override
  String get paymentsForThisSale => 'Payments for this sale';

  @override
  String get noPaymentsForSale => 'No payment recorded for this sale yet.';

  @override
  String get paidConfirmed => 'Paid (confirmed)';

  @override
  String get pendingCheques => 'Pending cheques';

  @override
  String get stillOwed => 'Still owed';

  @override
  String get pendingNotMoneyNote =>
      'Pending cheques are not money yet and do not reduce the amount still owed.';

  @override
  String get recordIncomingPayment => 'Record Payment Received';

  @override
  String get newIncomingPayment => 'Payment Received';

  @override
  String get incomingPaymentTitle => 'Payment received';

  @override
  String get howPaid => 'How did they pay?';

  @override
  String get methodCheque => 'Cheque';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodBankTransfer => 'Bank transfer';

  @override
  String get methodOther => 'Other';

  @override
  String get paymentDate => 'Payment date';

  @override
  String get saveIncomingPayment => 'Save payment';

  @override
  String get saveCheque => 'Save cheque';

  @override
  String incomingSaved(String amount, String name) {
    return '$amount received from $name';
  }

  @override
  String chequeSaved(String amount, String name) {
    return 'Cheque for $amount from $name saved. It is not counted as money until it clears.';
  }

  @override
  String get whatDoesThisSettle => 'What does this settle?';

  @override
  String get allocationHelp =>
      'Type how much of this payment goes to each sale.';

  @override
  String get fillAutomatically => 'Fill automatically';

  @override
  String get noOpenSales =>
      'This customer has no unpaid sales. The payment can only be kept as customer credit.';

  @override
  String canTakeUpTo(String amount) {
    return 'Can take up to $amount';
  }

  @override
  String get tooMuch => 'Too much';

  @override
  String allocatedOfTotal(String allocated, String total) {
    return 'Settling $allocated of $total';
  }

  @override
  String unallocatedAmount(String amount) {
    return '$amount is not assigned to any sale';
  }

  @override
  String get keepAsCredit => 'Keep the rest as customer credit';

  @override
  String get keepAsCreditHelp =>
      'The customer paid more than the sales you chose. You can use it for a later sale.';

  @override
  String get errorOverAllocated =>
      'More than the payment amount has been assigned.';

  @override
  String errorUnallocated(String amount) {
    return '$amount is not assigned to any sale. Assign it, or switch on \"Keep the rest as customer credit\".';
  }

  @override
  String get thisPaymentSettles => 'This payment settles';

  @override
  String get settlesNothing => 'This payment is not assigned to any sale.';

  @override
  String allocationEditHelp(String amount) {
    return 'Choose which sales this payment of $amount settles.';
  }

  @override
  String get allocationUpdated => 'Updated what this payment settles.';

  @override
  String paymentKeptAsCredit(String amount) {
    return '$amount of this payment is kept as customer credit.';
  }

  @override
  String get deleteIncomingTitle => 'Delete this payment?';

  @override
  String deleteIncomingMessage(String amount) {
    return 'This removes the payment of $amount from every total. The record is kept and can be restored.';
  }

  @override
  String get incomingDeleted => 'Payment deleted';

  @override
  String get stateConfirmed => 'Received';

  @override
  String get statePending => 'Waiting for bank';

  @override
  String get stateNotCounted => 'Not counted';

  @override
  String get stateConfirmedExplain => 'This money counts as received.';

  @override
  String get stateNotCountedExplain =>
      'This cheque bounced or was cancelled, so it is not counted as money.';

  @override
  String get chequeReceived => 'Pending';

  @override
  String get chequeDeposited => 'Deposited';

  @override
  String get chequeCleared => 'Cleared';

  @override
  String get chequeBounced => 'Bounced';

  @override
  String get chequeCancelled => 'Cancelled';

  @override
  String get chequeDetails => 'Cheque details';

  @override
  String get chequeDetailsTitle => 'Cheque';

  @override
  String get chequeNumber => 'Cheque number';

  @override
  String chequeNo(String number) {
    return 'Cheque no. $number';
  }

  @override
  String get chequeNumberRequired => 'Enter the cheque number.';

  @override
  String get issuingBank => 'Issuing bank';

  @override
  String get bankRequired => 'Enter the bank name.';

  @override
  String get chequeReceivedDate => 'Date cheque received';

  @override
  String get receivedOn => 'Received';

  @override
  String get chequeDateLabel => 'Cheque date';

  @override
  String get chequeDateHint => 'The date written on the cheque';

  @override
  String get depositDate => 'Deposit date';

  @override
  String get depositDateOptional => 'Deposit date (optional)';

  @override
  String get notDepositedYet => 'Not deposited yet';

  @override
  String get clearanceDate => 'Clearance date';

  @override
  String clearedOn(String date) {
    return 'Cleared $date';
  }

  @override
  String get dateReached => 'Date reached';

  @override
  String get chequePhoto => 'Cheque photo';

  @override
  String get chequePhotoOptional => 'Cheque photo (optional)';

  @override
  String get photoStaysOnPhone => 'The photo stays on this phone only.';

  @override
  String get photoAttached => 'Photo attached';

  @override
  String get noPhoto => 'No photo';

  @override
  String get chequeNotMoneyYet =>
      'This cheque is not money yet. It counts only after you confirm that the bank paid it.';

  @override
  String get editChequeDetails => 'Edit cheque details';

  @override
  String get chequeUpdated => 'Cheque details updated';

  @override
  String get markDeposited => 'Mark deposited at bank';

  @override
  String get chequeMarkedDeposited => 'Cheque marked as deposited';

  @override
  String get confirmPayment => 'Confirm Payment';

  @override
  String confirmPaymentQuestion(String amount, String bank) {
    return 'Did the bank pay the cheque of $amount from $bank?';
  }

  @override
  String get actualClearanceDate => 'Actual clearance date';

  @override
  String get confirmedAmount => 'Confirmed amount';

  @override
  String get confirmedLessNote =>
      'The bank paid less than the cheque. The sales this cheque settles will be reduced to match.';

  @override
  String get confirmedMoreThanCheque =>
      'The confirmed amount cannot be more than the cheque.';

  @override
  String paymentConfirmedMessage(String amount) {
    return 'Payment of $amount confirmed';
  }

  @override
  String get markBounced => 'Mark bounced';

  @override
  String get markBouncedMessage =>
      'The money will no longer count as received and the amount becomes owed again.';

  @override
  String get chequeMarkedBounced =>
      'Cheque marked as bounced. The amount is owed again.';

  @override
  String get cancelCheque => 'Cancel cheque';

  @override
  String get cancelChequeMessage =>
      'A cancelled cheque is not counted as money. You can reopen it later if needed.';

  @override
  String get chequeMarkedCancelled => 'Cheque cancelled';

  @override
  String get backToReceived => 'Back to received';

  @override
  String get backToReceivedMessage =>
      'The cheque will show as received but not yet deposited.';

  @override
  String get markNotCleared => 'Mark as not cleared';

  @override
  String get markNotClearedMessage =>
      'The cheque goes back to deposited and stops counting as received money.';

  @override
  String get reopenCheque => 'Reopen cheque';

  @override
  String get chequeReopened => 'Cheque status updated';

  @override
  String get chequeTrackerTitle => 'Cheque tracker';

  @override
  String get chequesReceivedTotal => 'Total cheques received';

  @override
  String get chequesPendingTotal => 'Received, not deposited';

  @override
  String get chequesDepositedTotal => 'Deposited, awaiting clearance';

  @override
  String get chequesClearedTotal => 'Cleared cheques';

  @override
  String get chequesBouncedTotal => 'Bounced cheques';

  @override
  String get upcomingChequeDates => 'Upcoming cheque dates';

  @override
  String get allCheques => 'All cheques';

  @override
  String get allCustomers => 'All customers';

  @override
  String get allBanks => 'All banks';

  @override
  String get searchCheques => 'Search cheque number, customer or bank';

  @override
  String chequesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cheques',
      one: '1 cheque',
      zero: 'No cheques',
    );
    return '$_temp0';
  }

  @override
  String get noChequesYet => 'No cheques yet';

  @override
  String get noChequesYetHelp =>
      'When a customer pays by cheque, record it here and follow it until the bank pays.';

  @override
  String chequesReachedDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cheques have reached their date',
      one: '1 cheque has reached its date',
    );
    return '$_temp0. Check with the bank.';
  }

  @override
  String get moneyComingIn => 'Money coming in';

  @override
  String get salesRecordedToday => 'Sales recorded today';

  @override
  String get confirmedIncomingToday => 'Received today (confirmed)';

  @override
  String get netConfirmedCashToday => 'Net confirmed cash today';

  @override
  String get netConfirmedCash => 'Net confirmed cash movement';

  @override
  String get netCashNote =>
      'Only confirmed money counts. Unpaid sales and pending cheques are not included.';

  @override
  String get confirmedIncoming => 'Confirmed incoming payments';

  @override
  String get moneyInAndOut => 'Money in and out';

  @override
  String get salesReportsTitle => 'Sales reports';

  @override
  String get totalSalesValue => 'Total sales value';

  @override
  String get numberOfSales => 'Number of sales';

  @override
  String get collectionsOnTheseSales => 'Collected on these sales';

  @override
  String get productWiseSales => 'Product-wise sales';

  @override
  String get customerWiseSales => 'Customer-wise sales';

  @override
  String get dateWiseSales => 'Date-wise sales';

  @override
  String get salesInPeriod => 'Sales';

  @override
  String get averageRate => 'Average rate';

  @override
  String averageRateLine(String rate, String unit) {
    return 'avg $rate per $unit';
  }

  @override
  String get countedAsReceived => 'Counted as received';

  @override
  String get changeHistory => 'History of changes';

  @override
  String auditSaleCreated(String total) {
    return 'Sale recorded: $total';
  }

  @override
  String auditSaleUpdated(String before, String after) {
    return 'Sale changed from $before to $after';
  }

  @override
  String get auditSaleDeleted => 'Sale deleted';

  @override
  String get auditRestored => 'Restored';

  @override
  String auditPaymentCreated(String amount) {
    return 'Payment recorded: $amount';
  }

  @override
  String get auditPaymentDeleted => 'Payment deleted';

  @override
  String get auditAllocationChanged =>
      'Changed which sales this payment settles';

  @override
  String auditChequeStatus(String from, String to) {
    return 'Status changed from $from to $to';
  }

  @override
  String auditChequeConfirmed(String amount) {
    return 'Payment confirmed: $amount';
  }

  @override
  String get auditChequeDetails => 'Cheque details edited';

  @override
  String get errDuplicateName => 'A product with this name already exists.';

  @override
  String get errCustomerNotFound => 'This customer could not be found.';

  @override
  String get errCustomerArchived =>
      'This customer is archived. Make them active to add a sale.';

  @override
  String get errCustomerHasRecords =>
      'This customer has sales or payments, so they can only be archived.';

  @override
  String get errProductNotFound => 'This product could not be found.';

  @override
  String get errSaleNotFound => 'This sale could not be found.';

  @override
  String get errSaleHasPayments =>
      'This sale has payments recorded. Delete or change those payments first.';

  @override
  String get errSaleTotalBelowPayments =>
      'The new total is less than what has already been paid or is waiting on cheques for this sale.';

  @override
  String get errCustomerLocked =>
      'The customer cannot be changed because payments are recorded for this sale.';

  @override
  String get errLinesRequired => 'Add at least one product.';

  @override
  String get errOverAllocation =>
      'That is more than this sale still has open, or more than the payment.';

  @override
  String get errUnallocated =>
      'Part of the payment is not assigned to a sale. Assign it or keep it as customer credit.';

  @override
  String get errDuplicateCheque =>
      'A cheque with this number from this bank is already recorded.';

  @override
  String get errChequeDetailsRequired =>
      'Enter the cheque number and the bank.';

  @override
  String get errInvalidConfirmed =>
      'The confirmed amount must be more than zero and not more than the cheque.';

  @override
  String get errInvalidChequeChange =>
      'Use \"Confirm Payment\" to mark a cheque as cleared.';

  @override
  String get chooseBank => 'Choose bank';

  @override
  String get otherBank => 'Other bank';

  @override
  String get otherBankName => 'Bank name';

  @override
  String get goodsPromisedTitle => 'Goods promised (optional)';

  @override
  String get goodsBoughtTitle => 'Goods bought (optional)';

  @override
  String get goodsPromisedHelp =>
      'What the client has promised to deliver for this advance, and the rate agreed.';

  @override
  String get goodsBoughtHelp =>
      'What this payment is for. The amount fills in from quantity × rate; you can still type a different amount.';

  @override
  String get promisedQuantity => 'Quantity promised';

  @override
  String agreedRatePerUnit(String unit) {
    return 'Agreed rate per $unit';
  }

  @override
  String get goodsAgreedValue => 'Agreed value of goods';

  @override
  String get goodsValue => 'Value of goods';

  @override
  String goodsAdvanceLeft(String paid, String left) {
    return 'Advance $paid. Still to pay for these goods: $left.';
  }

  @override
  String get goodsAdvanceCoversAll =>
      'The advance covers the whole value of the goods.';

  @override
  String goodsAdvanceMoreThanValue(String extra) {
    return 'The advance is $extra more than the value of the goods.';
  }

  @override
  String get goodsNeedBoth =>
      'Enter both the quantity and the rate, or leave both empty.';

  @override
  String get goodsAdvanceLeftLabel => 'Still to pay for goods';

  @override
  String get goodsPromisedShort => 'Promised';

  @override
  String get goodsColumn => 'Goods';

  @override
  String errorDetails(String detail) {
    return 'Details: $detail';
  }

  @override
  String get tabReceived => 'Received';

  @override
  String get searchReceived => 'Search customer, bank or remarks';

  @override
  String receivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments received',
      one: '1 payment received',
      zero: 'No payments received',
    );
    return '$_temp0';
  }

  @override
  String get noReceivedInPeriod => 'No payments received in this period.';

  @override
  String get goodsSoldTitle => 'Goods sold';

  @override
  String get goodsSoldHelp =>
      'What the customer bought. Saving records it as a sale with these quantities, and this payment pays for it first.';

  @override
  String get noOpenSalesEnterGoods =>
      'This customer has no unpaid sales. Enter the goods they bought, so the quantity is saved with this payment.';

  @override
  String get addGoodsSold => 'Add goods sold with this payment';

  @override
  String goodsSoldTotal(String amount) {
    return 'Goods total: $amount';
  }

  @override
  String goodsSoldPartPaid(String paid, String left) {
    return 'This payment pays $paid of it. Still to receive: $left.';
  }

  @override
  String get goodsSoldFullyPaid => 'This payment covers the goods in full.';

  @override
  String get goodsSoldRequired =>
      'Enter the goods sold: product, quantity and rate.';

  @override
  String get goodsLinesIncomplete =>
      'Choose a product and enter the quantity and rate on every line.';

  @override
  String get goodsBoughtTitleRequired => 'Goods bought';

  @override
  String get goodsPromisedTitleRequired => 'Goods promised';

  @override
  String get goodsRequiredForClient =>
      'Enter the quantity of goods and the rate. They are needed on payments to clients.';

  @override
  String inWords(String words) {
    return 'In words: $words';
  }

  @override
  String get displaySection => 'Display';

  @override
  String get numeralsLabel => 'Numbers';

  @override
  String get numeralsNepali => 'Nepali १२३';

  @override
  String get numeralsInternational => 'International 123';

  @override
  String get calendarLabel => 'Dates shown first';

  @override
  String get calendarBs => 'Bikram Sambat';

  @override
  String get calendarAd => 'AD';

  @override
  String get sunMode => 'Sun mode';

  @override
  String get sunModeHelp =>
      'Whiter page and darker text, easier to read outdoors';

  @override
  String get settledShort => 'Settled';

  @override
  String creditAmount(String amount) {
    return 'Advance $amount';
  }

  @override
  String get todaysAccount => 'Today\'s account';

  @override
  String get soFar => 'So far';

  @override
  String get salesValueLabel => 'Sales (value)';

  @override
  String get salesValueNote => 'Value of goods sold, not money received';

  @override
  String get moneyMovementTitle => 'Money movement (confirmed)';

  @override
  String get moneyCameIn => 'Came in';

  @override
  String get moneyWentOut => 'Went out';

  @override
  String get netInMinusOut => 'Net (in − out)';

  @override
  String get stillToCome => 'Still to come';

  @override
  String customersOweCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Customers owe ($count)',
      one: 'Customers owe (1)',
    );
    return '$_temp0';
  }

  @override
  String pendingChequesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pending cheques ($count)',
      one: 'Pending cheques (1)',
    );
    return '$_temp0';
  }

  @override
  String get quickSale => 'Sale';

  @override
  String get quickReceive => 'Money in';

  @override
  String get quickExpense => 'Expense';

  @override
  String get quickPersonPayment => 'Pay person';

  @override
  String displayPreview(String sample) {
    return 'Looks like: $sample';
  }

  @override
  String get attentionNotBackedUp => 'No backup yet';

  @override
  String get attentionBackupFailed => 'Backup failed';

  @override
  String attentionBackupPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not backed up',
    );
    return '$_temp0';
  }

  @override
  String attentionChequesDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cheques due',
      one: '1 cheque due',
    );
    return '$_temp0';
  }

  @override
  String get quickActionsTitle => 'What do you want to record?';

  @override
  String get quickSaleHint => 'Goods sold to a customer';

  @override
  String get quickReceiveHint => 'Cash, cheque or bank from a customer';

  @override
  String get quickPersonPaymentHint => 'Wages, advance or payment for goods';

  @override
  String get quickExpenseHint => 'Diesel, sacks, repairs and other costs';

  @override
  String get referenceNo => 'Ref. no.';

  @override
  String get statementOfAccount => 'Statement of account';

  @override
  String get debitSale => 'Debit (sale)';

  @override
  String get creditReceived => 'Credit (received)';

  @override
  String get balanceDue => 'Balance due';

  @override
  String get autoBackupFileTitle => 'Automatic copy on this phone';

  @override
  String get autoBackupFileBody =>
      'A backup file is saved by itself every day, and when you leave the app after changes, in Download › Business Payment Register. The last 7 days are kept, even if the app is uninstalled. It does not help if the phone is lost: for that, use cloud backup or keep a file somewhere else.';

  @override
  String autoBackupFileLast(String when) {
    return 'Last saved: $when';
  }

  @override
  String get autoBackupFileNone => 'Not saved yet';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmountsHelp =>
      'Shows dots instead of amounts. Entry forms and files you share still show them.';

  @override
  String get netToday => 'Net today';

  @override
  String get todayDetail => 'Today in detail';

  @override
  String get collectTitle => 'To collect';

  @override
  String get callAction => 'Call';

  @override
  String get messageAction => 'Message';

  @override
  String get statementAction => 'Statement';

  @override
  String get remindAction => 'Reminder';

  @override
  String get receivePayment => 'Receive payment';

  @override
  String reminderFor(String date) {
    return 'Reminder: $date, 9 AM';
  }

  @override
  String get reminderRemove => 'Remove reminder';

  @override
  String reminderSaved(String date) {
    return 'Reminder set for $date';
  }

  @override
  String get reminderRemoved => 'Reminder removed';

  @override
  String get reminderPickDate => 'Remind me on';

  @override
  String get chequeRemindHelp =>
      'Get a notification to take this cheque to the bank';

  @override
  String phoneNeeded(String name) {
    return 'Add a phone number for $name first.';
  }

  @override
  String get noAppForThat => 'No app on this phone can open that.';

  @override
  String dueMessage(String name, String amount) {
    return 'Namaste $name, $amount is still to be paid to us. Please pay when you can. Thank you.';
  }

  @override
  String dueNotifyCustomer(String name) {
    return 'Collect from $name';
  }

  @override
  String dueNotifyCustomerBody(String amount) {
    return '$amount is still owed.';
  }

  @override
  String dueNotifyCheque(String name) {
    return 'Cheque from $name';
  }

  @override
  String dueNotifyChequeBody(String amount, String bank) {
    return '$amount, $bank. Check whether it can go to the bank.';
  }

  @override
  String get dueNotifyHiddenBody => 'Tap to see the details.';

  @override
  String get dueChannelName => 'Payment and cheque reminders';

  @override
  String get dueChannelDescription =>
      'Reminders you set on customers and cheques';

  @override
  String get paidSoFar => 'Paid so far';

  @override
  String get shareReceipt => 'Share receipt';

  @override
  String get saleReceipt => 'Sale receipt';

  @override
  String get trendHint => 'Tap a day to see its amounts';

  @override
  String get netLabel => 'Net';
}
