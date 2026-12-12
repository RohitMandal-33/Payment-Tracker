import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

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
    Locale('ne'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Payment Register'**
  String get appTitle;

  /// No description provided for @appShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Register'**
  String get appShortTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get navPeople;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'NPR'**
  String get currencySymbol;

  /// No description provided for @categoryDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get categoryDriver;

  /// No description provided for @categoryLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get categoryLabour;

  /// No description provided for @categoryClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get categoryClient;

  /// No description provided for @categoryEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get categoryEmployee;

  /// No description provided for @categoryDrivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get categoryDrivers;

  /// No description provided for @categoryLabourers.
  ///
  /// In en, this message translates to:
  /// **'Labourers'**
  String get categoryLabourers;

  /// No description provided for @categoryClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get categoryClients;

  /// No description provided for @categoryEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get categoryEmployees;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @typeAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get typeAdvance;

  /// No description provided for @typeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get typeNormal;

  /// No description provided for @typeAdvanceCaps.
  ///
  /// In en, this message translates to:
  /// **'ADVANCE'**
  String get typeAdvanceCaps;

  /// No description provided for @typeNormalCaps.
  ///
  /// In en, this message translates to:
  /// **'NORMAL'**
  String get typeNormalCaps;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @todaysOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Today\'s total outgoing'**
  String get todaysOutgoing;

  /// No description provided for @personPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments to people'**
  String get personPayments;

  /// No description provided for @businessExpenses.
  ///
  /// In en, this message translates to:
  /// **'Business expenses'**
  String get businessExpenses;

  /// No description provided for @totalOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Total business outgoing'**
  String get totalOutgoing;

  /// No description provided for @transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No transactions} =1{1 transaction} other{{count} transactions}}'**
  String transactionsCount(int count);

  /// No description provided for @paymentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No payments} =1{1 payment} other{{count} payments}}'**
  String paymentsCount(int count);

  /// No description provided for @expensesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No expenses} =1{1 expense} other{{count} expenses}}'**
  String expensesCount(int count);

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get addPayment;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get addPerson;

  /// No description provided for @viewPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get viewPeople;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get viewHistory;

  /// No description provided for @recentPayments.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get recentPayments;

  /// No description provided for @recentExpenses.
  ///
  /// In en, this message translates to:
  /// **'Recent expenses'**
  String get recentExpenses;

  /// No description provided for @paymentsByCategory.
  ///
  /// In en, this message translates to:
  /// **'Payments by category'**
  String get paymentsByCategory;

  /// No description provided for @noPaymentsToday.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded today yet.'**
  String get noPaymentsToday;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'Your records have not been backed up yet.'**
  String get backupNever;

  /// No description provided for @backupPendingShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is not backed up} other{{count} changes are not backed up}}'**
  String backupPendingShort(int count);

  /// No description provided for @backupFailedShort.
  ///
  /// In en, this message translates to:
  /// **'The last backup did not succeed.'**
  String get backupFailedShort;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @peopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTitle;

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchPeople;

  /// No description provided for @showArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get showArchived;

  /// No description provided for @archivedPeople.
  ///
  /// In en, this message translates to:
  /// **'Archived people'**
  String get archivedPeople;

  /// No description provided for @noPeopleYet.
  ///
  /// In en, this message translates to:
  /// **'No people added yet'**
  String get noPeopleYet;

  /// No description provided for @noPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Add the drivers, labourers, clients and employees you pay.'**
  String get noPeopleHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search.'**
  String get noResults;

  /// No description provided for @noArchivedPeople.
  ///
  /// In en, this message translates to:
  /// **'No archived people.'**
  String get noArchivedPeople;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @lastPaid.
  ///
  /// In en, this message translates to:
  /// **'Last paid {date}'**
  String lastPaid(String date);

  /// No description provided for @neverPaid.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get neverPaid;

  /// No description provided for @newPerson.
  ///
  /// In en, this message translates to:
  /// **'New Person'**
  String get newPerson;

  /// No description provided for @editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit Person'**
  String get editPerson;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes / description'**
  String get notes;

  /// No description provided for @savePerson.
  ///
  /// In en, this message translates to:
  /// **'Save Person'**
  String get savePerson;

  /// No description provided for @nameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get nameRequiredError;

  /// No description provided for @sameNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Same name already exists'**
  String get sameNameTitle;

  /// No description provided for @sameNameWarning.
  ///
  /// In en, this message translates to:
  /// **'Someone named {name} is already in your list. Save this as a different person?'**
  String sameNameWarning(String name);

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @personSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String personSaved(String name);

  /// No description provided for @totalAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get totalAdvance;

  /// No description provided for @totalNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get totalNormal;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @archivedBanner.
  ///
  /// In en, this message translates to:
  /// **'This person is archived. They are hidden from lists, but every record is kept.'**
  String get archivedBanner;

  /// No description provided for @filterAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get filterAllTime;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get filterYesterday;

  /// No description provided for @filterLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get filterLast7;

  /// No description provided for @filterThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get filterThisWeek;

  /// No description provided for @filterThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get filterThisMonth;

  /// No description provided for @filterCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom dates'**
  String get filterCustom;

  /// No description provided for @filteredTotal.
  ///
  /// In en, this message translates to:
  /// **'Total for this period: {amount}'**
  String filteredTotal(String amount);

  /// No description provided for @noPaymentsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No payments in this period.'**
  String get noPaymentsInPeriod;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @archivePerson.
  ///
  /// In en, this message translates to:
  /// **'Archive person'**
  String get archivePerson;

  /// No description provided for @unarchivePerson.
  ///
  /// In en, this message translates to:
  /// **'Move back to active'**
  String get unarchivePerson;

  /// No description provided for @deletePerson.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get deletePerson;

  /// No description provided for @personArchived.
  ///
  /// In en, this message translates to:
  /// **'{name} archived'**
  String personArchived(String name);

  /// No description provided for @personUnarchived.
  ///
  /// In en, this message translates to:
  /// **'{name} is active again'**
  String personUnarchived(String name);

  /// No description provided for @deletePersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deletePersonTitle(String name);

  /// No description provided for @deletePersonHasPayments.
  ///
  /// In en, this message translates to:
  /// **'{name} has {count} payments totalling {amount}. Deleting removes the person and these payments from all totals and reports.\n\nArchiving is safer: it hides the person but keeps every record counted.'**
  String deletePersonHasPayments(String name, int count, String amount);

  /// No description provided for @deletePersonNoPayments.
  ///
  /// In en, this message translates to:
  /// **'{name} has no payments. They will be moved to Deleted records.'**
  String deletePersonNoPayments(String name);

  /// No description provided for @archiveInstead.
  ///
  /// In en, this message translates to:
  /// **'Archive instead (recommended)'**
  String get archiveInstead;

  /// No description provided for @deleteWithPayments.
  ///
  /// In en, this message translates to:
  /// **'Delete person and payments'**
  String get deleteWithPayments;

  /// No description provided for @typeNameToConfirm.
  ///
  /// In en, this message translates to:
  /// **'To confirm, type the name: {name}'**
  String typeNameToConfirm(String name);

  /// No description provided for @personDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String personDeleted(String name);

  /// No description provided for @restoreHint.
  ///
  /// In en, this message translates to:
  /// **'You can restore it from Settings › Deleted records.'**
  String get restoreHint;

  /// No description provided for @newPayment.
  ///
  /// In en, this message translates to:
  /// **'New Payment'**
  String get newPayment;

  /// No description provided for @editPayment.
  ///
  /// In en, this message translates to:
  /// **'Edit Payment'**
  String get editPayment;

  /// No description provided for @selectPerson.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get selectPerson;

  /// No description provided for @tapToChoosePerson.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose who you paid'**
  String get tapToChoosePerson;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @invalidAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0.'**
  String get invalidAmountError;

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment type'**
  String get paymentType;

  /// No description provided for @purpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purpose;

  /// No description provided for @purposeHint.
  ///
  /// In en, this message translates to:
  /// **'What was this payment for?'**
  String get purposeHint;

  /// No description provided for @purposeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter what this payment was for.'**
  String get purposeRequiredError;

  /// No description provided for @remarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarks;

  /// No description provided for @remarksHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, e.g. Paid in cash'**
  String get remarksHint;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @savePayment.
  ///
  /// In en, this message translates to:
  /// **'Save Payment'**
  String get savePayment;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {amount} to {name}'**
  String paymentSaved(String amount, String name);

  /// No description provided for @paymentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Payment updated'**
  String get paymentUpdated;

  /// No description provided for @duplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate'**
  String get duplicateTitle;

  /// No description provided for @duplicatePaymentWarning.
  ///
  /// In en, this message translates to:
  /// **'A payment of {amount} to {name} was saved a moment ago. Save another one?'**
  String duplicatePaymentWarning(String amount, String name);

  /// No description provided for @saveAgain.
  ///
  /// In en, this message translates to:
  /// **'Save again'**
  String get saveAgain;

  /// No description provided for @choosePersonFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose who you paid.'**
  String get choosePersonFirst;

  /// No description provided for @purposeDailyWages.
  ///
  /// In en, this message translates to:
  /// **'Daily wages'**
  String get purposeDailyWages;

  /// No description provided for @purposeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get purposeSalary;

  /// No description provided for @purposeTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel expenses'**
  String get purposeTravel;

  /// No description provided for @purposeFuel.
  ///
  /// In en, this message translates to:
  /// **'Diesel / Fuel'**
  String get purposeFuel;

  /// No description provided for @purposeFood.
  ///
  /// In en, this message translates to:
  /// **'Food expenses'**
  String get purposeFood;

  /// No description provided for @purposeLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading / Unloading'**
  String get purposeLoading;

  /// No description provided for @purposeTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport expenses'**
  String get purposeTransport;

  /// No description provided for @purposeMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material purchase'**
  String get purposeMaterial;

  /// No description provided for @purposeAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance payment'**
  String get purposeAdvance;

  /// No description provided for @purposeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get purposeOther;

  /// No description provided for @choosePerson.
  ///
  /// In en, this message translates to:
  /// **'Who did you pay?'**
  String get choosePerson;

  /// No description provided for @recentPeople.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentPeople;

  /// No description provided for @allPeople.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get allPeople;

  /// No description provided for @addNewPerson.
  ///
  /// In en, this message translates to:
  /// **'Add new person'**
  String get addNewPerson;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get paymentDetails;

  /// No description provided for @paidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get paidTo;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @recordedAt.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get recordedAt;

  /// No description provided for @lastEdited.
  ///
  /// In en, this message translates to:
  /// **'Last edited'**
  String get lastEdited;

  /// No description provided for @backupStatus.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupStatus;

  /// No description provided for @backedUp.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get backedUp;

  /// No description provided for @notBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Waiting for backup'**
  String get notBackedUp;

  /// No description provided for @deletePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get deletePaymentTitle;

  /// No description provided for @deletePaymentMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from all totals and reports. You can restore it from Settings › Deleted records.'**
  String get deletePaymentMessage;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get paymentDeleted;

  /// No description provided for @recordNotFound.
  ///
  /// In en, this message translates to:
  /// **'This record no longer exists.'**
  String get recordNotFound;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @tabPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get tabPayments;

  /// No description provided for @tabExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get tabExpenses;

  /// No description provided for @searchPayments.
  ///
  /// In en, this message translates to:
  /// **'Search name, purpose or remarks'**
  String get searchPayments;

  /// No description provided for @searchExpenses.
  ///
  /// In en, this message translates to:
  /// **'Search description, shop or remarks'**
  String get searchExpenses;

  /// No description provided for @filterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filterDate;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// No description provided for @filterPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get filterPerson;

  /// No description provided for @filterVendor.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get filterVendor;

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @allVendors.
  ///
  /// In en, this message translates to:
  /// **'All shops'**
  String get allVendors;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noPaymentsFound.
  ///
  /// In en, this message translates to:
  /// **'No payments found'**
  String get noPaymentsFound;

  /// No description provided for @noExpensesFound.
  ///
  /// In en, this message translates to:
  /// **'No expenses found'**
  String get noExpensesFound;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonth;

  /// No description provided for @advanceVsNormal.
  ///
  /// In en, this message translates to:
  /// **'Advance vs normal'**
  String get advanceVsNormal;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @dailyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Daily breakdown'**
  String get dailyBreakdown;

  /// No description provided for @highestPaymentDays.
  ///
  /// In en, this message translates to:
  /// **'Highest payment days'**
  String get highestPaymentDays;

  /// No description provided for @noDataForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No payments or expenses in this period.'**
  String get noDataForPeriod;

  /// No description provided for @personReport.
  ///
  /// In en, this message translates to:
  /// **'Report for one person'**
  String get personReport;

  /// No description provided for @weekRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String weekRange(String start, String end);

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New Expense'**
  String get newExpense;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpense;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategory;

  /// No description provided for @chooseCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose a category.'**
  String get chooseCategoryFirst;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What was bought or paid for?'**
  String get descriptionHint;

  /// No description provided for @descriptionRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please describe the expense.'**
  String get descriptionRequiredError;

  /// No description provided for @vendor.
  ///
  /// In en, this message translates to:
  /// **'Shop / vendor'**
  String get vendor;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get saveExpense;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {amount} for {category}'**
  String expenseSaved(String amount, String category);

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated'**
  String get expenseUpdated;

  /// No description provided for @duplicateExpenseWarning.
  ///
  /// In en, this message translates to:
  /// **'An expense of {amount} for {category} was saved a moment ago. Save another one?'**
  String duplicateExpenseWarning(String amount, String category);

  /// No description provided for @expenseDetails.
  ///
  /// In en, this message translates to:
  /// **'Expense details'**
  String get expenseDetails;

  /// No description provided for @deleteExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get deleteExpenseTitle;

  /// No description provided for @deleteExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from all totals and reports. You can restore it from Settings › Deleted records.'**
  String get deleteExpenseMessage;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeleted;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageCategories;

  /// No description provided for @expenseCatFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel (Petrol / Diesel)'**
  String get expenseCatFuel;

  /// No description provided for @expenseCatPackaging.
  ///
  /// In en, this message translates to:
  /// **'Sacks and Packaging'**
  String get expenseCatPackaging;

  /// No description provided for @expenseCatFood.
  ///
  /// In en, this message translates to:
  /// **'Food and Refreshments'**
  String get expenseCatFood;

  /// No description provided for @expenseCatTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseCatTransport;

  /// No description provided for @expenseCatVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Maintenance'**
  String get expenseCatVehicle;

  /// No description provided for @expenseCatMaterials.
  ///
  /// In en, this message translates to:
  /// **'Business Materials'**
  String get expenseCatMaterials;

  /// No description provided for @expenseCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCatOther;

  /// No description provided for @suggestPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get suggestPetrol;

  /// No description provided for @suggestDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get suggestDiesel;

  /// No description provided for @suggestSacks.
  ///
  /// In en, this message translates to:
  /// **'Sacks'**
  String get suggestSacks;

  /// No description provided for @suggestPlasticBags.
  ///
  /// In en, this message translates to:
  /// **'Plastic bags'**
  String get suggestPlasticBags;

  /// No description provided for @suggestRope.
  ///
  /// In en, this message translates to:
  /// **'Rope / twine'**
  String get suggestRope;

  /// No description provided for @suggestTea.
  ///
  /// In en, this message translates to:
  /// **'Tea and snacks'**
  String get suggestTea;

  /// No description provided for @suggestLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get suggestLunch;

  /// No description provided for @suggestWater.
  ///
  /// In en, this message translates to:
  /// **'Drinking water'**
  String get suggestWater;

  /// No description provided for @suggestTruckRent.
  ///
  /// In en, this message translates to:
  /// **'Truck rent'**
  String get suggestTruckRent;

  /// No description provided for @suggestTractorRent.
  ///
  /// In en, this message translates to:
  /// **'Tractor rent'**
  String get suggestTractorRent;

  /// No description provided for @suggestBusFare.
  ///
  /// In en, this message translates to:
  /// **'Bus fare'**
  String get suggestBusFare;

  /// No description provided for @suggestTyre.
  ///
  /// In en, this message translates to:
  /// **'Tyre repair'**
  String get suggestTyre;

  /// No description provided for @suggestEngineOil.
  ///
  /// In en, this message translates to:
  /// **'Engine oil'**
  String get suggestEngineOil;

  /// No description provided for @suggestServicing.
  ///
  /// In en, this message translates to:
  /// **'Servicing'**
  String get suggestServicing;

  /// No description provided for @suggestTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get suggestTools;

  /// No description provided for @suggestStationery.
  ///
  /// In en, this message translates to:
  /// **'Stationery'**
  String get suggestStationery;

  /// No description provided for @expenseCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get expenseCategoriesTitle;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @builtIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtIn;

  /// No description provided for @hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hidden;

  /// No description provided for @hideCategory.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideCategory;

  /// No description provided for @showCategory.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showCategory;

  /// No description provided for @categoryInUseMessage.
  ///
  /// In en, this message translates to:
  /// **'This category has expenses, so it cannot be deleted. You can hide it instead; its history stays in reports.'**
  String get categoryInUseMessage;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get deleteCategoryTitle;

  /// No description provided for @categoryHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'Hidden categories are not offered when adding expenses.'**
  String get categoryHiddenNote;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @reminderSection.
  ///
  /// In en, this message translates to:
  /// **'Evening reminder'**
  String get reminderSection;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily payment summary'**
  String get dailyReminder;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderDescription.
  ///
  /// In en, this message translates to:
  /// **'Get today\'s totals every evening, even without internet.'**
  String get reminderDescription;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for this app. Tap to allow them.'**
  String get notificationsBlocked;

  /// No description provided for @sendTestReminder.
  ///
  /// In en, this message translates to:
  /// **'Show today\'s summary now'**
  String get sendTestReminder;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @appPin.
  ///
  /// In en, this message translates to:
  /// **'App PIN'**
  String get appPin;

  /// No description provided for @appPinOn.
  ///
  /// In en, this message translates to:
  /// **'On: PIN needed to open the app'**
  String get appPinOn;

  /// No description provided for @appPinOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get appPinOff;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get removePin;

  /// No description provided for @fingerprintUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get fingerprintUnlock;

  /// No description provided for @fingerprintNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN first.'**
  String get fingerprintNeedsPin;

  /// No description provided for @fingerprintUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint is not set up on this phone.'**
  String get fingerprintUnavailable;

  /// No description provided for @backupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupSection;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get dataSection;

  /// No description provided for @deletedRecords.
  ///
  /// In en, this message translates to:
  /// **'Deleted records'**
  String get deletedRecords;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'All records are stored on this phone and work without internet. Back up regularly so nothing is lost if the phone is lost or damaged.'**
  String get aboutText;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create a 4-digit PIN'**
  String get createPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get confirmPin;

  /// No description provided for @currentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get currentPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs did not match. Try again.'**
  String get pinMismatch;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get wrongPin;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} seconds.'**
  String tooManyAttempts(int seconds);

  /// No description provided for @useFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useFingerprint;

  /// No description provided for @pinSet.
  ///
  /// In en, this message translates to:
  /// **'PIN set'**
  String get pinSet;

  /// No description provided for @pinRemoved.
  ///
  /// In en, this message translates to:
  /// **'PIN removed'**
  String get pinRemoved;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Business Payment Register'**
  String get unlockReason;

  /// No description provided for @forgotPinHint.
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN? Unlock with fingerprint if it is turned on. Otherwise the app must be reinstalled and restored from a backup.'**
  String get forgotPinHint;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupTitle;

  /// No description provided for @backupAllSafe.
  ///
  /// In en, this message translates to:
  /// **'All records are backed up'**
  String get backupAllSafe;

  /// No description provided for @lastBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {when}'**
  String lastBackupAt(String when);

  /// No description provided for @neverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Not backed up to the cloud yet'**
  String get neverBackedUp;

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting for backup} other{{count} changes waiting for backup}}'**
  String pendingChanges(int count);

  /// No description provided for @lastBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Last backup failed: {reason}'**
  String lastBackupFailed(String reason);

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'no internet connection'**
  String get errorOffline;

  /// No description provided for @errorSignedOut.
  ///
  /// In en, this message translates to:
  /// **'please sign in again'**
  String get errorSignedOut;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'the cloud server refused the request'**
  String get errorServer;

  /// No description provided for @errorIntegrity.
  ///
  /// In en, this message translates to:
  /// **'some cloud data failed the safety check'**
  String get errorIntegrity;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'unexpected error'**
  String get errorUnknown;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get cloudBackup;

  /// No description provided for @cloudNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup is not set up in this build of the app. Use a backup file below to keep a safe copy.'**
  String get cloudNotConfigured;

  /// No description provided for @signInToBackup.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your records to the cloud. Sign in with the same account on a new phone to restore them.'**
  String get signInToBackup;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. If asked, confirm your email, then sign in.'**
  String get accountCreated;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in: {reason}'**
  String signInFailed(String reason);

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get autoBackup;

  /// No description provided for @autoBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Back up automatically whenever there is internet.'**
  String get autoBackupDescription;

  /// No description provided for @restoreFromCloud.
  ///
  /// In en, this message translates to:
  /// **'Restore from cloud'**
  String get restoreFromCloud;

  /// No description provided for @restoreFromCloudMessage.
  ///
  /// In en, this message translates to:
  /// **'Records from your cloud backup will be added to this phone. For each record the newest copy is kept, so newer data on this phone is never replaced.'**
  String get restoreFromCloudMessage;

  /// No description provided for @backupSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Backup complete'**
  String get backupSucceeded;

  /// No description provided for @restoreSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Restore complete: {count} records added or updated'**
  String restoreSucceeded(int count);

  /// No description provided for @backingUp.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backingUp;

  /// No description provided for @localBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get localBackup;

  /// No description provided for @localBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Save a complete copy of all records as a file. Keep it on Google Drive, a computer or a pen drive.'**
  String get localBackupDescription;

  /// No description provided for @saveBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get saveBackupFile;

  /// No description provided for @shareBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Share backup file'**
  String get shareBackupFile;

  /// No description provided for @restoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get restoreFromFile;

  /// No description provided for @backupFileSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup file saved'**
  String get backupFileSaved;

  /// No description provided for @lastFileBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup file: {when}'**
  String lastFileBackup(String when);

  /// No description provided for @restoreFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreFileTitle;

  /// No description provided for @restoreFileSummary.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}\n{people} people · {payments} payments · {expenses} expenses\n\nRecords are merged: for each record the newest copy is kept. Nothing on this phone is deleted.'**
  String restoreFileSummary(
    String date,
    int people,
    int payments,
    int expenses,
  );

  /// No description provided for @backupErrorNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Payment Register backup.'**
  String get backupErrorNotABackup;

  /// No description provided for @backupErrorNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Please update the app first.'**
  String get backupErrorNewerVersion;

  /// No description provided for @backupErrorChecksum.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged or was changed. It cannot be restored safely.'**
  String get backupErrorChecksum;

  /// No description provided for @backupErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'This backup file contains invalid records. Nothing was restored.'**
  String get backupErrorInvalid;

  /// No description provided for @restoreErrorIntegrity.
  ///
  /// In en, this message translates to:
  /// **'This backup refers to records that are missing. Nothing was restored.'**
  String get restoreErrorIntegrity;

  /// No description provided for @deletedRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted records'**
  String get deletedRecordsTitle;

  /// No description provided for @deletedRecordsHint.
  ///
  /// In en, this message translates to:
  /// **'Deleted items are kept here so they can be restored. They are not counted in any total.'**
  String get deletedRecordsHint;

  /// No description provided for @nothingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been deleted.'**
  String get nothingDeleted;

  /// No description provided for @deletedOn.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String deletedOn(String date);

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get restored;

  /// No description provided for @restorePersonFirst.
  ///
  /// In en, this message translates to:
  /// **'This person is deleted. Restore the person first (People tab here).'**
  String get restorePersonFirst;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @remindersIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening summary'**
  String get remindersIntroTitle;

  /// No description provided for @remindersIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Every evening at 8:00 PM you will get a summary of the day\'s payments and expenses, so nothing is missed.'**
  String get remindersIntroBody;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Payment Summary'**
  String get reminderTitle;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Evening summary of payments and expenses'**
  String get reminderChannelDescription;

  /// No description provided for @reminderTotalOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Total outgoing: {amount}'**
  String reminderTotalOutgoing(String amount);

  /// No description provided for @reminderPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments to people: {amount}'**
  String reminderPayments(String amount);

  /// No description provided for @reminderExpenses.
  ///
  /// In en, this message translates to:
  /// **'Business expenses: {amount}'**
  String reminderExpenses(String amount);

  /// No description provided for @reminderRecorded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction recorded.} other{{count} transactions recorded.}}'**
  String reminderRecorded(int count);

  /// No description provided for @reminderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments or expenses recorded today. Please check that all of today\'s payments have been entered.'**
  String get reminderEmpty;

  /// No description provided for @preparingFile.
  ///
  /// In en, this message translates to:
  /// **'Preparing file…'**
  String get preparingFile;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the file. Please try again.'**
  String get exportFailed;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorPersonDeleted.
  ///
  /// In en, this message translates to:
  /// **'This person was deleted. Restore them first.'**
  String get errorPersonDeleted;

  /// No description provided for @errorCategoryMissing.
  ///
  /// In en, this message translates to:
  /// **'This category is no longer available.'**
  String get errorCategoryMissing;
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
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
