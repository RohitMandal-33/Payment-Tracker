import 'package:business_payment_register/app/localization/generated/app_localizations.dart';
import 'package:business_payment_register/app/providers.dart';
import 'package:business_payment_register/app/router.dart';
import 'package:business_payment_register/app/theme/app_theme.dart';
import 'package:business_payment_register/core/database/app_database.dart';
import 'package:business_payment_register/core/database/default_data.dart';
import 'package:business_payment_register/features/payments/domain/payment_models.dart';
import 'package:business_payment_register/features/expenses/domain/expense_models.dart';
import 'package:business_payment_register/features/people/domain/person_models.dart';
import 'package:business_payment_register/shared/models/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_db.dart';

/// The real router and screens, without the background services
/// (notifications, connectivity) that need a device.
class _Harness extends ConsumerWidget {
  const _Harness();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    theme: AppTheme.light(),
    routerConfig: ref.watch(routerProvider),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
  );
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
    expect(find.text('NPR 0'), findsWidgets);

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

    // Back on Home, the total updated by itself.
    expect(find.byKey(const ValueKey('add-payment')), findsOneWidget);
    expect(find.text('NPR 1,500'), findsWidgets);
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
    expect(find.text('NPR 4,500'), findsWidgets);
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
}
