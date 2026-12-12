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
  String get currencySymbol => 'NPR';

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
  String get noDataForPeriod => 'No payments or expenses in this period.';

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
}
