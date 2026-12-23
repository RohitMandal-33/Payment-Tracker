import 'package:business_payment_register/app/localization/generated/app_localizations.dart';
import 'package:business_payment_register/app/providers.dart';
import 'package:business_payment_register/app/router.dart';
import 'package:business_payment_register/app/theme/app_theme.dart';
import 'package:business_payment_register/app/theme/ledger_style.dart';
import 'package:business_payment_register/core/database/app_database.dart';
import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/core/format/bs_date.dart';
import 'package:business_payment_register/core/format/numerals.dart';
import 'package:business_payment_register/core/utils/formatters.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/features/expenses/domain/expense_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/features/sales/domain/sales_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_db.dart';

/// The real router and screens, without the background services
/// (notifications, connectivity) that need a device. Language, digits,
/// calendar and sun mode follow the stored settings, as in the app.
class _Harness extends ConsumerWidget {
  const _Harness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    return MaterialApp.router(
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
      builder: (context, child) => FormatPrefs(
        numerals: settings?.numeralSystem ?? NumeralSystem.international,
        calendar: settings?.calendarSystem ?? CalendarSystem.bs,
        hideAmounts: settings?.hideAmounts ?? false,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

void main() {
  late TestRepos r;
  late String ramId;

  setUpAll(() async => initializeDateFormatting());

  /// The database finishes work in real time, so let real time pass between
  /// frames instead of waiting on fake time.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<T> db<T>(WidgetTester tester, Future<T> Function() action) async {
    final result = await tester.runAsync<T>(action);
    return result as T;
  }

  Future<void> pumpApp(WidgetTester tester) async {
    r = TestRepos.create(now: DateTime.now());
    ramId = await db(tester, () async {
      await r.db.ensureSingletonRows();
      await (r.db.update(r.db.appSettings)..where((s) => s.id.equals(1))).write(
        const AppSettingsCompanion(onboardingDone: Value(true), reminderEnabled: Value(false)),
      );
      return r.people.addPerson(const PersonInput(name: 'Ram Bahadur', category: PersonCategory.driver));
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(r.db.close);
    });
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(r.db)],
        child: const _Harness(),
      ),
    );
    await settle(tester);
  }

  testWidgets('record an advance payment in a few taps', (tester) async {
    await pumpApp(tester);
    // An empty day: zero everywhere, and zero carries no sign.
    expect(find.text('Rs.\u00a00'), findsWidgets);
    expect(find.descendant(of: find.byKey(const ValueKey('home-net-cash')), matching: find.text('Rs.\u00a00')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add-payment')));
    await settle(tester);

    // The person list opens straight away.
    await tester.tap(find.byKey(ValueKey('pick-$ramId')));
    await settle(tester);

    await tester.enterText(find.byType(TextFormField).first, '1500');
    await tester.tap(find.byKey(const ValueKey('type-advance')));
    await tester.pump();
    await tester.tap(find.text('Daily wages'));
    await tester.pump();

    final save = find.byKey(const ValueKey('save-payment'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);

    final saved = await db(tester, () => r.payments.getPayments(const PaymentFilter()));
    expect(saved, hasLength(1));
    expect(saved.single.payment.amount, 150000);
    expect(saved.single.payment.paymentType, PaymentType.advance);
    expect(saved.single.payment.purpose, 'Daily wages');
    expect(saved.single.payment.personId, ramId);

    // Back on Home, the total updated by itself: it went out, so the net
    // is negative and says so with a sign, not only a colour.
    expect(find.byKey(const ValueKey('add-payment')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('today-payments')), matching: find.text('Rs.\u00a01,500')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('today-total')), matching: find.text('−\u00a0Rs.\u00a01,500')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('home-net-cash')), matching: find.text('−\u00a0Rs.\u00a01,500')), findsOneWidget);
  });

  testWidgets('saving without amount or purpose shows errors and stores nothing', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('add-payment')));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('pick-$ramId')));
    await settle(tester);

    final save = find.byKey(const ValueKey('save-payment'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);

    expect(find.text('Enter an amount greater than 0.'), findsOneWidget);
    expect(await db(tester, () => r.payments.getPayments(const PaymentFilter())), isEmpty);
  });

  testWidgets('a business expense needs no person', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('add-expense')));
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('expense-cat-${DefaultExpenseCategories.fuelId}')));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, '4500');
    await tester.tap(find.text('Diesel'));
    await tester.pump();

    final save = find.byKey(const ValueKey('save-expense'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);

    final all = await db(tester, () => r.expenses.getExpenses(const ExpenseFilter()));
    expect(all, hasLength(1));
    expect(all.single.expense.amount, 450000);
    expect(all.single.expense.description, 'Diesel');
    expect(all.single.category.id, DefaultExpenseCategories.fuelId);
    expect(await db(tester, () => r.payments.getPayments(const PaymentFilter())), isEmpty);

    // Dashboard keeps the two sections separate but adds them up.
    expect(find.descendant(of: find.byKey(const ValueKey('today-expenses')), matching: find.text('Rs.\u00a04,500')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('today-total')), matching: find.text('−\u00a0Rs.\u00a04,500')), findsOneWidget);
  });

  testWidgets('tapping Save twice quickly stores one payment', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('add-payment')));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('pick-$ramId')));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, '700');
    await tester.tap(find.text('Salary'));
    await tester.pump();

    final save = find.byKey(const ValueKey('save-payment'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await settle(tester);

    expect(await db(tester, () => r.payments.getPayments(const PaymentFilter())), hasLength(1));
  });
  testWidgets('record a two-product sale, a cheque, then confirm the cheque', (tester) async {
    await pumpApp(tester);
    final String customerId = await db(tester, () => r.customers.addCustomer(const CustomerInput(name: 'Sharma Traders')));

    // Record Product Sale from Home.
    await tester.tap(find.byKey(const ValueKey('add-sale-home')));
    await settle(tester);
    // The customer list opens straight away, like the person list does.
    await tester.tap(find.text('Sharma Traders'));
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('pick-product-0')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('choose-${DefaultProducts.paddyId}')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('qty-0')), '2000');
    await tester.enterText(find.byKey(const ValueKey('rate-0')), '35');

    final addLine = find.byKey(const ValueKey('add-line'));
    await tester.ensureVisible(addLine);
    await tester.tap(addLine);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('pick-product-1')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('choose-${DefaultProducts.maizeId}')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('qty-1')), '1000');
    await tester.enterText(find.byKey(const ValueKey('rate-1')), '30');
    await tester.pump();

    final save = find.byKey(const ValueKey('save-sale'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);

    // Saved with both lines; the total is the sum of the lines.
    final ledger = await db(tester, () => r.sales.loadLedger());
    final sales = ledger.saleDetails(customerId: customerId);
    expect(sales, hasLength(1));
    expect(sales.single.sale.totalAmount, 10000000); // NPR 1,00,000
    expect(sales.single.items, hasLength(2));

    // Offer to record the payment right away: choose a cheque of NPR 40,000.
    await tester.tap(find.byKey(const ValueKey('payment-now')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('method-cheque')));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField).first, '40000');
    // No cheque number is asked; the bank comes from a drop-down of Nepali banks.
    expect(find.byKey(const ValueKey('cheque-number')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('cheque-bank')));
    await settle(tester);
    await tester.tap(find.text('Nabil Bank').last);
    await settle(tester);
    // Let the "sale saved" message disappear; it sits over the Save button.
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    final saveIncoming = find.byKey(const ValueKey('save-incoming'));
    await tester.scrollUntilVisible(saveIncoming, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(saveIncoming);
    await settle(tester);

    var money = (await db(tester, () => r.sales.loadLedger())).saleMoney(sales.single.sale);
    expect(money.confirmed, 0, reason: 'a received cheque is not money yet');
    expect(money.pending, 4000000);
    expect(money.outstanding, 10000000);
    expect(find.byKey(const ValueKey('home-pending-cheques')), findsOneWidget);
    // A cheque in hand is not money yet: it waits under "still to come"
    // and the net stays at zero.
    expect(find.descendant(of: find.byKey(const ValueKey('home-pending-cheques')), matching: find.text('Rs.\u00a040,000')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('home-net-cash')), matching: find.text('Rs.\u00a00')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('home-sales-recorded')), matching: find.text('Rs.\u00a01,00,000')), findsOneWidget);

    // Confirm the cheque from the cheque tracker.
    await tester.tap(find.text('Sales').last);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('tab-cheques')));
    await settle(tester);
    await tester.tap(find.textContaining('Nabil Bank').first);
    await settle(tester);
    final confirm = find.byKey(const ValueKey('confirm-payment'));
    await tester.scrollUntilVisible(confirm, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(confirm);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('confirm-payment-yes')));
    await settle(tester);

    money = (await db(tester, () => r.sales.loadLedger())).saleMoney(sales.single.sale);
    expect(money.confirmed, 4000000);
    expect(money.pending, 0);
    expect(money.outstanding, 6000000);
  });
  testWidgets('an advance to a client records the promised quantity and rate', (tester) async {
    await pumpApp(tester);
    final clientId = await db(
      tester,
      () => r.people.addPerson(const PersonInput(name: 'Hari Farmer', category: PersonCategory.client)),
    );
    await tester.tap(find.byKey(const ValueKey('add-payment')));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('pick-$clientId')));
    await settle(tester);

    // Goods fields are for clients; a driver's form does not show them.
    expect(find.byKey(const ValueKey('goods-quantity')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('type-advance')));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('goods-quantity')), '2000');
    await tester.enterText(find.byKey(const ValueKey('goods-rate')), '35');
    await tester.pump();
    expect(find.text('Agreed value of goods: Rs.\u00a070,000'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '20000');
    await tester.pump();
    expect(find.byKey(const ValueKey('goods-advance-left')), findsOneWidget);
    expect(find.textContaining('Rs.\u00a050,000'), findsWidgets);

    await tester.tap(find.text('Daily wages'));
    await tester.pump();
    final save = find.byKey(const ValueKey('save-payment'));
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(save);
    await settle(tester);

    final saved = await db(tester, () => r.payments.getPayments(const PaymentFilter()));
    expect(saved, hasLength(1));
    final p = saved.single.payment;
    expect((p.amount, p.paymentType), (2000000, PaymentType.advance));
    expect((p.goodsQuantityMilli, p.goodsUnit, p.goodsRate), (2000000, 'KG', 3500));
  });

  testWidgets('a normal payment for goods fills the amount from quantity and rate', (tester) async {
    await pumpApp(tester);
    final clientId = await db(
      tester,
      () => r.people.addPerson(const PersonInput(name: 'Hari Farmer', category: PersonCategory.client)),
    );
    await tester.tap(find.byKey(const ValueKey('add-payment')));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('pick-$clientId')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('goods-quantity')), '10');
    await tester.enterText(find.byKey(const ValueKey('goods-rate')), '4,500');
    await tester.pump();
    String amountText() => tester.widget<TextFormField>(find.byType(TextFormField).first).controller!.text;
    expect(amountText(), '45000');
    // Typing another amount (a part payment) is never overwritten.
    await tester.enterText(find.byType(TextFormField).first, '10000');
    await tester.enterText(find.byKey(const ValueKey('goods-quantity')), '20');
    await tester.pump();
    expect(amountText(), '10000');
  });

  testWidgets('a payment to a client is not saved without the quantity and rate', (tester) async {
    await pumpApp(tester);
    final clientId = await db(
      tester,
      () => r.people.addPerson(const PersonInput(name: 'Hari Farmer', category: PersonCategory.client)),
    );
    await tester.tap(find.byKey(const ValueKey('add-payment')));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('pick-$clientId')));
    await settle(tester);

    // For a client the goods are not optional.
    expect(find.text('Goods bought'), findsOneWidget);
    expect(find.text('Goods bought (optional)'), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, '5000');
    await tester.tap(find.text('Daily wages'));
    await tester.pump();
    final save = find.byKey(const ValueKey('save-payment'));
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(save);
    await settle(tester);

    expect(await db(tester, () => r.payments.getPayments(const PaymentFilter())), isEmpty);
    expect(find.byKey(const ValueKey('goods-required')), findsOneWidget);
    expect(find.text('Enter a quantity.'), findsOneWidget);

    final quantity = find.byKey(const ValueKey('goods-quantity'));
    await tester.scrollUntilVisible(quantity, -300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.enterText(quantity, '10');
    await tester.enterText(find.byKey(const ValueKey('goods-rate')), '500');
    await tester.pump();
    expect(find.byKey(const ValueKey('goods-required')), findsNothing);
    // Let the error message disappear; it sits over the Save button.
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(save);
    await settle(tester);

    final saved = await db(tester, () => r.payments.getPayments(const PaymentFilter()));
    expect(saved, hasLength(1));
    final p = saved.single.payment;
    expect((p.amount, p.goodsQuantityMilli, p.goodsRate), (500000, 10000, 50000));
  });

  testWidgets('money received from a customer with no sales records the goods sold, shown in History', (tester) async {
    await pumpApp(tester);
    final String customerId = await db(tester, () => r.customers.addCustomer(const CustomerInput(name: 'Dhn Udhyog')));

    await tester.tap(find.widgetWithText(NavigationDestination, 'History'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('history-tab-received')));
    await settle(tester);
    expect(find.text('No payments received yet.'), findsOneWidget);

    // The button follows the tab: on Received it records money received.
    await tester.tap(find.byKey(const ValueKey('history-add')));
    await settle(tester);
    await tester.tap(find.text('Dhn Udhyog'));
    await settle(tester);

    expect(
      find.text('This customer has no unpaid sales. Enter the goods they bought, so the quantity is saved with this payment.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, '100000');
    await tester.tap(find.byKey(const ValueKey('cheque-bank')));
    await settle(tester);
    await tester.tap(find.text('Nabil Bank').last);
    await settle(tester);

    // Without the goods, nothing is saved.
    final save = find.byKey(const ValueKey('save-incoming'));
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(save);
    await settle(tester);
    expect(find.text('Enter the goods sold: product, quantity and rate.'), findsOneWidget);
    expect((await db(tester, () => r.sales.loadLedger())).payments, isEmpty);

    final pick = find.byKey(const ValueKey('pick-product-0'));
    await tester.scrollUntilVisible(pick, -300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(pick);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('choose-${DefaultProducts.paddyId}')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('qty-0')), '2,500');
    await tester.enterText(find.byKey(const ValueKey('rate-0')), '40');
    await tester.pump();
    expect(find.text('Goods total: Rs.\u00a01,00,000'), findsOneWidget);
    expect(find.text('This payment covers the goods in full.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(save);
    await settle(tester);

    // One sale with the quantity, and the cheque settling it.
    final ledger = await db(tester, () => r.sales.loadLedger());
    final sale = ledger.saleDetails(customerId: customerId).single;
    expect(sale.items.single.productNameSnapshot, 'Paddy');
    expect(sale.items.single.quantityMilli, 2500000);
    expect(sale.items.single.ratePerUnit, 4000);
    expect(sale.sale.totalAmount, 10000000);
    final payment = ledger.payments.single;
    expect(payment.payment.amount, 10000000);
    expect(payment.allocations.single.saleId, sale.sale.id);
    expect(sale.money.pending, 10000000, reason: 'a received cheque is not money yet');

    // Back in History: the payment under Received, the sale under Sales.
    expect(find.byKey(const ValueKey('history-received-total')), findsOneWidget);
    expect(find.text('1 payment received · Rs.\u00a01,00,000'), findsOneWidget);
    expect(find.text('Dhn Udhyog'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('history-tab-sales')));
    await settle(tester);
    expect(find.text('1 sale · Rs.\u00a01,00,000'), findsOneWidget);
    expect(find.textContaining('2,500'), findsOneWidget);
  });

  testWidgets('the amount is repeated in words under the amount field', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('add-expense')));
    await settle(tester);
    expect(find.byKey(const ValueKey('amount-in-words')), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, '125000');
    await tester.pump();
    expect(find.text('In words: One lakh twenty-five thousand rupees'), findsOneWidget);
    // An extra zero is easy to catch.
    await tester.enterText(find.byType(TextFormField).first, '1250000');
    await tester.pump();
    expect(find.text('In words: Twelve lakh fifty thousand rupees'), findsOneWidget);
  });

  testWidgets('Nepali digits and Bikram Sambat dates follow the settings', (tester) async {
    await pumpApp(tester);
    await db(tester, () async {
      await (r.db.update(r.db.appSettings)..where((s) => s.id.equals(1))).write(
        const AppSettingsCompanion(preferredLanguage: Value('ne'), numeralSystem: Value(NumeralSystem.nepali)),
      );
    });
    await settle(tester);

    // Amounts: रु. with Nepali digits.
    expect(find.descendant(of: find.byKey(const ValueKey('home-net-cash')), matching: find.text('रु.\u00a0०')), findsOneWidget);
    // The date leads in Bikram Sambat, in Nepali.
    final b = BsDate.fromAd(DateTime.now());
    String homeDate() => tester.widget<Text>(find.byKey(const ValueKey('home-date'))).data!;
    expect(homeDate(), contains(bsMonthsNe[b.month - 1]));
    expect(homeDate(), contains(toNepaliDigits('${b.year}')));

    // Switch the calendar to AD in Settings; the choice is stored.
    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await settle(tester);
    await tester.tap(find.text('ईस्वी संवत्'));
    await settle(tester);
    final stored = await db(tester, () => r.db.select(r.db.appSettings).getSingle());
    expect(stored.calendarSystem, CalendarSystem.ad);
    // The preview shows the AD year, still in Nepali digits.
    final preview = tester.widget<Text>(find.byKey(const ValueKey('display-preview'))).data!;
    expect(preview, contains(toNepaliDigits('${DateTime.now().year}')));
    expect(preview, contains('रु.\u00a0१,२५,०००'));

    // Back to international digits: Latin figures, Nepali words around them.
    await tester.tap(find.text('अन्तर्राष्ट्रिय 123'));
    await settle(tester);
    expect(tester.widget<Text>(find.byKey(const ValueKey('display-preview'))).data!, contains('रु.\u00a01,25,000'));
  });

  testWidgets('sun mode makes the page white and is remembered', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await settle(tester);
    final sunSwitch = find.byKey(const ValueKey('sun-mode-switch'));
    await tester.ensureVisible(sunSwitch);
    await tester.tap(sunSwitch);
    await settle(tester);

    final stored = await db(tester, () => r.db.select(r.db.appSettings).getSingle());
    expect(stored.sunMode, isTrue);
    final theme = tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
    expect(theme.extension<LedgerStyle>()!.sun, isTrue);
    expect(theme.scaffoldBackgroundColor, LedgerStyle.sunMode.page);
  });

  testWidgets('the eye on Home hides every amount but never the one being typed', (tester) async {
    await pumpApp(tester);
    await db(
      tester,
      () => r.payments.addPayment(
        PaymentInput(
          personId: ramId,
          amount: 150000,
          type: PaymentType.normal,
          purpose: 'Daily wages',
          date: DateTime.now(),
        ),
      ),
    );
    await settle(tester);
    expect(find.textContaining('1,500'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('toggle-amounts')));
    await settle(tester);
    expect(find.textContaining('1,500'), findsNothing);
    // No sign either: it would tell whether the day made or lost money.
    expect(
      find.descendant(of: find.byKey(const ValueKey('home-net-cash')), matching: find.text('Rs.\u00a0••••')),
      findsOneWidget,
    );
    expect((await db(tester, () => r.db.select(r.db.appSettings).getSingle())).hideAmounts, isTrue);

    await tester.tap(find.byKey(const ValueKey('add-expense')));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, '2500');
    await settle(tester);
    expect(find.textContaining('••••'), findsNothing);
  });

  testWidgets('a customer who owes can be called, messaged and paid from one card', (tester) async {
    await pumpApp(tester);
    final ids = await db(tester, () async {
      final customer = await r.customers.addCustomer(
        const CustomerInput(name: 'Sharma Traders', phone: '980-0000001, 041-520000'),
      );
      final sale = await r.sales.addSale(
        SaleInput(
          customerId: customer,
          date: DateTime.now(),
          lines: const [
            SaleLineInput(
              productId: DefaultProducts.paddyId,
              quantityMilli: 1000000,
              unit: 'KG',
              ratePerUnit: 3500,
            ),
          ],
        ),
      );
      await r.sales.addIncomingPayment(
        IncomingPaymentInput(
          customerId: customer,
          method: IncomingMethod.cash,
          amount: 1000000,
          date: DateTime.now(),
          allocations: [AllocationInput(saleId: sale, amount: 1000000)],
        ),
      );
      return (customer: customer, sale: sale);
    });
    final router = ProviderScope.containerOf(tester.element(find.byType(_Harness))).read(routerProvider);
    router.go('/customer/${ids.customer}');
    await settle(tester);
    final card = find.byKey(const ValueKey('collect-card'));
    expect(find.descendant(of: card, matching: find.text('Rs.\u00a025,000')), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-record-payment')), findsOneWidget);

    final calls = <MethodCall>[];
    const channel = MethodChannel('business_payment_register/settings');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await tester.tap(find.byKey(const ValueKey('collect-call')));
    await tester.tap(find.byKey(const ValueKey('collect-message')));
    await settle(tester);
    expect(calls.map((c) => c.method), ['dial', 'message']);
    expect((calls.first.arguments as Map)['number'], '9800000001');
    expect((calls.last.arguments as Map)['body'], contains('25,000'));

    // The sale shows how far it has been paid.
    router.go('/sale/${ids.sale}');
    await settle(tester);
    expect(find.byKey(const ValueKey('paid-progress')), findsOneWidget);
    expect(find.text('Rs.\u00a010,000'), findsWidgets);
    expect(find.text('Rs.\u00a025,000'), findsOneWidget);
    expect(find.byKey(const ValueKey('share-receipt')), findsOneWidget);

    // Reports count the money in as well as out, and the chart answers a touch.
    router.go('/reports');
    await settle(tester);
    expect(
      find.descendant(of: find.byKey(const ValueKey('report-net')), matching: find.text('+\u00a0Rs.\u00a010,000')),
      findsOneWidget,
    );
    final plot = find.byKey(const ValueKey('trend-plot'));
    await tester.tapAt(tester.getTopRight(plot) + const Offset(-6, 40));
    await tester.pump();
    expect(find.text('−\u00a0Rs.\u00a00'), findsNothing);
    expect(find.text('+\u00a0Rs.\u00a010,000'), findsNWidgets(3));
  });

  testWidgets('the top bar is the same height on every page', (tester) async {
    await pumpApp(tester);
    final height = tester.getSize(find.byKey(const ValueKey('home-bar'))).height;
    final router = ProviderScope.containerOf(tester.element(find.byType(_Harness))).read(routerProvider);
    for (final page in ['/sales', '/people', '/history', '/reports', '/settings', '/expense/new', '/people/$ramId']) {
      router.go(page);
      await settle(tester);
      expect(tester.getSize(find.byType(AppBar).last).height, height, reason: page);
    }
  });

  testWidgets('the report tabs change the period', (tester) async {
    await pumpApp(tester);
    ProviderScope.containerOf(tester.element(find.byType(_Harness))).read(routerProvider).go('/reports');
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('report-month')));
    await settle(tester);
    final now = BsDate.fromAd(DateTime.now());
    expect(find.textContaining('${now.year}'), findsWidgets);
    expect(find.textContaining('${now.day} '), findsNothing);
  });
}
