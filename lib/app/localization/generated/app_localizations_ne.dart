// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'व्यापार भुक्तानी रजिस्टर';

  @override
  String get appShortTitle => 'भुक्तानी रजिस्टर';

  @override
  String get navHome => 'होम';

  @override
  String get navPeople => 'व्यक्ति';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get save => 'सेभ गर्नुहोस्';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get delete => 'मेटाउनुहोस्';

  @override
  String get edit => 'सम्पादन';

  @override
  String get restore => 'फिर्ता ल्याउनुहोस्';

  @override
  String get close => 'बन्द गर्नुहोस्';

  @override
  String get retry => 'फेरि प्रयास';

  @override
  String get undo => 'पूर्ववत्';

  @override
  String get all => 'सबै';

  @override
  String get change => 'बदल्नुहोस्';

  @override
  String get seeAll => 'सबै हेर्नुहोस्';

  @override
  String get continueLabel => 'अगाडि बढ्नुहोस्';

  @override
  String get notNow => 'अहिले होइन';

  @override
  String get optional => 'ऐच्छिक';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'हिजो';

  @override
  String get previous => 'अघिल्लो';

  @override
  String get next => 'अर्को';

  @override
  String get currencySymbol => 'रु.';

  @override
  String get categoryDriver => 'चालक';

  @override
  String get categoryLabour => 'मजदुर';

  @override
  String get categoryClient => 'ग्राहक';

  @override
  String get categoryEmployee => 'कर्मचारी';

  @override
  String get categoryDrivers => 'चालकहरू';

  @override
  String get categoryLabourers => 'मजदुरहरू';

  @override
  String get categoryClients => 'ग्राहकहरू';

  @override
  String get categoryEmployees => 'कर्मचारीहरू';

  @override
  String get allCategories => 'सबै वर्ग';

  @override
  String get typeAdvance => 'पेस्की';

  @override
  String get typeNormal => 'सामान्य';

  @override
  String get typeAdvanceCaps => 'पेस्की';

  @override
  String get typeNormalCaps => 'सामान्य';

  @override
  String get allTypes => 'सबै प्रकार';

  @override
  String get todaysOutgoing => 'आजको कुल खर्च';

  @override
  String get personPayments => 'व्यक्तिलाई भुक्तानी';

  @override
  String get businessExpenses => 'व्यापारिक खर्च';

  @override
  String get totalOutgoing => 'कुल व्यापारिक खर्च';

  @override
  String transactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कारोबार',
      zero: 'कुनै कारोबार छैन',
    );
    return '$_temp0';
  }

  @override
  String paymentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भुक्तानी',
      zero: 'कुनै भुक्तानी छैन',
    );
    return '$_temp0';
  }

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च',
      zero: 'कुनै खर्च छैन',
    );
    return '$_temp0';
  }

  @override
  String get addPayment => 'भुक्तानी थप्नुहोस्';

  @override
  String get addExpense => 'खर्च थप्नुहोस्';

  @override
  String get addPerson => 'व्यक्ति थप्नुहोस्';

  @override
  String get viewPeople => 'व्यक्तिहरू';

  @override
  String get viewHistory => 'इतिहास';

  @override
  String get recentPayments => 'हालका भुक्तानीहरू';

  @override
  String get recentExpenses => 'हालका खर्चहरू';

  @override
  String get paymentsByCategory => 'वर्ग अनुसार भुक्तानी';

  @override
  String get noPaymentsToday => 'आज अहिलेसम्म कुनै भुक्तानी लेखिएको छैन।';

  @override
  String get backupNever => 'तपाईंको रेकर्डको ब्याकअप अझै भएको छैन।';

  @override
  String backupPendingShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परिवर्तनको ब्याकअप बाँकी छ',
    );
    return '$_temp0';
  }

  @override
  String get backupFailedShort => 'पछिल्लो ब्याकअप सफल भएन।';

  @override
  String get backupNow => 'अहिले ब्याकअप गर्नुहोस्';

  @override
  String get peopleTitle => 'व्यक्तिहरू';

  @override
  String get searchPeople => 'नाम वा फोनबाट खोज्नुहोस्';

  @override
  String get showArchived => 'संग्रहित देखाउनुहोस्';

  @override
  String get archivedPeople => 'संग्रहित व्यक्तिहरू';

  @override
  String get noPeopleYet => 'अहिलेसम्म कुनै व्यक्ति थपिएको छैन';

  @override
  String get noPeopleHint =>
      'तपाईंले भुक्तानी गर्ने चालक, मजदुर, ग्राहक र कर्मचारी थप्नुहोस्।';

  @override
  String get noResults => 'खोजसँग मिल्ने केही भेटिएन।';

  @override
  String get noArchivedPeople => 'कुनै संग्रहित व्यक्ति छैन।';

  @override
  String get totalPaid => 'कुल भुक्तानी';

  @override
  String lastPaid(String date) {
    return 'पछिल्लो भुक्तानी $date';
  }

  @override
  String get neverPaid => 'अहिलेसम्म भुक्तानी छैन';

  @override
  String get newPerson => 'नयाँ व्यक्ति';

  @override
  String get editPerson => 'व्यक्ति सम्पादन';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get category => 'वर्ग';

  @override
  String get phone => 'फोन नम्बर';

  @override
  String get address => 'ठेगाना';

  @override
  String get notes => 'टिप्पणी / विवरण';

  @override
  String get savePerson => 'व्यक्ति सेभ गर्नुहोस्';

  @override
  String get nameRequiredError => 'कृपया नाम लेख्नुहोस्।';

  @override
  String get sameNameTitle => 'यही नाम पहिले नै छ';

  @override
  String sameNameWarning(String name) {
    return '$name नामको व्यक्ति पहिले नै सूचीमा हुनुहुन्छ। यसलाई फरक व्यक्तिको रूपमा सेभ गर्ने?';
  }

  @override
  String get saveAnyway => 'जे भए पनि सेभ गर्नुहोस्';

  @override
  String personSaved(String name) {
    return '$name सेभ भयो';
  }

  @override
  String get totalAdvance => 'पेस्की';

  @override
  String get totalNormal => 'सामान्य';

  @override
  String get transactions => 'कारोबार';

  @override
  String get archivedBanner =>
      'यो व्यक्ति संग्रहित हुनुहुन्छ। सूचीमा देखिनुहुन्न, तर सबै रेकर्ड सुरक्षित छन्।';

  @override
  String get filterAllTime => 'सबै समय';

  @override
  String get filterToday => 'आज';

  @override
  String get filterYesterday => 'हिजो';

  @override
  String get filterLast7 => 'पछिल्लो ७ दिन';

  @override
  String get filterThisWeek => 'यो हप्ता';

  @override
  String get filterThisMonth => 'यो महिना';

  @override
  String get filterCustom => 'मिति छान्नुहोस्';

  @override
  String filteredTotal(String amount) {
    return 'यो अवधिको जम्मा: $amount';
  }

  @override
  String get noPaymentsInPeriod => 'यो अवधिमा कुनै भुक्तानी छैन।';

  @override
  String get exportPdf => 'PDF निकाल्नुहोस्';

  @override
  String get exportExcel => 'Excel निकाल्नुहोस्';

  @override
  String get archivePerson => 'व्यक्ति संग्रह गर्नुहोस्';

  @override
  String get unarchivePerson => 'फेरि सक्रिय गर्नुहोस्';

  @override
  String get deletePerson => 'व्यक्ति मेटाउनुहोस्';

  @override
  String personArchived(String name) {
    return '$name संग्रहित भयो';
  }

  @override
  String personUnarchived(String name) {
    return '$name फेरि सक्रिय भयो';
  }

  @override
  String deletePersonTitle(String name) {
    return '$name लाई मेटाउने?';
  }

  @override
  String deletePersonHasPayments(String name, int count, String amount) {
    return '$name लाई $count पटक गरी जम्मा $amount भुक्तानी गरिएको छ। मेटाउँदा व्यक्ति र यी भुक्तानीहरू सबै जम्मा र रिपोर्टबाट हट्नेछन्।\n\nसंग्रह गर्नु सुरक्षित हुन्छ: व्यक्ति लुक्छ तर सबै रेकर्ड गनिइरहन्छ।';
  }

  @override
  String deletePersonNoPayments(String name) {
    return '$name को कुनै भुक्तानी छैन। उहाँलाई मेटाइएका रेकर्डमा सारिनेछ।';
  }

  @override
  String get archiveInstead => 'बरु संग्रह गर्नुहोस् (सिफारिस)';

  @override
  String get deleteWithPayments => 'व्यक्ति र भुक्तानी मेटाउनुहोस्';

  @override
  String typeNameToConfirm(String name) {
    return 'पक्का गर्न नाम लेख्नुहोस्: $name';
  }

  @override
  String personDeleted(String name) {
    return '$name मेटाइयो';
  }

  @override
  String get restoreHint => 'सेटिङ › मेटाइएका रेकर्डबाट फिर्ता ल्याउन सकिन्छ।';

  @override
  String get newPayment => 'नयाँ भुक्तानी';

  @override
  String get editPayment => 'भुक्तानी सम्पादन';

  @override
  String get selectPerson => 'भुक्तानी पाउने';

  @override
  String get tapToChoosePerson => 'कसलाई तिर्नुभयो, छान्न थिच्नुहोस्';

  @override
  String get amount => 'रकम';

  @override
  String get invalidAmountError => '० भन्दा बढी रकम लेख्नुहोस्।';

  @override
  String get paymentType => 'भुक्तानीको प्रकार';

  @override
  String get purpose => 'प्रयोजन';

  @override
  String get purposeHint => 'यो भुक्तानी केका लागि हो?';

  @override
  String get purposeRequiredError => 'यो भुक्तानी केका लागि हो, लेख्नुहोस्।';

  @override
  String get remarks => 'कैफियत';

  @override
  String get remarksHint => 'ऐच्छिक, जस्तै: नगद दिइयो';

  @override
  String get date => 'मिति';

  @override
  String get savePayment => 'भुक्तानी सेभ गर्नुहोस्';

  @override
  String get saveChanges => 'परिवर्तन सेभ गर्नुहोस्';

  @override
  String paymentSaved(String amount, String name) {
    return 'सेभ भयो: $name लाई $amount';
  }

  @override
  String get paymentUpdated => 'भुक्तानी अद्यावधिक भयो';

  @override
  String get duplicateTitle => 'दोहोरो हुन सक्छ';

  @override
  String duplicatePaymentWarning(String amount, String name) {
    return '$name लाई $amount को भुक्तानी भर्खरै सेभ भएको छ। अर्को पनि सेभ गर्ने?';
  }

  @override
  String get saveAgain => 'फेरि सेभ गर्नुहोस्';

  @override
  String get choosePersonFirst => 'कसलाई तिर्नुभयो, छान्नुहोस्।';

  @override
  String get purposeDailyWages => 'दैनिक ज्याला';

  @override
  String get purposeSalary => 'तलब';

  @override
  String get purposeTravel => 'यात्रा खर्च';

  @override
  String get purposeFuel => 'डिजेल / इन्धन';

  @override
  String get purposeFood => 'खाना खर्च';

  @override
  String get purposeLoading => 'लोडिङ / अनलोडिङ';

  @override
  String get purposeTransport => 'ढुवानी खर्च';

  @override
  String get purposeMaterial => 'सामग्री खरिद';

  @override
  String get purposeAdvance => 'पेस्की भुक्तानी';

  @override
  String get purposeOther => 'अन्य';

  @override
  String get choosePerson => 'कसलाई तिर्नुभयो?';

  @override
  String get recentPeople => 'हालै';

  @override
  String get allPeople => 'सबै जना';

  @override
  String get addNewPerson => 'नयाँ व्यक्ति थप्नुहोस्';

  @override
  String get paymentDetails => 'भुक्तानी विवरण';

  @override
  String get paidTo => 'भुक्तानी पाउने';

  @override
  String get time => 'समय';

  @override
  String get recordedAt => 'लेखिएको';

  @override
  String get lastEdited => 'पछिल्लो सम्पादन';

  @override
  String get backupStatus => 'ब्याकअप';

  @override
  String get backedUp => 'ब्याकअप भयो';

  @override
  String get notBackedUp => 'ब्याकअप बाँकी';

  @override
  String get deletePaymentTitle => 'यो भुक्तानी मेटाउने?';

  @override
  String get deletePaymentMessage =>
      'यो सबै जम्मा र रिपोर्टबाट हट्नेछ। सेटिङ › मेटाइएका रेकर्डबाट फिर्ता ल्याउन सकिन्छ।';

  @override
  String get paymentDeleted => 'भुक्तानी मेटाइयो';

  @override
  String get recordNotFound => 'यो रेकर्ड अब छैन।';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String get tabPayments => 'भुक्तानी';

  @override
  String get tabExpenses => 'खर्च';

  @override
  String get searchPayments => 'नाम, प्रयोजन वा कैफियत खोज्नुहोस्';

  @override
  String get searchExpenses => 'विवरण, पसल वा कैफियत खोज्नुहोस्';

  @override
  String get filterDate => 'मिति';

  @override
  String get filterCategory => 'वर्ग';

  @override
  String get filterType => 'प्रकार';

  @override
  String get filterPerson => 'व्यक्ति';

  @override
  String get filterVendor => 'पसल';

  @override
  String get everyone => 'सबै जना';

  @override
  String get allVendors => 'सबै पसल';

  @override
  String get clearFilters => 'फिल्टर हटाउनुहोस्';

  @override
  String get noPaymentsFound => 'कुनै भुक्तानी भेटिएन';

  @override
  String get noExpensesFound => 'कुनै खर्च भेटिएन';

  @override
  String get export => 'निकाल्नुहोस्';

  @override
  String get reportsTitle => 'रिपोर्ट';

  @override
  String get periodDay => 'दैनिक';

  @override
  String get periodWeek => 'साप्ताहिक';

  @override
  String get periodMonth => 'मासिक';

  @override
  String get advanceVsNormal => 'पेस्की र सामान्य';

  @override
  String get byCategory => 'वर्ग अनुसार';

  @override
  String get dailyBreakdown => 'दैनिक विवरण';

  @override
  String get highestPaymentDays => 'सबैभन्दा धेरै भुक्तानी भएका दिन';

  @override
  String get noDataForPeriod => 'यो अवधिमा केही लेखिएको छैन।';

  @override
  String get personReport => 'एक व्यक्तिको रिपोर्ट';

  @override
  String weekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get newExpense => 'नयाँ खर्च';

  @override
  String get editExpense => 'खर्च सम्पादन';

  @override
  String get expenseCategory => 'वर्ग';

  @override
  String get chooseCategoryFirst => 'कृपया वर्ग छान्नुहोस्।';

  @override
  String get description => 'विवरण';

  @override
  String get descriptionHint => 'के किन्नुभयो वा केको खर्च?';

  @override
  String get descriptionRequiredError => 'खर्चको विवरण लेख्नुहोस्।';

  @override
  String get vendor => 'पसल / विक्रेता';

  @override
  String get saveExpense => 'खर्च सेभ गर्नुहोस्';

  @override
  String expenseSaved(String amount, String category) {
    return 'सेभ भयो: $category मा $amount';
  }

  @override
  String get expenseUpdated => 'खर्च अद्यावधिक भयो';

  @override
  String duplicateExpenseWarning(String amount, String category) {
    return '$category मा $amount को खर्च भर्खरै सेभ भएको छ। अर्को पनि सेभ गर्ने?';
  }

  @override
  String get expenseDetails => 'खर्च विवरण';

  @override
  String get deleteExpenseTitle => 'यो खर्च मेटाउने?';

  @override
  String get deleteExpenseMessage =>
      'यो सबै जम्मा र रिपोर्टबाट हट्नेछ। सेटिङ › मेटाइएका रेकर्डबाट फिर्ता ल्याउन सकिन्छ।';

  @override
  String get expenseDeleted => 'खर्च मेटाइयो';

  @override
  String get manageCategories => 'व्यवस्थापन';

  @override
  String get expenseCatFuel => 'इन्धन (पेट्रोल / डिजेल)';

  @override
  String get expenseCatPackaging => 'बोरा र प्याकेजिङ';

  @override
  String get expenseCatFood => 'खाना र खाजा';

  @override
  String get expenseCatTransport => 'ढुवानी';

  @override
  String get expenseCatVehicle => 'गाडी मर्मत';

  @override
  String get expenseCatMaterials => 'व्यापारिक सामग्री';

  @override
  String get expenseCatOther => 'अन्य';

  @override
  String get suggestPetrol => 'पेट्रोल';

  @override
  String get suggestDiesel => 'डिजेल';

  @override
  String get suggestSacks => 'बोरा';

  @override
  String get suggestPlasticBags => 'प्लास्टिक झोला';

  @override
  String get suggestRope => 'डोरी / सुतली';

  @override
  String get suggestTea => 'चिया र खाजा';

  @override
  String get suggestLunch => 'खाना';

  @override
  String get suggestWater => 'पिउने पानी';

  @override
  String get suggestTruckRent => 'ट्रक भाडा';

  @override
  String get suggestTractorRent => 'ट्र्याक्टर भाडा';

  @override
  String get suggestBusFare => 'बस भाडा';

  @override
  String get suggestTyre => 'टायर मर्मत';

  @override
  String get suggestEngineOil => 'इन्जिन मोबिल';

  @override
  String get suggestServicing => 'सर्भिसिङ';

  @override
  String get suggestTools => 'औजार';

  @override
  String get suggestStationery => 'स्टेसनरी';

  @override
  String get expenseCategoriesTitle => 'खर्चका वर्गहरू';

  @override
  String get addCategory => 'वर्ग थप्नुहोस्';

  @override
  String get editCategory => 'वर्ग सम्पादन';

  @override
  String get categoryName => 'वर्गको नाम';

  @override
  String get icon => 'चिन्ह';

  @override
  String get builtIn => 'पूर्वनिर्धारित';

  @override
  String get hidden => 'लुकाइएको';

  @override
  String get hideCategory => 'लुकाउनुहोस्';

  @override
  String get showCategory => 'देखाउनुहोस्';

  @override
  String get categoryInUseMessage =>
      'यो वर्गमा खर्च लेखिएको छ, त्यसैले मेटाउन मिल्दैन। बरु लुकाउन सक्नुहुन्छ; यसको इतिहास रिपोर्टमा रहिरहन्छ।';

  @override
  String get deleteCategoryTitle => 'यो वर्ग मेटाउने?';

  @override
  String get categoryHiddenNote => 'लुकाइएका वर्गहरू खर्च थप्दा देखिँदैनन्।';

  @override
  String get settingsTitle => 'सेटिङ';

  @override
  String get language => 'भाषा';

  @override
  String get reminderSection => 'साँझको सम्झना';

  @override
  String get dailyReminder => 'दैनिक भुक्तानी सारांश';

  @override
  String get reminderTime => 'सम्झनाको समय';

  @override
  String get reminderDescription =>
      'इन्टरनेट नभए पनि हरेक साँझ आजको जम्मा थाहा पाउनुहोस्।';

  @override
  String get notificationsBlocked =>
      'यो एपका सूचनाहरू बन्द छन्। खोल्न यहाँ थिच्नुहोस्।';

  @override
  String get sendTestReminder => 'आजको सारांश अहिले देखाउनुहोस्';

  @override
  String get securitySection => 'सुरक्षा';

  @override
  String get appPin => 'एप PIN';

  @override
  String get appPinOn => 'खुला: एप खोल्न PIN चाहिन्छ';

  @override
  String get appPinOff => 'बन्द';

  @override
  String get setPin => 'PIN राख्नुहोस्';

  @override
  String get changePin => 'PIN बदल्नुहोस्';

  @override
  String get removePin => 'PIN हटाउनुहोस्';

  @override
  String get fingerprintUnlock => 'औंठाछापले खोल्नुहोस्';

  @override
  String get fingerprintNeedsPin => 'पहिले PIN राख्नुहोस्।';

  @override
  String get fingerprintUnavailable => 'यो फोनमा औंठाछाप सेट गरिएको छैन।';

  @override
  String get backupSection => 'ब्याकअप र पुनर्स्थापना';

  @override
  String get dataSection => 'रेकर्ड';

  @override
  String get deletedRecords => 'मेटाइएका रेकर्ड';

  @override
  String get about => 'बारेमा';

  @override
  String get aboutText =>
      'सबै रेकर्ड यही फोनमा राखिन्छन् र इन्टरनेटबिना चल्छन्। फोन हराए वा बिग्रिए पनि केही नगुमोस् भनेर नियमित ब्याकअप गर्नुहोस्।';

  @override
  String version(String version) {
    return 'संस्करण $version';
  }

  @override
  String get enterPin => 'आफ्नो PIN लेख्नुहोस्';

  @override
  String get createPin => '४ अङ्कको PIN बनाउनुहोस्';

  @override
  String get confirmPin => 'उही PIN फेरि लेख्नुहोस्';

  @override
  String get currentPin => 'हालको PIN लेख्नुहोस्';

  @override
  String get pinMismatch => 'PIN मिलेन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get wrongPin => 'गलत PIN';

  @override
  String tooManyAttempts(int seconds) {
    return 'धेरै पटक गलत भयो। $seconds सेकेन्डपछि फेरि प्रयास गर्नुहोस्।';
  }

  @override
  String get useFingerprint => 'औंठाछाप प्रयोग गर्नुहोस्';

  @override
  String get pinSet => 'PIN राखियो';

  @override
  String get pinRemoved => 'PIN हटाइयो';

  @override
  String get unlockReason => 'व्यापार भुक्तानी रजिस्टर खोल्नुहोस्';

  @override
  String get forgotPinHint =>
      'PIN बिर्सनुभयो? औंठाछाप खुला छ भने त्यसबाट खोल्नुहोस्। नत्र एप फेरि इन्स्टल गरी ब्याकअपबाट रेकर्ड फिर्ता ल्याउनुपर्छ।';

  @override
  String get backupTitle => 'ब्याकअप र पुनर्स्थापना';

  @override
  String get backupAllSafe => 'सबै रेकर्डको ब्याकअप भएको छ';

  @override
  String lastBackupAt(String when) {
    return 'पछिल्लो ब्याकअप: $when';
  }

  @override
  String get neverBackedUp => 'क्लाउडमा अझै ब्याकअप भएको छैन';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परिवर्तनको ब्याकअप बाँकी',
    );
    return '$_temp0';
  }

  @override
  String lastBackupFailed(String reason) {
    return 'पछिल्लो ब्याकअप असफल: $reason';
  }

  @override
  String get errorOffline => 'इन्टरनेट जडान छैन';

  @override
  String get errorSignedOut => 'कृपया फेरि साइन इन गर्नुहोस्';

  @override
  String get errorServer => 'क्लाउड सर्भरले अनुरोध अस्वीकार गर्‍यो';

  @override
  String get errorIntegrity => 'क्लाउडको केही डाटा सुरक्षा जाँचमा पास भएन';

  @override
  String get errorUnknown => 'अप्रत्याशित त्रुटि';

  @override
  String get cloudBackup => 'क्लाउड ब्याकअप';

  @override
  String get cloudNotConfigured =>
      'यो एपमा क्लाउड ब्याकअप सेट गरिएको छैन। सुरक्षित प्रति राख्न तलको ब्याकअप फाइल प्रयोग गर्नुहोस्।';

  @override
  String get signInToBackup =>
      'रेकर्ड क्लाउडमा ब्याकअप गर्न साइन इन गर्नुहोस्। नयाँ फोनमा उही खाताबाट साइन इन गरी रेकर्ड फिर्ता ल्याउन सकिन्छ।';

  @override
  String get email => 'इमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get signIn => 'साइन इन';

  @override
  String get createAccount => 'खाता बनाउनुहोस्';

  @override
  String get signOut => 'साइन आउट';

  @override
  String signedInAs(String email) {
    return '$email बाट साइन इन';
  }

  @override
  String get passwordTooShort => 'पासवर्ड कम्तीमा ८ अक्षरको हुनुपर्छ।';

  @override
  String get invalidEmail => 'सही इमेल ठेगाना लेख्नुहोस्।';

  @override
  String get accountCreated =>
      'खाता बन्यो। सोधिएमा इमेल पुष्टि गरी साइन इन गर्नुहोस्।';

  @override
  String signInFailed(String reason) {
    return 'साइन इन हुन सकेन: $reason';
  }

  @override
  String get autoBackup => 'स्वचालित ब्याकअप';

  @override
  String get autoBackupDescription => 'इन्टरनेट हुँदा आफैं ब्याकअप गर्छ।';

  @override
  String get restoreFromCloud => 'क्लाउडबाट फिर्ता ल्याउनुहोस्';

  @override
  String get restoreFromCloudMessage =>
      'क्लाउड ब्याकअपका रेकर्ड यो फोनमा थपिनेछन्। हरेक रेकर्डको सबैभन्दा नयाँ प्रति राखिन्छ, त्यसैले यो फोनको नयाँ डाटा कहिल्यै हट्दैन।';

  @override
  String get backupSucceeded => 'ब्याकअप सम्पन्न भयो';

  @override
  String restoreSucceeded(int count) {
    return 'पुनर्स्थापना सम्पन्न: $count रेकर्ड थपिए वा अद्यावधिक भए';
  }

  @override
  String get backingUp => 'ब्याकअप हुँदैछ…';

  @override
  String get localBackup => 'ब्याकअप फाइल';

  @override
  String get localBackupDescription =>
      'सबै रेकर्डको पूरा प्रति फाइलमा सेभ गर्नुहोस्। Google Drive, कम्प्युटर वा पेन ड्राइभमा राख्नुहोस्।';

  @override
  String get saveBackupFile => 'ब्याकअप फाइल सेभ गर्नुहोस्';

  @override
  String get shareBackupFile => 'ब्याकअप फाइल पठाउनुहोस्';

  @override
  String get restoreFromFile => 'फाइलबाट फिर्ता ल्याउनुहोस्';

  @override
  String get backupFileSaved => 'ब्याकअप फाइल सेभ भयो';

  @override
  String lastFileBackup(String when) {
    return 'पछिल्लो ब्याकअप फाइल: $when';
  }

  @override
  String get restoreFileTitle => 'यो ब्याकअप फिर्ता ल्याउने?';

  @override
  String restoreFileSummary(
    String date,
    int people,
    int payments,
    int expenses,
  ) {
    return '$date को ब्याकअप\n$people व्यक्ति · $payments भुक्तानी · $expenses खर्च\n\nरेकर्डहरू मिलाइन्छन्: हरेक रेकर्डको सबैभन्दा नयाँ प्रति राखिन्छ। यो फोनबाट केही मेटिँदैन।';
  }

  @override
  String get backupErrorNotABackup =>
      'यो फाइल भुक्तानी रजिस्टरको ब्याकअप होइन।';

  @override
  String get backupErrorNewerVersion =>
      'यो ब्याकअप एपको नयाँ संस्करणले बनाएको हो। पहिले एप अपडेट गर्नुहोस्।';

  @override
  String get backupErrorChecksum =>
      'यो ब्याकअप फाइल बिग्रेको वा बदलिएको छ। सुरक्षित रूपमा फिर्ता ल्याउन मिल्दैन।';

  @override
  String get backupErrorInvalid =>
      'यो ब्याकअप फाइलमा गलत रेकर्ड छन्। केही पनि फिर्ता ल्याइएन।';

  @override
  String get restoreErrorIntegrity =>
      'यो ब्याकअपमा नभएका रेकर्डको सन्दर्भ छ। केही पनि फिर्ता ल्याइएन।';

  @override
  String get deletedRecordsTitle => 'मेटाइएका रेकर्ड';

  @override
  String get deletedRecordsHint =>
      'मेटाइएका कुरा फिर्ता ल्याउन मिल्ने गरी यहाँ राखिन्छन्। यिनीहरू कुनै जम्मामा गनिँदैनन्।';

  @override
  String get nothingDeleted => 'केही पनि मेटाइएको छैन।';

  @override
  String deletedOn(String date) {
    return '$date मा मेटाइयो';
  }

  @override
  String get restored => 'फिर्ता ल्याइयो';

  @override
  String get restorePersonFirst =>
      'यो व्यक्ति मेटाइएको छ। पहिले व्यक्तिलाई फिर्ता ल्याउनुहोस् (यहीँको व्यक्ति ट्याबबाट)।';

  @override
  String get welcomeTitle => 'स्वागत छ';

  @override
  String get chooseLanguage => 'आफ्नो भाषा छान्नुहोस्';

  @override
  String get remindersIntroTitle => 'साँझको सारांश';

  @override
  String get remindersIntroBody =>
      'हरेक साँझ ८:०० बजे दिनभरको भुक्तानी र खर्चको सारांश आउनेछ, ताकि केही नछुटोस्।';

  @override
  String get allowNotifications => 'सूचना अनुमति दिनुहोस्';

  @override
  String get getStarted => 'सुरु गर्नुहोस्';

  @override
  String get reminderTitle => 'आजको भुक्तानी सारांश';

  @override
  String get reminderChannelName => 'दैनिक सारांश';

  @override
  String get reminderChannelDescription => 'भुक्तानी र खर्चको साँझको सारांश';

  @override
  String reminderTotalOutgoing(String amount) {
    return 'कुल खर्च: $amount';
  }

  @override
  String reminderPayments(String amount) {
    return 'व्यक्तिलाई भुक्तानी: $amount';
  }

  @override
  String reminderExpenses(String amount) {
    return 'व्यापारिक खर्च: $amount';
  }

  @override
  String reminderRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कारोबार लेखिए।',
    );
    return '$_temp0';
  }

  @override
  String get reminderEmpty =>
      'आज कुनै भुक्तानी वा खर्च लेखिएको छैन। आजका सबै भुक्तानी लेखिए कि लेखिएनन्, कृपया जाँच गर्नुहोस्।';

  @override
  String get preparingFile => 'फाइल तयार हुँदैछ…';

  @override
  String get exportFailed => 'फाइल बनाउन सकिएन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get errorGeneric => 'केही गडबड भयो। फेरि प्रयास गर्नुहोस्।';

  @override
  String get errorPersonDeleted =>
      'यो व्यक्ति मेटाइएको छ। पहिले फिर्ता ल्याउनुहोस्।';

  @override
  String get errorCategoryMissing => 'यो वर्ग अब उपलब्ध छैन।';

  @override
  String get navSales => 'बिक्री';

  @override
  String get salesTitle => 'बिक्री';

  @override
  String get tabSales => 'बिक्री';

  @override
  String get tabCustomers => 'ग्राहक';

  @override
  String get tabCheques => 'चेक';

  @override
  String get add => 'थप्नुहोस्';

  @override
  String get archived => 'संग्रहित';

  @override
  String get status => 'स्थिति';

  @override
  String get method => 'तरिका';

  @override
  String get customer => 'ग्राहक';

  @override
  String get product => 'उत्पादन';

  @override
  String get quantity => 'परिमाण';

  @override
  String get rate => 'दर';

  @override
  String get unit => 'एकाइ';

  @override
  String get notYet => 'अझै भएको छैन';

  @override
  String get noMatches => 'केही मिलेन।';

  @override
  String get productsTitle => 'उत्पादनहरू';

  @override
  String get productsHelp =>
      'तपाईंले बेच्ने उत्पादनहरू। नयाँ बिक्रीबाट लुकाउन उत्पादन संग्रह गर्नुहोस्; पुराना बिक्रीमा यो रहन्छ।';

  @override
  String get addProduct => 'उत्पादन थप्नुहोस्';

  @override
  String get editProduct => 'उत्पादन सम्पादन';

  @override
  String get productName => 'उत्पादनको नाम';

  @override
  String productSaved(String name) {
    return '$name सेभ भयो';
  }

  @override
  String productArchived(String name) {
    return '$name संग्रहित भयो';
  }

  @override
  String productActiveAgain(String name) {
    return '$name फेरि सक्रिय भयो';
  }

  @override
  String get archiveProduct => 'उत्पादन संग्रह गर्नुहोस्';

  @override
  String get unarchiveProduct => 'फेरि सक्रिय बनाउनुहोस्';

  @override
  String defaultUnitIs(String unit) {
    return 'सामान्य एकाइ: $unit';
  }

  @override
  String get manageProducts => 'व्यवस्थापन';

  @override
  String get chooseProduct => 'उत्पादन छान्नुहोस्';

  @override
  String get productPaddy => 'धान';

  @override
  String get productMaize => 'मकै';

  @override
  String get productJute => 'जुट';

  @override
  String get productWheat => 'गहुँ';

  @override
  String get productRice => 'चामल';

  @override
  String get unitKg => 'केजी';

  @override
  String get unitQuintal => 'क्विन्टल';

  @override
  String get unitMetricTon => 'मेट्रिक टन';

  @override
  String get unitSack => 'बोरा';

  @override
  String get chooseUnit => 'एकाइ छान्नुहोस्';

  @override
  String get otherUnit => 'अन्य एकाइ';

  @override
  String get otherUnitHint => 'जस्तै: भारी, ड्रम';

  @override
  String get useUnit => 'प्रयोग';

  @override
  String get noUnitConversion =>
      'एकाइहरूबीच परिमाण कहिल्यै रूपान्तरण गरिँदैन। प्रत्येक एकाइ तपाईंले लेखेकै रूपमा रहन्छ।';

  @override
  String get productReport => 'उत्पादन रिपोर्ट';

  @override
  String get addCustomer => 'ग्राहक थप्नुहोस्';

  @override
  String get addNewCustomer => 'नयाँ ग्राहक';

  @override
  String get newCustomer => 'नयाँ ग्राहक';

  @override
  String get editCustomer => 'ग्राहक सम्पादन';

  @override
  String get customerName => 'ग्राहक / व्यवसायको नाम';

  @override
  String get contactPerson => 'सम्पर्क व्यक्ति';

  @override
  String get saveCustomer => 'ग्राहक सेभ गर्नुहोस्';

  @override
  String customerSaved(String name) {
    return '$name सेभ भयो';
  }

  @override
  String get customerUpdated => 'ग्राहकको विवरण अद्यावधिक भयो';

  @override
  String get chooseCustomer => 'ग्राहक छान्नुहोस्';

  @override
  String get chooseCustomerFirst => 'कृपया ग्राहक छान्नुहोस्।';

  @override
  String get tapToChooseCustomer => 'ग्राहक छान्न थिच्नुहोस्';

  @override
  String get searchCustomers => 'नाम, सम्पर्क व्यक्ति वा फोनबाट खोज्नुहोस्';

  @override
  String get noCustomersYet => 'अहिलेसम्म कुनै ग्राहक छैन';

  @override
  String get noCustomersYetHelp =>
      'तपाईंले बिक्री गर्ने व्यक्ति र व्यवसायहरू थप्नुहोस्।';

  @override
  String customersOweTotal(String amount) {
    return 'ग्राहकहरूले तपाईंलाई $amount तिर्न बाँकी छ';
  }

  @override
  String get customersOweShort => 'ग्राहकले तिर्न बाँकी';

  @override
  String customerSince(String date) {
    return '$date देखि ग्राहक';
  }

  @override
  String customerArchived(String name) {
    return '$name संग्रहित भयो';
  }

  @override
  String customerActiveAgain(String name) {
    return '$name फेरि सक्रिय भयो';
  }

  @override
  String customerDeleted(String name) {
    return '$name मेटाइयो';
  }

  @override
  String get customerArchivedBanner =>
      'यो ग्राहक संग्रहित छ। नयाँ बिक्री थप्न मिल्दैन तर सबै रेकर्ड सुरक्षित छन्।';

  @override
  String get archiveCustomer => 'ग्राहक संग्रह गर्नुहोस्';

  @override
  String get unarchiveCustomer => 'सक्रिय बनाउनुहोस्';

  @override
  String get deleteCustomer => 'ग्राहक मेटाउनुहोस्';

  @override
  String deleteCustomerTitle(String name) {
    return '$name मेटाउने?';
  }

  @override
  String get deleteCustomerMessage =>
      'यो ग्राहकको कुनै बिक्री वा भुक्तानी छैन। मेटाएपछि \"मेटाइएका रेकर्ड\" बाट फर्काउन सकिन्छ।';

  @override
  String get cannotDeleteCustomerTitle => 'यो ग्राहक मेटाउन मिल्दैन';

  @override
  String cannotDeleteCustomerMessage(String name) {
    return '$name को बिक्री वा भुक्तानी छन्, त्यसैले मेटाउन मिल्दैन। बरु संग्रह गर्नुहोस्: सूचीबाट हट्छन् तर सबै रेकर्ड सुरक्षित रहन्छ।';
  }

  @override
  String get customerLedger => 'ग्राहकको खाता';

  @override
  String get customerCredit => 'ग्राहकको जम्मा रकम (क्रेडिट)';

  @override
  String get totalSales => 'कुल बिक्री';

  @override
  String get productsBought => 'किनेका उत्पादन';

  @override
  String get salesHistory => 'बिक्रीको इतिहास';

  @override
  String get paymentsReceivedHistory => 'प्राप्त भुक्तानी';

  @override
  String get noIncomingYet => 'अहिलेसम्म कुनै भुक्तानी प्राप्त भएको छैन।';

  @override
  String get recordSale => 'उत्पादन बिक्री दर्ता';

  @override
  String get newSale => 'नयाँ बिक्री';

  @override
  String get editSale => 'बिक्री सम्पादन';

  @override
  String get saleDetails => 'बिक्री';

  @override
  String get productsSold => 'बेचिएका उत्पादन';

  @override
  String get addAnotherProduct => 'अर्को उत्पादन थप्नुहोस्';

  @override
  String get removeLine => 'यो उत्पादन हटाउनुहोस्';

  @override
  String ratePerUnit(String unit) {
    return 'प्रति $unit दर';
  }

  @override
  String get lineTotal => 'यो पङ्क्तिको जम्मा';

  @override
  String get grandTotal => 'कुल जम्मा';

  @override
  String get invalidQuantityError => 'परिमाण लेख्नुहोस्।';

  @override
  String get saveSale => 'बिक्री सेभ गर्नुहोस्';

  @override
  String saleSaved(String total) {
    return '$total को बिक्री सेभ भयो';
  }

  @override
  String get saleUpdated => 'बिक्री अद्यावधिक भयो';

  @override
  String get saleSavedTitle => 'बिक्री सेभ भयो';

  @override
  String recordPaymentNowQuestion(String total) {
    return '$total को बिक्री सेभ भयो। अहिले यसको भुक्तानी वा चेक दर्ता गर्ने?';
  }

  @override
  String get recordPaymentOrCheque => 'भुक्तानी / चेक दर्ता गर्नुहोस्';

  @override
  String get saleTotal => 'बिक्रीको जम्मा';

  @override
  String saleOf(String amount) {
    return '$amount को बिक्री';
  }

  @override
  String get customerLockedNote =>
      'यो बिक्रीमा भुक्तानी दर्ता भएकाले ग्राहक परिवर्तन गर्न मिल्दैन।';

  @override
  String get deleteSale => 'बिक्री मेटाउनुहोस्';

  @override
  String get deleteSaleTitle => 'यो बिक्री मेटाउने?';

  @override
  String deleteSaleMessage(String name, String amount) {
    return '$name लाई गरिएको $amount को बिक्री मेटाउने? \"मेटाइएका रेकर्ड\" बाट फर्काउन सकिन्छ।';
  }

  @override
  String get saleDeleted => 'बिक्री मेटाइयो';

  @override
  String get searchSales => 'ग्राहक, उत्पादन वा टिप्पणी खोज्नुहोस्';

  @override
  String get noSalesYet => 'अहिलेसम्म कुनै बिक्री छैन';

  @override
  String get noSalesYetHelp =>
      'पहिलो बिक्री दर्ता गर्न \"थप्नुहोस्\" थिच्नुहोस्।';

  @override
  String get noSalesInPeriod => 'यस अवधिमा कुनै बिक्री छैन।';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिक्री',
      one: '१ बिक्री',
      zero: 'कुनै बिक्री छैन',
    );
    return '$_temp0';
  }

  @override
  String get fullyPaid => 'भुक्तानी भयो';

  @override
  String owedAmount(String amount) {
    return 'बाँकी $amount';
  }

  @override
  String chequeWaitingAmount(String amount) {
    return 'चेक पर्खाइमा: $amount';
  }

  @override
  String get paymentsForThisSale => 'यो बिक्रीको भुक्तानी';

  @override
  String get noPaymentsForSale =>
      'यो बिक्रीको कुनै भुक्तानी अहिलेसम्म दर्ता भएको छैन।';

  @override
  String get paidConfirmed => 'तिरिएको (पुष्टि भएको)';

  @override
  String get pendingCheques => 'पर्खाइमा रहेका चेक';

  @override
  String get stillOwed => 'लिन बाँकी';

  @override
  String get pendingNotMoneyNote =>
      'पर्खाइमा रहेका चेक अहिले पैसा होइनन् र तिर्न बाँकी रकम घटाउँदैनन्।';

  @override
  String get recordIncomingPayment => 'प्राप्त भुक्तानी दर्ता';

  @override
  String get newIncomingPayment => 'भुक्तानी प्राप्त';

  @override
  String get incomingPaymentTitle => 'प्राप्त भुक्तानी';

  @override
  String get howPaid => 'कसरी तिरे?';

  @override
  String get methodCheque => 'चेक';

  @override
  String get methodCash => 'नगद';

  @override
  String get methodBankTransfer => 'बैंक ट्रान्सफर';

  @override
  String get methodOther => 'अन्य';

  @override
  String get paymentDate => 'भुक्तानी मिति';

  @override
  String get saveIncomingPayment => 'भुक्तानी सेभ गर्नुहोस्';

  @override
  String get saveCheque => 'चेक सेभ गर्नुहोस्';

  @override
  String incomingSaved(String amount, String name) {
    return '$name बाट $amount प्राप्त भयो';
  }

  @override
  String chequeSaved(String amount, String name) {
    return '$name को $amount को चेक सेभ भयो। क्लियर नभएसम्म पैसाको रूपमा गनिँदैन।';
  }

  @override
  String get whatDoesThisSettle => 'यसले कुन बिक्री तिर्छ?';

  @override
  String get allocationHelp =>
      'यो भुक्तानीको कति रकम कुन बिक्रीमा जान्छ लेख्नुहोस्।';

  @override
  String get fillAutomatically => 'आफैं भर्नुहोस्';

  @override
  String get noOpenSales =>
      'यो ग्राहकको तिर्न बाँकी बिक्री छैन। भुक्तानी ग्राहकको जम्मा रकम (क्रेडिट) मा मात्र राख्न सकिन्छ।';

  @override
  String canTakeUpTo(String amount) {
    return '$amount सम्म लिन सक्छ';
  }

  @override
  String get tooMuch => 'धेरै भयो';

  @override
  String allocatedOfTotal(String allocated, String total) {
    return '$total मध्ये $allocated तिर्दै';
  }

  @override
  String unallocatedAmount(String amount) {
    return '$amount कुनै बिक्रीमा बाँडिएको छैन';
  }

  @override
  String get keepAsCredit =>
      'बाँकी रकम ग्राहकको जम्मा रकम (क्रेडिट) राख्नुहोस्';

  @override
  String get keepAsCreditHelp =>
      'ग्राहकले छानिएका बिक्रीभन्दा बढी तिर्नुभयो। पछिको बिक्रीमा यो प्रयोग गर्न सकिन्छ।';

  @override
  String get errorOverAllocated => 'भुक्तानी रकमभन्दा बढी बाँडिएको छ।';

  @override
  String errorUnallocated(String amount) {
    return '$amount कुनै बिक्रीमा बाँडिएको छैन। बाँड्नुहोस्, वा \"बाँकी रकम ग्राहकको जम्मा रकम राख्नुहोस्\" खोल्नुहोस्।';
  }

  @override
  String get thisPaymentSettles => 'यो भुक्तानीले तिर्छ';

  @override
  String get settlesNothing => 'यो भुक्तानी कुनै बिक्रीमा बाँडिएको छैन।';

  @override
  String allocationEditHelp(String amount) {
    return '$amount को यो भुक्तानीले कुन बिक्रीहरू तिर्छ छान्नुहोस्।';
  }

  @override
  String get allocationUpdated =>
      'यो भुक्तानीले के तिर्छ भन्ने अद्यावधिक गरियो।';

  @override
  String paymentKeptAsCredit(String amount) {
    return 'यो भुक्तानीको $amount ग्राहकको जम्मा रकम (क्रेडिट) मा राखिएको छ।';
  }

  @override
  String get deleteIncomingTitle => 'यो भुक्तानी मेटाउने?';

  @override
  String deleteIncomingMessage(String amount) {
    return 'यसले $amount को भुक्तानीलाई सबै जोडबाट हटाउँछ। रेकर्ड सुरक्षित रहन्छ र फर्काउन सकिन्छ।';
  }

  @override
  String get incomingDeleted => 'भुक्तानी मेटाइयो';

  @override
  String get stateConfirmed => 'प्राप्त भयो';

  @override
  String get statePending => 'बैंकको पर्खाइमा';

  @override
  String get stateNotCounted => 'गनिएको छैन';

  @override
  String get stateConfirmedExplain => 'यो पैसा प्राप्त भएको मानिन्छ।';

  @override
  String get stateNotCountedExplain =>
      'यो चेक बाउन्स भयो वा रद्द भयो, त्यसैले पैसाको रूपमा गनिँदैन।';

  @override
  String get chequeReceived => 'पर्खाइमा';

  @override
  String get chequeDeposited => 'बैंकमा जम्मा';

  @override
  String get chequeCleared => 'क्लियर भयो';

  @override
  String get chequeBounced => 'बाउन्स भयो';

  @override
  String get chequeCancelled => 'रद्द';

  @override
  String get chequeDetails => 'चेकको विवरण';

  @override
  String get chequeDetailsTitle => 'चेक';

  @override
  String get chequeNumber => 'चेक नम्बर';

  @override
  String chequeNo(String number) {
    return 'चेक नं. $number';
  }

  @override
  String get chequeNumberRequired => 'चेक नम्बर लेख्नुहोस्।';

  @override
  String get issuingBank => 'चेक जारी गर्ने बैंक';

  @override
  String get bankRequired => 'बैंकको नाम लेख्नुहोस्।';

  @override
  String get chequeReceivedDate => 'चेक प्राप्त गरेको मिति';

  @override
  String get receivedOn => 'प्राप्त';

  @override
  String get chequeDateLabel => 'चेकको मिति';

  @override
  String get chequeDateHint => 'चेकमा लेखिएको मिति';

  @override
  String get depositDate => 'बैंकमा बुझाएको मिति';

  @override
  String get depositDateOptional => 'बैंकमा बुझाएको मिति (ऐच्छिक)';

  @override
  String get notDepositedYet => 'अझै बैंकमा बुझाएको छैन';

  @override
  String get clearanceDate => 'क्लियर भएको मिति';

  @override
  String clearedOn(String date) {
    return '$date मा क्लियर';
  }

  @override
  String get dateReached => 'मिति पुग्यो';

  @override
  String get chequePhoto => 'चेकको फोटो';

  @override
  String get chequePhotoOptional => 'चेकको फोटो (ऐच्छिक)';

  @override
  String get photoStaysOnPhone => 'फोटो यही फोनमा मात्र रहन्छ।';

  @override
  String get photoAttached => 'फोटो राखिएको छ';

  @override
  String get noPhoto => 'फोटो छैन';

  @override
  String get chequeNotMoneyYet =>
      'यो चेक अहिले पैसा होइन। बैंकले तिरेको पुष्टि गरेपछि मात्र गनिन्छ।';

  @override
  String get editChequeDetails => 'चेकको विवरण सम्पादन';

  @override
  String get chequeUpdated => 'चेकको विवरण अद्यावधिक गरियो';

  @override
  String get markDeposited => 'बैंकमा बुझाएको जनाउनुहोस्';

  @override
  String get chequeMarkedDeposited => 'चेक बैंकमा बुझाएको जनाइयो';

  @override
  String get confirmPayment => 'भुक्तानी पुष्टि गर्नुहोस्';

  @override
  String confirmPaymentQuestion(String amount, String bank) {
    return '$bank को $amount को चेक बैंकले तिर्‍यो?';
  }

  @override
  String get actualClearanceDate => 'वास्तविक क्लियर भएको मिति';

  @override
  String get confirmedAmount => 'पुष्टि भएको रकम';

  @override
  String get confirmedLessNote =>
      'बैंकले चेकभन्दा कम तिर्‍यो। यो चेकले तिर्ने बिक्रीहरू त्यही अनुसार घटाइनेछ।';

  @override
  String get confirmedMoreThanCheque =>
      'पुष्टि भएको रकम चेकको रकमभन्दा बढी हुन सक्दैन।';

  @override
  String paymentConfirmedMessage(String amount) {
    return '$amount को भुक्तानी पुष्टि भयो';
  }

  @override
  String get markBounced => 'बाउन्स जनाउनुहोस्';

  @override
  String get markBouncedMessage =>
      'यो पैसा प्राप्त भएको मानिनेछैन र रकम फेरि तिर्न बाँकी हुन्छ।';

  @override
  String get chequeMarkedBounced =>
      'चेक बाउन्स भएको जनाइयो। रकम फेरि बाँकी भयो।';

  @override
  String get cancelCheque => 'चेक रद्द गर्नुहोस्';

  @override
  String get cancelChequeMessage =>
      'रद्द गरिएको चेक पैसाको रूपमा गनिँदैन। आवश्यक परे पछि फेरि खोल्न सकिन्छ।';

  @override
  String get chequeMarkedCancelled => 'चेक रद्द गरियो';

  @override
  String get backToReceived => 'प्राप्त अवस्थामा फर्काउनुहोस्';

  @override
  String get backToReceivedMessage =>
      'चेक प्राप्त भएको तर बैंकमा नबुझाएको रूपमा देखिनेछ।';

  @override
  String get markNotCleared => 'क्लियर नभएको जनाउनुहोस्';

  @override
  String get markNotClearedMessage =>
      'चेक फेरि बैंकमा बुझाइएको अवस्थामा जान्छ र प्राप्त पैसाको रूपमा गनिँदैन।';

  @override
  String get reopenCheque => 'चेक फेरि खोल्नुहोस्';

  @override
  String get chequeReopened => 'चेकको स्थिति अद्यावधिक गरियो';

  @override
  String get chequeTrackerTitle => 'चेक ट्र्याकर';

  @override
  String get chequesReceivedTotal => 'प्राप्त कुल चेक';

  @override
  String get chequesPendingTotal => 'प्राप्त, बुझाउन बाँकी';

  @override
  String get chequesDepositedTotal => 'बुझाइएको, क्लियर हुन बाँकी';

  @override
  String get chequesClearedTotal => 'क्लियर भएका चेक';

  @override
  String get chequesBouncedTotal => 'बाउन्स भएका चेक';

  @override
  String get upcomingChequeDates => 'आउँदै गरेका चेकका मिति';

  @override
  String get allCheques => 'सबै चेक';

  @override
  String get allCustomers => 'सबै ग्राहक';

  @override
  String get allBanks => 'सबै बैंक';

  @override
  String get searchCheques => 'चेक नम्बर, ग्राहक वा बैंक खोज्नुहोस्';

  @override
  String chequesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चेक',
      one: '१ चेक',
      zero: 'कुनै चेक छैन',
    );
    return '$_temp0';
  }

  @override
  String get noChequesYet => 'अहिलेसम्म कुनै चेक छैन';

  @override
  String get noChequesYetHelp =>
      'ग्राहकले चेकबाट तिर्दा यहाँ दर्ता गर्नुहोस् र बैंकले नतिरेसम्म हेर्नुहोस्।';

  @override
  String chequesReachedDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चेकको मिति पुगेको छ',
      one: '१ चेकको मिति पुगेको छ',
    );
    return '$_temp0। बैंकमा बुझ्नुहोस्।';
  }

  @override
  String get moneyComingIn => 'आउने पैसा';

  @override
  String get salesRecordedToday => 'आज दर्ता भएको बिक्री';

  @override
  String get confirmedIncomingToday => 'आज प्राप्त (पुष्टि भएको)';

  @override
  String get netConfirmedCashToday => 'आजको खुद पुष्टि भएको नगद';

  @override
  String get netConfirmedCash => 'खुद पुष्टि भएको नगद प्रवाह';

  @override
  String get netCashNote =>
      'पुष्टि भएको पैसा मात्र गनिन्छ। नतिरेको बिक्री र पर्खाइमा रहेका चेक समावेश छैनन्।';

  @override
  String get confirmedIncoming => 'पुष्टि भएको प्राप्त भुक्तानी';

  @override
  String get moneyInAndOut => 'आएको र गएको पैसा';

  @override
  String get salesReportsTitle => 'बिक्री रिपोर्ट';

  @override
  String get totalSalesValue => 'कुल बिक्री मूल्य';

  @override
  String get numberOfSales => 'बिक्रीको संख्या';

  @override
  String get collectionsOnTheseSales => 'यी बिक्रीमा उठेको';

  @override
  String get productWiseSales => 'उत्पादनअनुसार बिक्री';

  @override
  String get customerWiseSales => 'ग्राहकअनुसार बिक्री';

  @override
  String get dateWiseSales => 'मितिअनुसार बिक्री';

  @override
  String get salesInPeriod => 'बिक्रीहरू';

  @override
  String get averageRate => 'औसत दर';

  @override
  String averageRateLine(String rate, String unit) {
    return 'औसत $rate प्रति $unit';
  }

  @override
  String get countedAsReceived => 'प्राप्त मानिएको';

  @override
  String get changeHistory => 'परिवर्तनको इतिहास';

  @override
  String auditSaleCreated(String total) {
    return 'बिक्री दर्ता भयो: $total';
  }

  @override
  String auditSaleUpdated(String before, String after) {
    return 'बिक्री $before बाट $after मा परिवर्तन';
  }

  @override
  String get auditSaleDeleted => 'बिक्री मेटाइयो';

  @override
  String get auditRestored => 'फर्काइयो';

  @override
  String auditPaymentCreated(String amount) {
    return 'भुक्तानी दर्ता भयो: $amount';
  }

  @override
  String get auditPaymentDeleted => 'भुक्तानी मेटाइयो';

  @override
  String get auditAllocationChanged =>
      'यो भुक्तानीले तिर्ने बिक्री परिवर्तन गरियो';

  @override
  String auditChequeStatus(String from, String to) {
    return 'स्थिति $from बाट $to मा परिवर्तन';
  }

  @override
  String auditChequeConfirmed(String amount) {
    return 'भुक्तानी पुष्टि भयो: $amount';
  }

  @override
  String get auditChequeDetails => 'चेकको विवरण सम्पादन गरियो';

  @override
  String get errDuplicateName => 'यही नामको उत्पादन पहिल्यै छ।';

  @override
  String get errCustomerNotFound => 'यो ग्राहक भेटिएन।';

  @override
  String get errCustomerArchived =>
      'यो ग्राहक संग्रहित छ। बिक्री थप्न सक्रिय बनाउनुहोस्।';

  @override
  String get errCustomerHasRecords =>
      'यो ग्राहकको बिक्री वा भुक्तानी छन्, त्यसैले संग्रह मात्र गर्न मिल्छ।';

  @override
  String get errProductNotFound => 'यो उत्पादन भेटिएन।';

  @override
  String get errSaleNotFound => 'यो बिक्री भेटिएन।';

  @override
  String get errSaleHasPayments =>
      'यो बिक्रीमा भुक्तानी दर्ता छन्। पहिले ती भुक्तानी हटाउनुहोस् वा परिवर्तन गर्नुहोस्।';

  @override
  String get errSaleTotalBelowPayments =>
      'नयाँ जम्मा यो बिक्रीमा पहिल्यै तिरिएको वा चेकमा पर्खिरहेको रकमभन्दा कम छ।';

  @override
  String get errCustomerLocked =>
      'यो बिक्रीमा भुक्तानी दर्ता भएकाले ग्राहक परिवर्तन गर्न मिल्दैन।';

  @override
  String get errLinesRequired => 'कम्तीमा एउटा उत्पादन थप्नुहोस्।';

  @override
  String get errOverAllocation =>
      'यो बिक्रीमा बाँकी रकमभन्दा वा भुक्तानीभन्दा बढी हो।';

  @override
  String get errUnallocated =>
      'भुक्तानीको केही भाग कुनै बिक्रीमा बाँडिएको छैन। बाँड्नुहोस् वा ग्राहकको जम्मा रकम राख्नुहोस्।';

  @override
  String get errDuplicateCheque => 'यो बैंकको यही नम्बरको चेक पहिल्यै दर्ता छ।';

  @override
  String get errChequeDetailsRequired => 'चेक नम्बर र बैंक लेख्नुहोस्।';

  @override
  String get errInvalidConfirmed =>
      'पुष्टि भएको रकम शून्यभन्दा बढी र चेकभन्दा बढी नहुनुपर्छ।';

  @override
  String get errInvalidChequeChange =>
      'चेक क्लियर जनाउन \"भुक्तानी पुष्टि गर्नुहोस्\" प्रयोग गर्नुहोस्।';

  @override
  String get chooseBank => 'बैंक छान्नुहोस्';

  @override
  String get otherBank => 'अन्य बैंक';

  @override
  String get otherBankName => 'बैंकको नाम';

  @override
  String get goodsPromisedTitle => 'वाचा गरिएको सामान (ऐच्छिक)';

  @override
  String get goodsBoughtTitle => 'किनेको सामान (ऐच्छिक)';

  @override
  String get goodsPromisedHelp =>
      'यो पेस्कीबापत ग्राहकले दिन वाचा गरेको सामान र तय गरिएको दर।';

  @override
  String get goodsBoughtHelp =>
      'यो भुक्तानी केको लागि हो। रकम परिमाण × दरबाट आफैं भरिन्छ; चाहे भने अर्को रकम लेख्न सक्नुहुन्छ।';

  @override
  String get promisedQuantity => 'वाचा गरिएको परिमाण';

  @override
  String agreedRatePerUnit(String unit) {
    return 'तय गरिएको दर प्रति $unit';
  }

  @override
  String get goodsAgreedValue => 'सामानको तय गरिएको मूल्य';

  @override
  String get goodsValue => 'सामानको मूल्य';

  @override
  String goodsAdvanceLeft(String paid, String left) {
    return 'पेस्की $paid। यो सामानको लागि तिर्न बाँकी: $left।';
  }

  @override
  String get goodsAdvanceCoversAll => 'पेस्कीले सामानको पूरा मूल्य बराबर छ।';

  @override
  String goodsAdvanceMoreThanValue(String extra) {
    return 'पेस्की सामानको मूल्यभन्दा $extra बढी छ।';
  }

  @override
  String get goodsNeedBoth =>
      'परिमाण र दर दुवै लेख्नुहोस्, वा दुवै खाली छोड्नुहोस्।';

  @override
  String get goodsAdvanceLeftLabel => 'सामानको लागि तिर्न बाँकी';

  @override
  String get goodsPromisedShort => 'वाचा गरिएको';

  @override
  String get goodsColumn => 'सामान';

  @override
  String errorDetails(String detail) {
    return 'विवरण: $detail';
  }

  @override
  String get tabReceived => 'प्राप्त';

  @override
  String get searchReceived => 'ग्राहक, बैंक वा टिप्पणी खोज्नुहोस्';

  @override
  String receivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भुक्तानी प्राप्त',
      one: '१ भुक्तानी प्राप्त',
      zero: 'कुनै भुक्तानी प्राप्त छैन',
    );
    return '$_temp0';
  }

  @override
  String get noReceivedInPeriod => 'यस अवधिमा कुनै भुक्तानी प्राप्त भएन।';

  @override
  String get goodsSoldTitle => 'बेचिएको सामान';

  @override
  String get goodsSoldHelp =>
      'ग्राहकले के किन्यो। सेभ गर्दा यो परिमाणसहित बिक्रीको रूपमा दर्ता हुन्छ, र यो भुक्तानी पहिले यसैमा लाग्छ।';

  @override
  String get noOpenSalesEnterGoods =>
      'यो ग्राहकको तिर्न बाँकी बिक्री छैन। ग्राहकले किनेको सामान लेख्नुहोस्, ताकि परिमाण यो भुक्तानीसँगै सेभ होस्।';

  @override
  String get addGoodsSold => 'यो भुक्तानीसँग बेचिएको सामान थप्नुहोस्';

  @override
  String goodsSoldTotal(String amount) {
    return 'सामानको जम्मा: $amount';
  }

  @override
  String goodsSoldPartPaid(String paid, String left) {
    return 'यो भुक्तानीले $paid तिर्छ। अझै लिन बाँकी: $left।';
  }

  @override
  String get goodsSoldFullyPaid => 'यो भुक्तानीले सामानको पूरा रकम तिर्छ।';

  @override
  String get goodsSoldRequired =>
      'बेचिएको सामान लेख्नुहोस्: उत्पादन, परिमाण र दर।';

  @override
  String get goodsLinesIncomplete =>
      'हरेक पङ्क्तिमा उत्पादन छान्नुहोस् र परिमाण तथा दर लेख्नुहोस्।';

  @override
  String get goodsBoughtTitleRequired => 'किनेको सामान';

  @override
  String get goodsPromisedTitleRequired => 'वाचा गरिएको सामान';

  @override
  String get goodsRequiredForClient =>
      'यो भुक्तानीमा सामानको परिमाण र दर चाहिन्छ।';

  @override
  String inWords(String words) {
    return 'अक्षरमा: $words';
  }

  @override
  String get displaySection => 'देखाउने तरिका';

  @override
  String get numeralsLabel => 'अङ्क';

  @override
  String get numeralsNepali => 'नेपाली १२३';

  @override
  String get numeralsInternational => 'अन्तर्राष्ट्रिय 123';

  @override
  String get calendarLabel => 'पहिले देखाउने मिति';

  @override
  String get calendarBs => 'विक्रम संवत्';

  @override
  String get calendarAd => 'ईस्वी संवत्';

  @override
  String get sunMode => 'घाम मोड';

  @override
  String get sunModeHelp => 'सेतो पाना र गाढा अक्षर, बाहिर घाममा पढ्न सजिलो';

  @override
  String get settledShort => 'हिसाब मिल्यो';

  @override
  String creditAmount(String amount) {
    return 'अग्रिम $amount';
  }

  @override
  String get todaysAccount => 'आजको हिसाब';

  @override
  String get soFar => 'हालसम्म';

  @override
  String get salesValueLabel => 'बिक्री (मूल्य)';

  @override
  String get salesValueNote => 'बेचेको सामानको मूल्य, प्राप्त पैसा होइन';

  @override
  String get moneyMovementTitle => 'पैसाको हिसाब (पक्का)';

  @override
  String get moneyCameIn => 'आयो';

  @override
  String get moneyWentOut => 'गयो';

  @override
  String get netInMinusOut => 'खुद रकम (आयो − गयो)';

  @override
  String get stillToCome => 'आउन बाँकी';

  @override
  String customersOweCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ग्राहकमा बाँकी ($count जना)',
    );
    return '$_temp0';
  }

  @override
  String pendingChequesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पर्खाइमा रहेका चेक ($count वटा)',
    );
    return '$_temp0';
  }

  @override
  String get quickSale => 'बिक्री';

  @override
  String get quickReceive => 'पैसा आयो';

  @override
  String get quickExpense => 'खर्च';

  @override
  String get quickPersonPayment => 'भुक्तानी';

  @override
  String displayPreview(String sample) {
    return 'यस्तो देखिन्छ: $sample';
  }

  @override
  String get attentionNotBackedUp => 'ब्याकअप भएको छैन';

  @override
  String get attentionBackupFailed => 'ब्याकअप असफल';

  @override
  String attentionBackupPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ब्याकअप बाँकी',
    );
    return '$_temp0';
  }

  @override
  String attentionChequesDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चेकको मिति आयो',
    );
    return '$_temp0';
  }

  @override
  String get quickActionsTitle => 'के लेख्ने?';

  @override
  String get quickSaleHint => 'ग्राहकलाई बेचेको सामान';

  @override
  String get quickReceiveHint => 'ग्राहकबाट नगद, चेक वा बैंक';

  @override
  String get quickPersonPaymentHint => 'ज्याला, पेस्की वा सामानको भुक्तानी';

  @override
  String get quickExpenseHint => 'डिजेल, बोरा, मर्मत र अन्य खर्च';

  @override
  String get referenceNo => 'सन्दर्भ नं.';

  @override
  String get statementOfAccount => 'खाता विवरण';

  @override
  String get debitSale => 'डेबिट (बिक्री)';

  @override
  String get creditReceived => 'क्रेडिट (प्राप्त)';

  @override
  String get balanceDue => 'बाँकी रकम';

  @override
  String get autoBackupFileTitle => 'यो फोनमा आफैं बन्ने प्रति';

  @override
  String get autoBackupFileBody =>
      'हरेक दिन, र परिवर्तनपछि एपबाट निस्कँदा, Download › Business Payment Register मा ब्याकअप फाइल आफैं सेभ हुन्छ। एप हटाए पनि पछिल्ला ७ दिनका फाइल रहन्छन्। फोन हराएमा यसले बचाउँदैन: त्यसका लागि क्लाउड ब्याकअप प्रयोग गर्नुहोस् वा फाइल अर्को ठाउँमा राख्नुहोस्।';

  @override
  String autoBackupFileLast(String when) {
    return 'पछिल्लो पटक सेभ: $when';
  }

  @override
  String get autoBackupFileNone => 'अहिलेसम्म सेभ भएको छैन';

  @override
  String get hideAmounts => 'रकम लुकाउनुहोस्';

  @override
  String get showAmounts => 'रकम देखाउनुहोस्';

  @override
  String get hideAmountsHelp =>
      'रकमको सट्टा थोप्ला देखिन्छ। लेख्ने फारम र पठाइने फाइलमा भने रकम देखिन्छ।';

  @override
  String get netToday => 'आजको खुद रकम';

  @override
  String get todayDetail => 'आजको विवरण';

  @override
  String get collectTitle => 'उठाउन बाँकी';

  @override
  String get callAction => 'फोन';

  @override
  String get messageAction => 'सन्देश';

  @override
  String get statementAction => 'हिसाब';

  @override
  String get remindAction => 'सम्झाउनु';

  @override
  String get receivePayment => 'भुक्तानी लिनुहोस्';

  @override
  String reminderFor(String date) {
    return 'सम्झना: $date, बिहान ९ बजे';
  }

  @override
  String get reminderRemove => 'सम्झना हटाउनुहोस्';

  @override
  String reminderSaved(String date) {
    return '$date का लागि सम्झना राखियो';
  }

  @override
  String get reminderRemoved => 'सम्झना हटाइयो';

  @override
  String get reminderPickDate => 'कुन दिन सम्झाउने?';

  @override
  String get chequeRemindHelp => 'यो चेक बैंक लैजान सूचना पाउनुहोस्';

  @override
  String phoneNeeded(String name) {
    return 'पहिले $name को फोन नम्बर थप्नुहोस्।';
  }

  @override
  String get noAppForThat => 'यो फोनमा त्यो खोल्ने एप छैन।';

  @override
  String dueMessage(String name, String amount) {
    return 'नमस्ते $name, हामीलाई $amount तिर्न बाँकी छ। कृपया मिलाएर भुक्तानी गरिदिनुहोला। धन्यवाद।';
  }

  @override
  String dueNotifyCustomer(String name) {
    return '$name बाट पैसा उठाउनुहोस्';
  }

  @override
  String dueNotifyCustomerBody(String amount) {
    return '$amount लिन बाँकी छ।';
  }

  @override
  String dueNotifyCheque(String name) {
    return '$name को चेक';
  }

  @override
  String dueNotifyChequeBody(String amount, String bank) {
    return '$amount, $bank। बैंकमा बुझाउन मिल्छ कि हेर्नुहोस्।';
  }

  @override
  String get dueNotifyHiddenBody => 'विवरण हेर्न थिच्नुहोस्।';

  @override
  String get dueChannelName => 'भुक्तानी र चेकको सम्झना';

  @override
  String get dueChannelDescription => 'ग्राहक र चेकमा तपाईंले राखेका सम्झना';

  @override
  String get paidSoFar => 'हालसम्म तिरेको';

  @override
  String get shareReceipt => 'रसिद पठाउनुहोस्';

  @override
  String get saleReceipt => 'बिक्री रसिद';

  @override
  String get trendHint => 'रकम हेर्न दिनमा थिच्नुहोस्';

  @override
  String get netLabel => 'खुद';
}
