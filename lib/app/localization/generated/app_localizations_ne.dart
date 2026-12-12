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
  String get navHome => 'गृह';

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
  String get currencySymbol => 'रू';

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
  String get noDataForPeriod => 'यो अवधिमा कुनै भुक्तानी वा खर्च छैन।';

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
}
