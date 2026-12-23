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
  /// **'Rs.'**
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
  /// **'Nothing recorded in this period.'**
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

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @salesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesTitle;

  /// No description provided for @tabSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get tabSales;

  /// No description provided for @tabCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tabCustomers;

  /// No description provided for @tabCheques.
  ///
  /// In en, this message translates to:
  /// **'Cheques'**
  String get tabCheques;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get noMatches;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @productsHelp.
  ///
  /// In en, this message translates to:
  /// **'The products you sell. Archive a product to hide it from new sales; old sales keep it.'**
  String get productsHelp;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @productSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String productSaved(String name);

  /// No description provided for @productArchived.
  ///
  /// In en, this message translates to:
  /// **'{name} archived'**
  String productArchived(String name);

  /// No description provided for @productActiveAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} is active again'**
  String productActiveAgain(String name);

  /// No description provided for @archiveProduct.
  ///
  /// In en, this message translates to:
  /// **'Archive product'**
  String get archiveProduct;

  /// No description provided for @unarchiveProduct.
  ///
  /// In en, this message translates to:
  /// **'Make active again'**
  String get unarchiveProduct;

  /// No description provided for @defaultUnitIs.
  ///
  /// In en, this message translates to:
  /// **'Default unit: {unit}'**
  String defaultUnitIs(String unit);

  /// No description provided for @manageProducts.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageProducts;

  /// No description provided for @chooseProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose product'**
  String get chooseProduct;

  /// No description provided for @productPaddy.
  ///
  /// In en, this message translates to:
  /// **'Paddy'**
  String get productPaddy;

  /// No description provided for @productMaize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get productMaize;

  /// No description provided for @productJute.
  ///
  /// In en, this message translates to:
  /// **'Jute'**
  String get productJute;

  /// No description provided for @productWheat.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get productWheat;

  /// No description provided for @productRice.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get productRice;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'KG'**
  String get unitKg;

  /// No description provided for @unitQuintal.
  ///
  /// In en, this message translates to:
  /// **'Quintal'**
  String get unitQuintal;

  /// No description provided for @unitMetricTon.
  ///
  /// In en, this message translates to:
  /// **'Metric Ton'**
  String get unitMetricTon;

  /// No description provided for @unitSack.
  ///
  /// In en, this message translates to:
  /// **'Sack'**
  String get unitSack;

  /// No description provided for @chooseUnit.
  ///
  /// In en, this message translates to:
  /// **'Choose unit'**
  String get chooseUnit;

  /// No description provided for @otherUnit.
  ///
  /// In en, this message translates to:
  /// **'Other unit'**
  String get otherUnit;

  /// No description provided for @otherUnitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bundle, Drum'**
  String get otherUnitHint;

  /// No description provided for @useUnit.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useUnit;

  /// No description provided for @noUnitConversion.
  ///
  /// In en, this message translates to:
  /// **'Quantities are never converted between units. Each unit is kept exactly as you enter it.'**
  String get noUnitConversion;

  /// No description provided for @productReport.
  ///
  /// In en, this message translates to:
  /// **'Product report'**
  String get productReport;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomer;

  /// No description provided for @addNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get addNewCustomer;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New Customer'**
  String get newCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomer;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer / business name'**
  String get customerName;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get contactPerson;

  /// No description provided for @saveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Save Customer'**
  String get saveCustomer;

  /// No description provided for @customerSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String customerSaved(String name);

  /// No description provided for @customerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Customer updated'**
  String get customerUpdated;

  /// No description provided for @chooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose customer'**
  String get chooseCustomer;

  /// No description provided for @chooseCustomerFirst.
  ///
  /// In en, this message translates to:
  /// **'Please choose a customer.'**
  String get chooseCustomerFirst;

  /// No description provided for @tapToChooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a customer'**
  String get tapToChooseCustomer;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search by name, contact or phone'**
  String get searchCustomers;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @noCustomersYetHelp.
  ///
  /// In en, this message translates to:
  /// **'Add the people and businesses you sell to.'**
  String get noCustomersYetHelp;

  /// No description provided for @customersOweTotal.
  ///
  /// In en, this message translates to:
  /// **'Customers still owe you {amount}'**
  String customersOweTotal(String amount);

  /// No description provided for @customersOweShort.
  ///
  /// In en, this message translates to:
  /// **'Customers still owe'**
  String get customersOweShort;

  /// No description provided for @customerSince.
  ///
  /// In en, this message translates to:
  /// **'Customer since {date}'**
  String customerSince(String date);

  /// No description provided for @customerArchived.
  ///
  /// In en, this message translates to:
  /// **'{name} archived'**
  String customerArchived(String name);

  /// No description provided for @customerActiveAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} is active again'**
  String customerActiveAgain(String name);

  /// No description provided for @customerDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String customerDeleted(String name);

  /// No description provided for @customerArchivedBanner.
  ///
  /// In en, this message translates to:
  /// **'This customer is archived. No new sales can be added, but every record is kept.'**
  String get customerArchivedBanner;

  /// No description provided for @archiveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Archive customer'**
  String get archiveCustomer;

  /// No description provided for @unarchiveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Move back to active'**
  String get unarchiveCustomer;

  /// No description provided for @deleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get deleteCustomer;

  /// No description provided for @deleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCustomerTitle(String name);

  /// No description provided for @deleteCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'This customer has no sales or payments. It can be restored from Deleted records.'**
  String get deleteCustomerMessage;

  /// No description provided for @cannotDeleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'This customer cannot be deleted'**
  String get cannotDeleteCustomerTitle;

  /// No description provided for @cannotDeleteCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} has sales or payments, so they cannot be deleted. Archive them instead: they disappear from lists but every record is kept.'**
  String cannotDeleteCustomerMessage(String name);

  /// No description provided for @customerLedger.
  ///
  /// In en, this message translates to:
  /// **'Customer ledger'**
  String get customerLedger;

  /// No description provided for @customerCredit.
  ///
  /// In en, this message translates to:
  /// **'Customer credit'**
  String get customerCredit;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total sales'**
  String get totalSales;

  /// No description provided for @productsBought.
  ///
  /// In en, this message translates to:
  /// **'Products bought'**
  String get productsBought;

  /// No description provided for @salesHistory.
  ///
  /// In en, this message translates to:
  /// **'Sales history'**
  String get salesHistory;

  /// No description provided for @paymentsReceivedHistory.
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get paymentsReceivedHistory;

  /// No description provided for @noIncomingYet.
  ///
  /// In en, this message translates to:
  /// **'No payments received yet.'**
  String get noIncomingYet;

  /// No description provided for @recordSale.
  ///
  /// In en, this message translates to:
  /// **'Record Product Sale'**
  String get recordSale;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get newSale;

  /// No description provided for @editSale.
  ///
  /// In en, this message translates to:
  /// **'Edit Sale'**
  String get editSale;

  /// No description provided for @saleDetails.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get saleDetails;

  /// No description provided for @productsSold.
  ///
  /// In en, this message translates to:
  /// **'Products sold'**
  String get productsSold;

  /// No description provided for @addAnotherProduct.
  ///
  /// In en, this message translates to:
  /// **'Add another product'**
  String get addAnotherProduct;

  /// No description provided for @removeLine.
  ///
  /// In en, this message translates to:
  /// **'Remove this product'**
  String get removeLine;

  /// No description provided for @ratePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Rate per {unit}'**
  String ratePerUnit(String unit);

  /// No description provided for @lineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line total'**
  String get lineTotal;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand total'**
  String get grandTotal;

  /// No description provided for @invalidQuantityError.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity.'**
  String get invalidQuantityError;

  /// No description provided for @saveSale.
  ///
  /// In en, this message translates to:
  /// **'Save Sale'**
  String get saveSale;

  /// No description provided for @saleSaved.
  ///
  /// In en, this message translates to:
  /// **'Sale of {total} saved'**
  String saleSaved(String total);

  /// No description provided for @saleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Sale updated'**
  String get saleUpdated;

  /// No description provided for @saleSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sale saved'**
  String get saleSavedTitle;

  /// No description provided for @recordPaymentNowQuestion.
  ///
  /// In en, this message translates to:
  /// **'The sale of {total} is saved. Do you want to record a payment or cheque for it now?'**
  String recordPaymentNowQuestion(String total);

  /// No description provided for @recordPaymentOrCheque.
  ///
  /// In en, this message translates to:
  /// **'Record payment / cheque'**
  String get recordPaymentOrCheque;

  /// No description provided for @saleTotal.
  ///
  /// In en, this message translates to:
  /// **'Sale total'**
  String get saleTotal;

  /// No description provided for @saleOf.
  ///
  /// In en, this message translates to:
  /// **'Sale of {amount}'**
  String saleOf(String amount);

  /// No description provided for @customerLockedNote.
  ///
  /// In en, this message translates to:
  /// **'The customer cannot be changed because payments are recorded for this sale.'**
  String get customerLockedNote;

  /// No description provided for @deleteSale.
  ///
  /// In en, this message translates to:
  /// **'Delete sale'**
  String get deleteSale;

  /// No description provided for @deleteSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this sale?'**
  String get deleteSaleTitle;

  /// No description provided for @deleteSaleMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete the sale of {amount} to {name}? It can be restored from Deleted records.'**
  String deleteSaleMessage(String name, String amount);

  /// No description provided for @saleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Sale deleted'**
  String get saleDeleted;

  /// No description provided for @searchSales.
  ///
  /// In en, this message translates to:
  /// **'Search customer, product or remarks'**
  String get searchSales;

  /// No description provided for @noSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales yet'**
  String get noSalesYet;

  /// No description provided for @noSalesYetHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add\" to record the first sale.'**
  String get noSalesYetHelp;

  /// No description provided for @noSalesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period.'**
  String get noSalesInPeriod;

  /// No description provided for @salesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sales} =1{1 sale} other{{count} sales}}'**
  String salesCount(int count);

  /// No description provided for @fullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get fullyPaid;

  /// No description provided for @owedAmount.
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String owedAmount(String amount);

  /// No description provided for @chequeWaitingAmount.
  ///
  /// In en, this message translates to:
  /// **'Cheque waiting: {amount}'**
  String chequeWaitingAmount(String amount);

  /// No description provided for @paymentsForThisSale.
  ///
  /// In en, this message translates to:
  /// **'Payments for this sale'**
  String get paymentsForThisSale;

  /// No description provided for @noPaymentsForSale.
  ///
  /// In en, this message translates to:
  /// **'No payment recorded for this sale yet.'**
  String get noPaymentsForSale;

  /// No description provided for @paidConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Paid (confirmed)'**
  String get paidConfirmed;

  /// No description provided for @pendingCheques.
  ///
  /// In en, this message translates to:
  /// **'Pending cheques'**
  String get pendingCheques;

  /// No description provided for @stillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get stillOwed;

  /// No description provided for @pendingNotMoneyNote.
  ///
  /// In en, this message translates to:
  /// **'Pending cheques are not money yet and do not reduce the amount still owed.'**
  String get pendingNotMoneyNote;

  /// No description provided for @recordIncomingPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment Received'**
  String get recordIncomingPayment;

  /// No description provided for @newIncomingPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment Received'**
  String get newIncomingPayment;

  /// No description provided for @incomingPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get incomingPaymentTitle;

  /// No description provided for @howPaid.
  ///
  /// In en, this message translates to:
  /// **'How did they pay?'**
  String get howPaid;

  /// No description provided for @methodCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get methodCheque;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get methodBankTransfer;

  /// No description provided for @methodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get methodOther;

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get paymentDate;

  /// No description provided for @saveIncomingPayment.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get saveIncomingPayment;

  /// No description provided for @saveCheque.
  ///
  /// In en, this message translates to:
  /// **'Save cheque'**
  String get saveCheque;

  /// No description provided for @incomingSaved.
  ///
  /// In en, this message translates to:
  /// **'{amount} received from {name}'**
  String incomingSaved(String amount, String name);

  /// No description provided for @chequeSaved.
  ///
  /// In en, this message translates to:
  /// **'Cheque for {amount} from {name} saved. It is not counted as money until it clears.'**
  String chequeSaved(String amount, String name);

  /// No description provided for @whatDoesThisSettle.
  ///
  /// In en, this message translates to:
  /// **'What does this settle?'**
  String get whatDoesThisSettle;

  /// No description provided for @allocationHelp.
  ///
  /// In en, this message translates to:
  /// **'Type how much of this payment goes to each sale.'**
  String get allocationHelp;

  /// No description provided for @fillAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Fill automatically'**
  String get fillAutomatically;

  /// No description provided for @noOpenSales.
  ///
  /// In en, this message translates to:
  /// **'This customer has no unpaid sales. The payment can only be kept as customer credit.'**
  String get noOpenSales;

  /// No description provided for @canTakeUpTo.
  ///
  /// In en, this message translates to:
  /// **'Can take up to {amount}'**
  String canTakeUpTo(String amount);

  /// No description provided for @tooMuch.
  ///
  /// In en, this message translates to:
  /// **'Too much'**
  String get tooMuch;

  /// No description provided for @allocatedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Settling {allocated} of {total}'**
  String allocatedOfTotal(String allocated, String total);

  /// No description provided for @unallocatedAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} is not assigned to any sale'**
  String unallocatedAmount(String amount);

  /// No description provided for @keepAsCredit.
  ///
  /// In en, this message translates to:
  /// **'Keep the rest as customer credit'**
  String get keepAsCredit;

  /// No description provided for @keepAsCreditHelp.
  ///
  /// In en, this message translates to:
  /// **'The customer paid more than the sales you chose. You can use it for a later sale.'**
  String get keepAsCreditHelp;

  /// No description provided for @errorOverAllocated.
  ///
  /// In en, this message translates to:
  /// **'More than the payment amount has been assigned.'**
  String get errorOverAllocated;

  /// No description provided for @errorUnallocated.
  ///
  /// In en, this message translates to:
  /// **'{amount} is not assigned to any sale. Assign it, or switch on \"Keep the rest as customer credit\".'**
  String errorUnallocated(String amount);

  /// No description provided for @thisPaymentSettles.
  ///
  /// In en, this message translates to:
  /// **'This payment settles'**
  String get thisPaymentSettles;

  /// No description provided for @settlesNothing.
  ///
  /// In en, this message translates to:
  /// **'This payment is not assigned to any sale.'**
  String get settlesNothing;

  /// No description provided for @allocationEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose which sales this payment of {amount} settles.'**
  String allocationEditHelp(String amount);

  /// No description provided for @allocationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated what this payment settles.'**
  String get allocationUpdated;

  /// No description provided for @paymentKeptAsCredit.
  ///
  /// In en, this message translates to:
  /// **'{amount} of this payment is kept as customer credit.'**
  String paymentKeptAsCredit(String amount);

  /// No description provided for @deleteIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get deleteIncomingTitle;

  /// No description provided for @deleteIncomingMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes the payment of {amount} from every total. The record is kept and can be restored.'**
  String deleteIncomingMessage(String amount);

  /// No description provided for @incomingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get incomingDeleted;

  /// No description provided for @stateConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get stateConfirmed;

  /// No description provided for @statePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for bank'**
  String get statePending;

  /// No description provided for @stateNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get stateNotCounted;

  /// No description provided for @stateConfirmedExplain.
  ///
  /// In en, this message translates to:
  /// **'This money counts as received.'**
  String get stateConfirmedExplain;

  /// No description provided for @stateNotCountedExplain.
  ///
  /// In en, this message translates to:
  /// **'This cheque bounced or was cancelled, so it is not counted as money.'**
  String get stateNotCountedExplain;

  /// No description provided for @chequeReceived.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get chequeReceived;

  /// No description provided for @chequeDeposited.
  ///
  /// In en, this message translates to:
  /// **'Deposited'**
  String get chequeDeposited;

  /// No description provided for @chequeCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get chequeCleared;

  /// No description provided for @chequeBounced.
  ///
  /// In en, this message translates to:
  /// **'Bounced'**
  String get chequeBounced;

  /// No description provided for @chequeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get chequeCancelled;

  /// No description provided for @chequeDetails.
  ///
  /// In en, this message translates to:
  /// **'Cheque details'**
  String get chequeDetails;

  /// No description provided for @chequeDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get chequeDetailsTitle;

  /// No description provided for @chequeNumber.
  ///
  /// In en, this message translates to:
  /// **'Cheque number'**
  String get chequeNumber;

  /// No description provided for @chequeNo.
  ///
  /// In en, this message translates to:
  /// **'Cheque no. {number}'**
  String chequeNo(String number);

  /// No description provided for @chequeNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the cheque number.'**
  String get chequeNumberRequired;

  /// No description provided for @issuingBank.
  ///
  /// In en, this message translates to:
  /// **'Issuing bank'**
  String get issuingBank;

  /// No description provided for @bankRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the bank name.'**
  String get bankRequired;

  /// No description provided for @chequeReceivedDate.
  ///
  /// In en, this message translates to:
  /// **'Date cheque received'**
  String get chequeReceivedDate;

  /// No description provided for @receivedOn.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receivedOn;

  /// No description provided for @chequeDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Cheque date'**
  String get chequeDateLabel;

  /// No description provided for @chequeDateHint.
  ///
  /// In en, this message translates to:
  /// **'The date written on the cheque'**
  String get chequeDateHint;

  /// No description provided for @depositDate.
  ///
  /// In en, this message translates to:
  /// **'Deposit date'**
  String get depositDate;

  /// No description provided for @depositDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Deposit date (optional)'**
  String get depositDateOptional;

  /// No description provided for @notDepositedYet.
  ///
  /// In en, this message translates to:
  /// **'Not deposited yet'**
  String get notDepositedYet;

  /// No description provided for @clearanceDate.
  ///
  /// In en, this message translates to:
  /// **'Clearance date'**
  String get clearanceDate;

  /// No description provided for @clearedOn.
  ///
  /// In en, this message translates to:
  /// **'Cleared {date}'**
  String clearedOn(String date);

  /// No description provided for @dateReached.
  ///
  /// In en, this message translates to:
  /// **'Date reached'**
  String get dateReached;

  /// No description provided for @chequePhoto.
  ///
  /// In en, this message translates to:
  /// **'Cheque photo'**
  String get chequePhoto;

  /// No description provided for @chequePhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Cheque photo (optional)'**
  String get chequePhotoOptional;

  /// No description provided for @photoStaysOnPhone.
  ///
  /// In en, this message translates to:
  /// **'The photo stays on this phone only.'**
  String get photoStaysOnPhone;

  /// No description provided for @photoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get photoAttached;

  /// No description provided for @noPhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get noPhoto;

  /// No description provided for @chequeNotMoneyYet.
  ///
  /// In en, this message translates to:
  /// **'This cheque is not money yet. It counts only after you confirm that the bank paid it.'**
  String get chequeNotMoneyYet;

  /// No description provided for @editChequeDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit cheque details'**
  String get editChequeDetails;

  /// No description provided for @chequeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cheque details updated'**
  String get chequeUpdated;

  /// No description provided for @markDeposited.
  ///
  /// In en, this message translates to:
  /// **'Mark deposited at bank'**
  String get markDeposited;

  /// No description provided for @chequeMarkedDeposited.
  ///
  /// In en, this message translates to:
  /// **'Cheque marked as deposited'**
  String get chequeMarkedDeposited;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmPayment;

  /// No description provided for @confirmPaymentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did the bank pay the cheque of {amount} from {bank}?'**
  String confirmPaymentQuestion(String amount, String bank);

  /// No description provided for @actualClearanceDate.
  ///
  /// In en, this message translates to:
  /// **'Actual clearance date'**
  String get actualClearanceDate;

  /// No description provided for @confirmedAmount.
  ///
  /// In en, this message translates to:
  /// **'Confirmed amount'**
  String get confirmedAmount;

  /// No description provided for @confirmedLessNote.
  ///
  /// In en, this message translates to:
  /// **'The bank paid less than the cheque. The sales this cheque settles will be reduced to match.'**
  String get confirmedLessNote;

  /// No description provided for @confirmedMoreThanCheque.
  ///
  /// In en, this message translates to:
  /// **'The confirmed amount cannot be more than the cheque.'**
  String get confirmedMoreThanCheque;

  /// No description provided for @paymentConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Payment of {amount} confirmed'**
  String paymentConfirmedMessage(String amount);

  /// No description provided for @markBounced.
  ///
  /// In en, this message translates to:
  /// **'Mark bounced'**
  String get markBounced;

  /// No description provided for @markBouncedMessage.
  ///
  /// In en, this message translates to:
  /// **'The money will no longer count as received and the amount becomes owed again.'**
  String get markBouncedMessage;

  /// No description provided for @chequeMarkedBounced.
  ///
  /// In en, this message translates to:
  /// **'Cheque marked as bounced. The amount is owed again.'**
  String get chequeMarkedBounced;

  /// No description provided for @cancelCheque.
  ///
  /// In en, this message translates to:
  /// **'Cancel cheque'**
  String get cancelCheque;

  /// No description provided for @cancelChequeMessage.
  ///
  /// In en, this message translates to:
  /// **'A cancelled cheque is not counted as money. You can reopen it later if needed.'**
  String get cancelChequeMessage;

  /// No description provided for @chequeMarkedCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cheque cancelled'**
  String get chequeMarkedCancelled;

  /// No description provided for @backToReceived.
  ///
  /// In en, this message translates to:
  /// **'Back to received'**
  String get backToReceived;

  /// No description provided for @backToReceivedMessage.
  ///
  /// In en, this message translates to:
  /// **'The cheque will show as received but not yet deposited.'**
  String get backToReceivedMessage;

  /// No description provided for @markNotCleared.
  ///
  /// In en, this message translates to:
  /// **'Mark as not cleared'**
  String get markNotCleared;

  /// No description provided for @markNotClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'The cheque goes back to deposited and stops counting as received money.'**
  String get markNotClearedMessage;

  /// No description provided for @reopenCheque.
  ///
  /// In en, this message translates to:
  /// **'Reopen cheque'**
  String get reopenCheque;

  /// No description provided for @chequeReopened.
  ///
  /// In en, this message translates to:
  /// **'Cheque status updated'**
  String get chequeReopened;

  /// No description provided for @chequeTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Cheque tracker'**
  String get chequeTrackerTitle;

  /// No description provided for @chequesReceivedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total cheques received'**
  String get chequesReceivedTotal;

  /// No description provided for @chequesPendingTotal.
  ///
  /// In en, this message translates to:
  /// **'Received, not deposited'**
  String get chequesPendingTotal;

  /// No description provided for @chequesDepositedTotal.
  ///
  /// In en, this message translates to:
  /// **'Deposited, awaiting clearance'**
  String get chequesDepositedTotal;

  /// No description provided for @chequesClearedTotal.
  ///
  /// In en, this message translates to:
  /// **'Cleared cheques'**
  String get chequesClearedTotal;

  /// No description provided for @chequesBouncedTotal.
  ///
  /// In en, this message translates to:
  /// **'Bounced cheques'**
  String get chequesBouncedTotal;

  /// No description provided for @upcomingChequeDates.
  ///
  /// In en, this message translates to:
  /// **'Upcoming cheque dates'**
  String get upcomingChequeDates;

  /// No description provided for @allCheques.
  ///
  /// In en, this message translates to:
  /// **'All cheques'**
  String get allCheques;

  /// No description provided for @allCustomers.
  ///
  /// In en, this message translates to:
  /// **'All customers'**
  String get allCustomers;

  /// No description provided for @allBanks.
  ///
  /// In en, this message translates to:
  /// **'All banks'**
  String get allBanks;

  /// No description provided for @searchCheques.
  ///
  /// In en, this message translates to:
  /// **'Search cheque number, customer or bank'**
  String get searchCheques;

  /// No description provided for @chequesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cheques} =1{1 cheque} other{{count} cheques}}'**
  String chequesCount(int count);

  /// No description provided for @noChequesYet.
  ///
  /// In en, this message translates to:
  /// **'No cheques yet'**
  String get noChequesYet;

  /// No description provided for @noChequesYetHelp.
  ///
  /// In en, this message translates to:
  /// **'When a customer pays by cheque, record it here and follow it until the bank pays.'**
  String get noChequesYetHelp;

  /// No description provided for @chequesReachedDate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cheque has reached its date} other{{count} cheques have reached their date}}. Check with the bank.'**
  String chequesReachedDate(int count);

  /// No description provided for @moneyComingIn.
  ///
  /// In en, this message translates to:
  /// **'Money coming in'**
  String get moneyComingIn;

  /// No description provided for @salesRecordedToday.
  ///
  /// In en, this message translates to:
  /// **'Sales recorded today'**
  String get salesRecordedToday;

  /// No description provided for @confirmedIncomingToday.
  ///
  /// In en, this message translates to:
  /// **'Received today (confirmed)'**
  String get confirmedIncomingToday;

  /// No description provided for @netConfirmedCashToday.
  ///
  /// In en, this message translates to:
  /// **'Net confirmed cash today'**
  String get netConfirmedCashToday;

  /// No description provided for @netConfirmedCash.
  ///
  /// In en, this message translates to:
  /// **'Net confirmed cash movement'**
  String get netConfirmedCash;

  /// No description provided for @netCashNote.
  ///
  /// In en, this message translates to:
  /// **'Only confirmed money counts. Unpaid sales and pending cheques are not included.'**
  String get netCashNote;

  /// No description provided for @confirmedIncoming.
  ///
  /// In en, this message translates to:
  /// **'Confirmed incoming payments'**
  String get confirmedIncoming;

  /// No description provided for @moneyInAndOut.
  ///
  /// In en, this message translates to:
  /// **'Money in and out'**
  String get moneyInAndOut;

  /// No description provided for @salesReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales reports'**
  String get salesReportsTitle;

  /// No description provided for @totalSalesValue.
  ///
  /// In en, this message translates to:
  /// **'Total sales value'**
  String get totalSalesValue;

  /// No description provided for @numberOfSales.
  ///
  /// In en, this message translates to:
  /// **'Number of sales'**
  String get numberOfSales;

  /// No description provided for @collectionsOnTheseSales.
  ///
  /// In en, this message translates to:
  /// **'Collected on these sales'**
  String get collectionsOnTheseSales;

  /// No description provided for @productWiseSales.
  ///
  /// In en, this message translates to:
  /// **'Product-wise sales'**
  String get productWiseSales;

  /// No description provided for @customerWiseSales.
  ///
  /// In en, this message translates to:
  /// **'Customer-wise sales'**
  String get customerWiseSales;

  /// No description provided for @dateWiseSales.
  ///
  /// In en, this message translates to:
  /// **'Date-wise sales'**
  String get dateWiseSales;

  /// No description provided for @salesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesInPeriod;

  /// No description provided for @averageRate.
  ///
  /// In en, this message translates to:
  /// **'Average rate'**
  String get averageRate;

  /// No description provided for @averageRateLine.
  ///
  /// In en, this message translates to:
  /// **'avg {rate} per {unit}'**
  String averageRateLine(String rate, String unit);

  /// No description provided for @countedAsReceived.
  ///
  /// In en, this message translates to:
  /// **'Counted as received'**
  String get countedAsReceived;

  /// No description provided for @changeHistory.
  ///
  /// In en, this message translates to:
  /// **'History of changes'**
  String get changeHistory;

  /// No description provided for @auditSaleCreated.
  ///
  /// In en, this message translates to:
  /// **'Sale recorded: {total}'**
  String auditSaleCreated(String total);

  /// No description provided for @auditSaleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Sale changed from {before} to {after}'**
  String auditSaleUpdated(String before, String after);

  /// No description provided for @auditSaleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Sale deleted'**
  String get auditSaleDeleted;

  /// No description provided for @auditRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get auditRestored;

  /// No description provided for @auditPaymentCreated.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded: {amount}'**
  String auditPaymentCreated(String amount);

  /// No description provided for @auditPaymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get auditPaymentDeleted;

  /// No description provided for @auditAllocationChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed which sales this payment settles'**
  String get auditAllocationChanged;

  /// No description provided for @auditChequeStatus.
  ///
  /// In en, this message translates to:
  /// **'Status changed from {from} to {to}'**
  String auditChequeStatus(String from, String to);

  /// No description provided for @auditChequeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed: {amount}'**
  String auditChequeConfirmed(String amount);

  /// No description provided for @auditChequeDetails.
  ///
  /// In en, this message translates to:
  /// **'Cheque details edited'**
  String get auditChequeDetails;

  /// No description provided for @errDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'A product with this name already exists.'**
  String get errDuplicateName;

  /// No description provided for @errCustomerNotFound.
  ///
  /// In en, this message translates to:
  /// **'This customer could not be found.'**
  String get errCustomerNotFound;

  /// No description provided for @errCustomerArchived.
  ///
  /// In en, this message translates to:
  /// **'This customer is archived. Make them active to add a sale.'**
  String get errCustomerArchived;

  /// No description provided for @errCustomerHasRecords.
  ///
  /// In en, this message translates to:
  /// **'This customer has sales or payments, so they can only be archived.'**
  String get errCustomerHasRecords;

  /// No description provided for @errProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product could not be found.'**
  String get errProductNotFound;

  /// No description provided for @errSaleNotFound.
  ///
  /// In en, this message translates to:
  /// **'This sale could not be found.'**
  String get errSaleNotFound;

  /// No description provided for @errSaleHasPayments.
  ///
  /// In en, this message translates to:
  /// **'This sale has payments recorded. Delete or change those payments first.'**
  String get errSaleHasPayments;

  /// No description provided for @errSaleTotalBelowPayments.
  ///
  /// In en, this message translates to:
  /// **'The new total is less than what has already been paid or is waiting on cheques for this sale.'**
  String get errSaleTotalBelowPayments;

  /// No description provided for @errCustomerLocked.
  ///
  /// In en, this message translates to:
  /// **'The customer cannot be changed because payments are recorded for this sale.'**
  String get errCustomerLocked;

  /// No description provided for @errLinesRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product.'**
  String get errLinesRequired;

  /// No description provided for @errOverAllocation.
  ///
  /// In en, this message translates to:
  /// **'That is more than this sale still has open, or more than the payment.'**
  String get errOverAllocation;

  /// No description provided for @errUnallocated.
  ///
  /// In en, this message translates to:
  /// **'Part of the payment is not assigned to a sale. Assign it or keep it as customer credit.'**
  String get errUnallocated;

  /// No description provided for @errDuplicateCheque.
  ///
  /// In en, this message translates to:
  /// **'A cheque with this number from this bank is already recorded.'**
  String get errDuplicateCheque;

  /// No description provided for @errChequeDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the cheque number and the bank.'**
  String get errChequeDetailsRequired;

  /// No description provided for @errInvalidConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The confirmed amount must be more than zero and not more than the cheque.'**
  String get errInvalidConfirmed;

  /// No description provided for @errInvalidChequeChange.
  ///
  /// In en, this message translates to:
  /// **'Use \"Confirm Payment\" to mark a cheque as cleared.'**
  String get errInvalidChequeChange;

  /// No description provided for @chooseBank.
  ///
  /// In en, this message translates to:
  /// **'Choose bank'**
  String get chooseBank;

  /// No description provided for @otherBank.
  ///
  /// In en, this message translates to:
  /// **'Other bank'**
  String get otherBank;

  /// No description provided for @otherBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get otherBankName;

  /// No description provided for @goodsPromisedTitle.
  ///
  /// In en, this message translates to:
  /// **'Goods promised (optional)'**
  String get goodsPromisedTitle;

  /// No description provided for @goodsBoughtTitle.
  ///
  /// In en, this message translates to:
  /// **'Goods bought (optional)'**
  String get goodsBoughtTitle;

  /// No description provided for @goodsPromisedHelp.
  ///
  /// In en, this message translates to:
  /// **'What the client has promised to deliver for this advance, and the rate agreed.'**
  String get goodsPromisedHelp;

  /// No description provided for @goodsBoughtHelp.
  ///
  /// In en, this message translates to:
  /// **'What this payment is for. The amount fills in from quantity × rate; you can still type a different amount.'**
  String get goodsBoughtHelp;

  /// No description provided for @promisedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity promised'**
  String get promisedQuantity;

  /// No description provided for @agreedRatePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Agreed rate per {unit}'**
  String agreedRatePerUnit(String unit);

  /// No description provided for @goodsAgreedValue.
  ///
  /// In en, this message translates to:
  /// **'Agreed value of goods'**
  String get goodsAgreedValue;

  /// No description provided for @goodsValue.
  ///
  /// In en, this message translates to:
  /// **'Value of goods'**
  String get goodsValue;

  /// No description provided for @goodsAdvanceLeft.
  ///
  /// In en, this message translates to:
  /// **'Advance {paid}. Still to pay for these goods: {left}.'**
  String goodsAdvanceLeft(String paid, String left);

  /// No description provided for @goodsAdvanceCoversAll.
  ///
  /// In en, this message translates to:
  /// **'The advance covers the whole value of the goods.'**
  String get goodsAdvanceCoversAll;

  /// No description provided for @goodsAdvanceMoreThanValue.
  ///
  /// In en, this message translates to:
  /// **'The advance is {extra} more than the value of the goods.'**
  String goodsAdvanceMoreThanValue(String extra);

  /// No description provided for @goodsNeedBoth.
  ///
  /// In en, this message translates to:
  /// **'Enter both the quantity and the rate, or leave both empty.'**
  String get goodsNeedBoth;

  /// No description provided for @goodsAdvanceLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Still to pay for goods'**
  String get goodsAdvanceLeftLabel;

  /// No description provided for @goodsPromisedShort.
  ///
  /// In en, this message translates to:
  /// **'Promised'**
  String get goodsPromisedShort;

  /// No description provided for @goodsColumn.
  ///
  /// In en, this message translates to:
  /// **'Goods'**
  String get goodsColumn;

  /// No description provided for @errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Details: {detail}'**
  String errorDetails(String detail);

  /// No description provided for @tabReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get tabReceived;

  /// No description provided for @searchReceived.
  ///
  /// In en, this message translates to:
  /// **'Search customer, bank or remarks'**
  String get searchReceived;

  /// No description provided for @receivedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No payments received} =1{1 payment received} other{{count} payments received}}'**
  String receivedCount(int count);

  /// No description provided for @noReceivedInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No payments received in this period.'**
  String get noReceivedInPeriod;

  /// No description provided for @goodsSoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Goods sold'**
  String get goodsSoldTitle;

  /// No description provided for @goodsSoldHelp.
  ///
  /// In en, this message translates to:
  /// **'What the customer bought. Saving records it as a sale with these quantities, and this payment pays for it first.'**
  String get goodsSoldHelp;

  /// No description provided for @noOpenSalesEnterGoods.
  ///
  /// In en, this message translates to:
  /// **'This customer has no unpaid sales. Enter the goods they bought, so the quantity is saved with this payment.'**
  String get noOpenSalesEnterGoods;

  /// No description provided for @addGoodsSold.
  ///
  /// In en, this message translates to:
  /// **'Add goods sold with this payment'**
  String get addGoodsSold;

  /// No description provided for @goodsSoldTotal.
  ///
  /// In en, this message translates to:
  /// **'Goods total: {amount}'**
  String goodsSoldTotal(String amount);

  /// No description provided for @goodsSoldPartPaid.
  ///
  /// In en, this message translates to:
  /// **'This payment pays {paid} of it. Still to receive: {left}.'**
  String goodsSoldPartPaid(String paid, String left);

  /// No description provided for @goodsSoldFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'This payment covers the goods in full.'**
  String get goodsSoldFullyPaid;

  /// No description provided for @goodsSoldRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the goods sold: product, quantity and rate.'**
  String get goodsSoldRequired;

  /// No description provided for @goodsLinesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Choose a product and enter the quantity and rate on every line.'**
  String get goodsLinesIncomplete;

  /// No description provided for @goodsBoughtTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Goods bought'**
  String get goodsBoughtTitleRequired;

  /// No description provided for @goodsPromisedTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Goods promised'**
  String get goodsPromisedTitleRequired;

  /// No description provided for @goodsRequiredForClient.
  ///
  /// In en, this message translates to:
  /// **'Enter the quantity of goods and the rate. They are needed on payments to clients.'**
  String get goodsRequiredForClient;

  /// No description provided for @inWords.
  ///
  /// In en, this message translates to:
  /// **'In words: {words}'**
  String inWords(String words);

  /// No description provided for @displaySection.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get displaySection;

  /// No description provided for @numeralsLabel.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numeralsLabel;

  /// No description provided for @numeralsNepali.
  ///
  /// In en, this message translates to:
  /// **'Nepali १२३'**
  String get numeralsNepali;

  /// No description provided for @numeralsInternational.
  ///
  /// In en, this message translates to:
  /// **'International 123'**
  String get numeralsInternational;

  /// No description provided for @calendarLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates shown first'**
  String get calendarLabel;

  /// No description provided for @calendarBs.
  ///
  /// In en, this message translates to:
  /// **'Bikram Sambat'**
  String get calendarBs;

  /// No description provided for @calendarAd.
  ///
  /// In en, this message translates to:
  /// **'AD'**
  String get calendarAd;

  /// No description provided for @sunMode.
  ///
  /// In en, this message translates to:
  /// **'Sun mode'**
  String get sunMode;

  /// No description provided for @sunModeHelp.
  ///
  /// In en, this message translates to:
  /// **'Whiter page and darker text, easier to read outdoors'**
  String get sunModeHelp;

  /// No description provided for @settledShort.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settledShort;

  /// No description provided for @creditAmount.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}'**
  String creditAmount(String amount);

  /// No description provided for @todaysAccount.
  ///
  /// In en, this message translates to:
  /// **'Today\'s account'**
  String get todaysAccount;

  /// No description provided for @soFar.
  ///
  /// In en, this message translates to:
  /// **'So far'**
  String get soFar;

  /// No description provided for @salesValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Sales (value)'**
  String get salesValueLabel;

  /// No description provided for @salesValueNote.
  ///
  /// In en, this message translates to:
  /// **'Value of goods sold, not money received'**
  String get salesValueNote;

  /// No description provided for @moneyMovementTitle.
  ///
  /// In en, this message translates to:
  /// **'Money movement (confirmed)'**
  String get moneyMovementTitle;

  /// No description provided for @moneyCameIn.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get moneyCameIn;

  /// No description provided for @moneyWentOut.
  ///
  /// In en, this message translates to:
  /// **'Went out'**
  String get moneyWentOut;

  /// No description provided for @netInMinusOut.
  ///
  /// In en, this message translates to:
  /// **'Net (in − out)'**
  String get netInMinusOut;

  /// No description provided for @stillToCome.
  ///
  /// In en, this message translates to:
  /// **'Still to come'**
  String get stillToCome;

  /// No description provided for @customersOweCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Customers owe (1)} other{Customers owe ({count})}}'**
  String customersOweCount(int count);

  /// No description provided for @pendingChequesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pending cheques (1)} other{Pending cheques ({count})}}'**
  String pendingChequesCount(int count);

  /// No description provided for @quickSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get quickSale;

  /// No description provided for @quickReceive.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get quickReceive;

  /// No description provided for @quickExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickExpense;

  /// No description provided for @quickPersonPayment.
  ///
  /// In en, this message translates to:
  /// **'Pay person'**
  String get quickPersonPayment;

  /// No description provided for @displayPreview.
  ///
  /// In en, this message translates to:
  /// **'Looks like: {sample}'**
  String displayPreview(String sample);

  /// No description provided for @attentionNotBackedUp.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get attentionNotBackedUp;

  /// No description provided for @attentionBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get attentionBackupFailed;

  /// No description provided for @attentionBackupPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} not backed up}}'**
  String attentionBackupPending(int count);

  /// No description provided for @attentionChequesDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cheque due} other{{count} cheques due}}'**
  String attentionChequesDue(int count);

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to record?'**
  String get quickActionsTitle;

  /// No description provided for @quickSaleHint.
  ///
  /// In en, this message translates to:
  /// **'Goods sold to a customer'**
  String get quickSaleHint;

  /// No description provided for @quickReceiveHint.
  ///
  /// In en, this message translates to:
  /// **'Cash, cheque or bank from a customer'**
  String get quickReceiveHint;

  /// No description provided for @quickPersonPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Wages, advance or payment for goods'**
  String get quickPersonPaymentHint;

  /// No description provided for @quickExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Diesel, sacks, repairs and other costs'**
  String get quickExpenseHint;

  /// No description provided for @referenceNo.
  ///
  /// In en, this message translates to:
  /// **'Ref. no.'**
  String get referenceNo;

  /// No description provided for @statementOfAccount.
  ///
  /// In en, this message translates to:
  /// **'Statement of account'**
  String get statementOfAccount;

  /// No description provided for @debitSale.
  ///
  /// In en, this message translates to:
  /// **'Debit (sale)'**
  String get debitSale;

  /// No description provided for @creditReceived.
  ///
  /// In en, this message translates to:
  /// **'Credit (received)'**
  String get creditReceived;

  /// No description provided for @balanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get balanceDue;

  /// No description provided for @autoBackupFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic copy on this phone'**
  String get autoBackupFileTitle;

  /// No description provided for @autoBackupFileBody.
  ///
  /// In en, this message translates to:
  /// **'A backup file is saved by itself every day, and when you leave the app after changes, in Download › Business Payment Register. The last 7 days are kept, even if the app is uninstalled. It does not help if the phone is lost: for that, use cloud backup or keep a file somewhere else.'**
  String get autoBackupFileBody;

  /// No description provided for @autoBackupFileLast.
  ///
  /// In en, this message translates to:
  /// **'Last saved: {when}'**
  String autoBackupFileLast(String when);

  /// No description provided for @autoBackupFileNone.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get autoBackupFileNone;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @hideAmountsHelp.
  ///
  /// In en, this message translates to:
  /// **'Shows dots instead of amounts. Entry forms and files you share still show them.'**
  String get hideAmountsHelp;

  /// No description provided for @netToday.
  ///
  /// In en, this message translates to:
  /// **'Net today'**
  String get netToday;

  /// No description provided for @todayDetail.
  ///
  /// In en, this message translates to:
  /// **'Today in detail'**
  String get todayDetail;

  /// No description provided for @collectTitle.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get collectTitle;

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @messageAction.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageAction;

  /// No description provided for @statementAction.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statementAction;

  /// No description provided for @remindAction.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get remindAction;

  /// No description provided for @receivePayment.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get receivePayment;

  /// No description provided for @reminderFor.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {date}, 9 AM'**
  String reminderFor(String date);

  /// No description provided for @reminderRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get reminderRemove;

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {date}'**
  String reminderSaved(String date);

  /// No description provided for @reminderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reminder removed'**
  String get reminderRemoved;

  /// No description provided for @reminderPickDate.
  ///
  /// In en, this message translates to:
  /// **'Remind me on'**
  String get reminderPickDate;

  /// No description provided for @chequeRemindHelp.
  ///
  /// In en, this message translates to:
  /// **'Get a notification to take this cheque to the bank'**
  String get chequeRemindHelp;

  /// No description provided for @phoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number for {name} first.'**
  String phoneNeeded(String name);

  /// No description provided for @noAppForThat.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open that.'**
  String get noAppForThat;

  /// No description provided for @dueMessage.
  ///
  /// In en, this message translates to:
  /// **'Namaste {name}, {amount} is still to be paid to us. Please pay when you can. Thank you.'**
  String dueMessage(String name, String amount);

  /// No description provided for @dueNotifyCustomer.
  ///
  /// In en, this message translates to:
  /// **'Collect from {name}'**
  String dueNotifyCustomer(String name);

  /// No description provided for @dueNotifyCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still owed.'**
  String dueNotifyCustomerBody(String amount);

  /// No description provided for @dueNotifyCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque from {name}'**
  String dueNotifyCheque(String name);

  /// No description provided for @dueNotifyChequeBody.
  ///
  /// In en, this message translates to:
  /// **'{amount}, {bank}. Check whether it can go to the bank.'**
  String dueNotifyChequeBody(String amount, String bank);

  /// No description provided for @dueNotifyHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to see the details.'**
  String get dueNotifyHiddenBody;

  /// No description provided for @dueChannelName.
  ///
  /// In en, this message translates to:
  /// **'Payment and cheque reminders'**
  String get dueChannelName;

  /// No description provided for @dueChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders you set on customers and cheques'**
  String get dueChannelDescription;

  /// No description provided for @paidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Paid so far'**
  String get paidSoFar;

  /// No description provided for @shareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Share receipt'**
  String get shareReceipt;

  /// No description provided for @saleReceipt.
  ///
  /// In en, this message translates to:
  /// **'Sale receipt'**
  String get saleReceipt;

  /// No description provided for @trendHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see its amounts'**
  String get trendHint;

  /// No description provided for @netLabel.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get netLabel;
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
