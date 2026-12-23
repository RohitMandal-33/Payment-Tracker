// Renders the main screens to PNG with the bundled fonts and made-up demo
// data, for reviewing the design without a phone. The data lives only in an
// in-memory database inside this test; nothing touches real records.
//
// Skipped in the normal test run. To render:
//   flutter test test/visual/screen_preview_test.dart \
//     --dart-define=PREVIEW=true --dart-define=PREVIEW_DIR=/absolute/output/dir
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:business_payment_register/app/localization/generated/app_localizations.dart';
import 'package:business_payment_register/app/providers.dart';
import 'package:business_payment_register/app/router.dart';
import 'package:business_payment_register/app/theme/app_theme.dart';
import 'package:business_payment_register/core/database/app_database.dart';
import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/core/utils/date_ranges.dart';
import 'package:business_payment_register/core/utils/formatters.dart';
import 'package:business_payment_register/features/expenses/domain/expense_models.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/features/sales/domain/sales_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_db.dart';

const _enabled = bool.fromEnvironment('PREVIEW');
const _outDir = String.fromEnvironment('PREVIEW_DIR', defaultValue: 'build/previews');
final _shotKey = GlobalKey();

class _Harness extends ConsumerWidget {
  const _Harness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(sun: settings?.sunMode ?? false),
      routerConfig: ref.watch(routerProvider),
      locale: Locale(settings?.preferredLanguage ?? 'en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => RepaintBoundary(
        key: _shotKey,
        child: FormatPrefs(
          numerals: settings?.numeralSystem ?? NumeralSystem.international,
          calendar: settings?.calendarSystem ?? CalendarSystem.bs,
          hideAmounts: settings?.hideAmounts ?? false,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Loads every font in the asset manifest, so text renders as on a phone
/// instead of in the test font.
Future<void> _loadFonts() async {
  final manifest = json.decode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

int rs(int rupees) => rupees * 100;

void main() {
  late TestRepos r;
  final ids = <String, String>{};

  setUpAll(() async {
    await initializeDateFormatting();
    await _loadFonts();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<T> db<T>(WidgetTester tester, Future<T> Function() action) async => (await tester.runAsync<T>(action)) as T;

  void size(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width * 3, height * 3);
    tester.view.devicePixelRatio = 3;
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pump();
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('$_outDir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<void> settings(WidgetTester tester, AppSettingsCompanion change) async {
    await db(tester, () => (r.db.update(r.db.appSettings)..where((s) => s.id.equals(1))).write(change));
    await settle(tester);
  }

  /// A small grain business: four customers, four people, a week of entries.
  Future<void> seed() async {
    final now = DateTime.now();
    final today = dateOnly(now);
    DateTime daysAgo(int n) => today.subtract(Duration(days: n)).add(const Duration(hours: 11));
    final at = DateTime(today.year, today.month, today.day, now.hour < 9 ? now.hour : 9, 30);

    final sharma = await r.customers.addCustomer(const CustomerInput(name: 'Sharma Traders', phone: '9800000001'));
    final janakpur = await r.customers.addCustomer(const CustomerInput(name: 'Janakpur Rice Mill'));
    final agro = await r.customers.addCustomer(const CustomerInput(name: 'Mithila Agro Centre'));
    final yadav = await r.customers.addCustomer(const CustomerInput(name: 'Yadav Kirana Pasal'));
    ids['customer'] = janakpur;

    SaleLineInput line(String product, int qty, int rate, [String unit = 'KG']) =>
        SaleLineInput(productId: product, quantityMilli: qty * 1000, unit: unit, ratePerUnit: rs(rate));

    final s1 = await r.sales.addSale(
      SaleInput(
        customerId: sharma,
        date: at,
        lines: [line(DefaultProducts.paddyId, 2000, 35), line(DefaultProducts.maizeId, 1000, 30)],
      ),
    );
    ids['sale'] = s1;
    final s2 = await r.sales.addSale(SaleInput(customerId: agro, date: at, lines: [line(DefaultProducts.wheatId, 500, 42)]));
    final s3 = await r.sales.addSale(
      SaleInput(customerId: janakpur, date: daysAgo(3), lines: [line(DefaultProducts.paddyId, 5000, 34)]),
    );
    final s4 = await r.sales.addSale(
      SaleInput(customerId: yadav, date: daysAgo(6), lines: [line(DefaultProducts.riceId, 20, 2400, 'Sack')]),
    );

    await r.sales.addIncomingPayment(
      IncomingPaymentInput(
        customerId: agro,
        method: IncomingMethod.cash,
        amount: rs(21000),
        date: at,
        allocations: [AllocationInput(saleId: s2, amount: rs(21000))],
      ),
    );
    await r.sales.addIncomingPayment(
      IncomingPaymentInput(
        customerId: sharma,
        method: IncomingMethod.cheque,
        amount: rs(40000),
        date: at,
        allocations: [AllocationInput(saleId: s1, amount: rs(40000))],
        cheque: ChequeInput(number: '', bank: 'Nabil Bank', chequeDate: today.add(const Duration(days: 5))),
      ),
    );
    await r.sales.addIncomingPayment(
      IncomingPaymentInput(
        customerId: janakpur,
        method: IncomingMethod.cheque,
        amount: rs(100000),
        date: daysAgo(3),
        allocations: [AllocationInput(saleId: s3, amount: rs(100000))],
        cheque: ChequeInput(number: '', bank: 'Global IME Bank', chequeDate: today.subtract(const Duration(days: 2))),
      ),
    );
    final cleared = await r.sales.addIncomingPayment(
      IncomingPaymentInput(
        customerId: janakpur,
        method: IncomingMethod.cheque,
        amount: rs(70000),
        date: daysAgo(1),
        allocations: [AllocationInput(saleId: s3, amount: rs(70000))],
        cheque: ChequeInput(number: '', bank: 'Rastriya Banijya Bank', chequeDate: daysAgo(1)),
      ),
    );
    ids['incoming'] = cleared;
    await r.sales.addIncomingPayment(
      IncomingPaymentInput(
        customerId: yadav,
        method: IncomingMethod.bankTransfer,
        amount: rs(48000),
        date: daysAgo(6),
        allocations: [AllocationInput(saleId: s4, amount: rs(48000))],
      ),
    );
    final ledger = await r.sales.loadLedger();
    final chequeId = ledger.payments.firstWhere((p) => p.payment.id == cleared).cheque!.id;
    await r.sales.changeChequeStatus(chequeId, ChequeStatus.deposited, date: daysAgo(1));
    await r.sales.confirmCheque(chequeId, clearanceDate: at, confirmedAmount: rs(70000));

    final ram = await r.people.addPerson(const PersonInput(name: 'Ram Bahadur Thapa', category: PersonCategory.driver));
    final sita = await r.people.addPerson(const PersonInput(name: 'Sita Devi Mandal', category: PersonCategory.labour));
    final hari = await r.people.addPerson(const PersonInput(name: 'Hari Prasad Yadav', category: PersonCategory.client));
    await r.people.addPerson(const PersonInput(name: 'Gita Kumari', category: PersonCategory.employee));
    ids['person'] = ram;

    Future<String> pay(String person, int rupees, PaymentType type, String purpose, DateTime date) => r.payments
        .addPayment(PaymentInput(personId: person, amount: rs(rupees), type: type, purpose: purpose, date: date));
    ids['payment'] = await pay(ram, 1500, PaymentType.normal, 'Daily wages', at);
    await pay(sita, 800, PaymentType.normal, 'Daily wages', at);
    await pay(hari, 20000, PaymentType.advance, 'Paddy advance', at);
    await pay(ram, 2000, PaymentType.advance, 'Trip to Birgunj', daysAgo(1));
    await pay(sita, 800, PaymentType.normal, 'Daily wages', daysAgo(1));

    ids['expense'] = await r.expenses.addExpense(
      ExpenseInput(
        categoryId: DefaultExpenseCategories.fuelId,
        amount: rs(4500),
        description: 'Diesel for truck',
        vendorName: 'Sharma Petrol Pump',
        date: at,
      ),
    );
    await r.expenses.addExpense(
      ExpenseInput(categoryId: DefaultExpenseCategories.packagingId, amount: rs(1200), description: '100 sacks', date: at),
    );
    await r.expenses.addExpense(
      ExpenseInput(categoryId: DefaultExpenseCategories.foodId, amount: rs(650), description: 'Tea and snacks', date: daysAgo(1)),
    );
  }

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    r = TestRepos.create(now: DateTime.now());
    await db(tester, () async {
      await r.db.ensureSingletonRows();
      await (r.db.update(r.db.appSettings)..where((s) => s.id.equals(1))).write(
        const AppSettingsCompanion(onboardingDone: Value(true), reminderEnabled: Value(false)),
      );
      await seed();
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(r.db.close);
    });
    addTearDown(tester.view.reset);
    size(tester, 360, 780);
    await tester.pumpWidget(
      ProviderScope(overrides: [databaseProvider.overrideWithValue(r.db)], child: const _Harness()),
    );
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.byType(_Harness)));
  }

  Future<void> go(WidgetTester tester, ProviderContainer c, String location) async {
    c.read(routerProvider).go(location);
    await settle(tester);
  }

  Future<void> pass(WidgetTester tester, String tag, {double width = 360}) async {
    final c = await pumpApp(tester);
    size(tester, width, 780);
    await settle(tester);
    await shot(tester, '$tag-01-home-fold');
    size(tester, width, 1800);
    await settle(tester);
    await shot(tester, '$tag-02-home-full');
    await go(tester, c, '/sales');
    await shot(tester, '$tag-03-sales');
    await tester.tap(find.byKey(const ValueKey('tab-customers')));
    await settle(tester);
    await shot(tester, '$tag-03b-customers');
    await tester.tap(find.byKey(const ValueKey('tab-cheques')));
    await settle(tester);
    await shot(tester, '$tag-04-cheques');
    await go(tester, c, '/people');
    await shot(tester, '$tag-05-people');
    await go(tester, c, '/history?tab=payments');
    await shot(tester, '$tag-06-history-payments');
    await go(tester, c, '/history?tab=received');
    await shot(tester, '$tag-07-history-received');
    await go(tester, c, '/reports');
    await shot(tester, '$tag-08-reports');
    await tester.tap(find.text(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale!.languageCode == 'ne' ? 'साप्ताहिक' : 'Weekly'));
    await settle(tester);
    await shot(tester, '$tag-08b-reports-week');
    await go(tester, c, '/payment/${ids['payment']}');
    await shot(tester, '$tag-09-payment-detail');
    await go(tester, c, '/incoming/${ids['incoming']}');
    await shot(tester, '$tag-10-incoming-detail');
    await go(tester, c, '/customer/${ids['customer']}');
    await shot(tester, '$tag-11-customer');
    await go(tester, c, '/sale/${ids['sale']}');
    await shot(tester, '$tag-12-sale-detail');
    await go(tester, c, '/expense/new');
    await tester.enterText(find.byType(TextFormField).first, '125000');
    await settle(tester);
    await shot(tester, '$tag-13-expense-form');
    await go(tester, c, '/settings');
    await shot(tester, '$tag-14-settings');
  }

  testWidgets('preview: English, international digits', skip: !_enabled, (tester) async {
    await pass(tester, 'en');
  });

  testWidgets('preview: Nepali, Nepali digits', skip: !_enabled, (tester) async {
    final c = await pumpApp(tester);
    await settings(
      tester,
      const AppSettingsCompanion(preferredLanguage: Value('ne'), numeralSystem: Value(NumeralSystem.nepali)),
    );
    await shot(tester, 'ne-01-home-fold');
    size(tester, 360, 1800);
    await settle(tester);
    await shot(tester, 'ne-02-home-full');
    await go(tester, c, '/sales');
    await shot(tester, 'ne-03-sales');
    await go(tester, c, '/reports');
    await shot(tester, 'ne-08-reports');
    await go(tester, c, '/customer/${ids['customer']}');
    await shot(tester, 'ne-11-customer');
    await go(tester, c, '/sale/${ids['sale']}');
    await shot(tester, 'ne-12-sale-detail');
    await go(tester, c, '/history?tab=payments');
    await shot(tester, 'ne-06-history-payments');
    await go(tester, c, '/payment/${ids['payment']}');
    await shot(tester, 'ne-09-payment-detail');
    await go(tester, c, '/expense/new');
    await tester.enterText(find.byType(TextFormField).first, '125000');
    await settle(tester);
    await shot(tester, 'ne-13-expense-form');
    await go(tester, c, '/settings');
    await shot(tester, 'ne-14-settings');
  });

  testWidgets('preview: sun mode and welcome', skip: !_enabled, (tester) async {
    await pumpApp(tester);
    await settings(tester, const AppSettingsCompanion(preferredLanguage: Value('ne'), sunMode: Value(true)));
    await shot(tester, 'sun-01-home-fold');
    await settings(tester, const AppSettingsCompanion(sunMode: Value(false), hideAmounts: Value(true)));
    await shot(tester, 'hidden-01-home-fold');
    await settings(tester, const AppSettingsCompanion(hideAmounts: Value(false), onboardingDone: Value(false)));
    size(tester, 360, 1100);
    await settle(tester);
    await shot(tester, 'welcome-ne');
  });

  testWidgets('preview: narrow 320dp phone', skip: !_enabled, (tester) async {
    await pass(tester, 'w320', width: 320);
  });
}
