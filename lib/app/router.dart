import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/formatters.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/expenses/presentation/expense_categories_screen.dart';
import '../features/expenses/presentation/expense_detail_screen.dart';
import '../features/expenses/presentation/expense_form_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/payments/presentation/payment_detail_screen.dart';
import '../features/payments/presentation/payment_form_screen.dart';
import '../features/people/presentation/people_screen.dart';
import '../features/people/presentation/person_detail_screen.dart';
import '../features/people/presentation/person_form_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/sales/presentation/customer_detail_screen.dart';
import '../features/sales/presentation/customer_form_screen.dart';
import '../features/sales/presentation/incoming_detail_screen.dart';
import '../features/sales/presentation/incoming_form_screen.dart';
import '../features/sales/presentation/products_screen.dart';
import '../features/sales/presentation/sale_detail_screen.dart';
import '../features/sales/presentation/sale_form_screen.dart';
import '../features/sales/presentation/sales_hub_screen.dart';
import '../features/sales/presentation/sales_report_screen.dart';
import '../features/settings/presentation/backup_screen.dart';
import '../features/settings/presentation/deleted_records_screen.dart';
import '../features/settings/presentation/pin_setup_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/welcome_screen.dart';
import 'localization/l10n.dart';
import 'theme/app_colors.dart';
import 'providers.dart';

/// Notifies the router when the onboarding flag changes.
class _RouterRefresh extends ChangeNotifier {
  void notify() => notifyListeners();
}

DateTime? parseDayKey(String? value) {
  final v = int.tryParse(value ?? '');
  if (v == null || v < 20000101 || v > 29991231) return null;
  final day = DateTime(v ~/ 10000, (v ~/ 100) % 100, v % 100);
  return day;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(settingsProvider, (_, _) => refresh.notify());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final settings = ref.read(settingsProvider).value;
      if (settings == null) return null;
      final atWelcome = state.matchedLocation == '/welcome';
      if (!settings.onboardingDone && !atWelcome) return '/welcome';
      if (settings.onboardingDone && atWelcome) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/sales', builder: (_, _) => const SalesHubScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/people', builder: (_, _) => const PeopleScreen())]),
          StatefulShellBranch(
            routes: [GoRoute(path: '/history', builder: (_, s) => HistoryScreen(initialTab: s.uri.queryParameters['tab']))],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (_, state) => ReportsScreen(initialDay: parseDayKey(state.uri.queryParameters['day'])),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/people/new', builder: (_, _) => const PersonFormScreen()),
      GoRoute(path: '/people/:id', builder: (_, s) => PersonDetailScreen(personId: s.pathParameters['id']!)),
      GoRoute(path: '/people/:id/edit', builder: (_, s) => PersonFormScreen(personId: s.pathParameters['id'])),
      GoRoute(
        path: '/payment/new',
        builder: (_, s) => FormatPrefs.revealed(child: PaymentFormScreen(initialPersonId: s.uri.queryParameters['personId'])),
      ),
      GoRoute(path: '/payment/:id', builder: (_, s) => PaymentDetailScreen(paymentId: s.pathParameters['id']!)),
      GoRoute(path: '/payment/:id/edit', builder: (_, s) => FormatPrefs.revealed(child: PaymentFormScreen(paymentId: s.pathParameters['id']))),
      GoRoute(path: '/expense/new', builder: (_, _) => FormatPrefs.revealed(child: const ExpenseFormScreen())),
      GoRoute(path: '/expense/:id', builder: (_, s) => ExpenseDetailScreen(expenseId: s.pathParameters['id']!)),
      GoRoute(path: '/expense/:id/edit', builder: (_, s) => FormatPrefs.revealed(child: ExpenseFormScreen(expenseId: s.pathParameters['id']))),
      GoRoute(
        path: '/sale/new',
        builder: (_, s) => FormatPrefs.revealed(child: SaleFormScreen(initialCustomerId: s.uri.queryParameters['customerId'])),
      ),
      GoRoute(path: '/sale/:id', builder: (_, s) => SaleDetailScreen(saleId: s.pathParameters['id']!)),
      GoRoute(path: '/sale/:id/edit', builder: (_, s) => FormatPrefs.revealed(child: SaleFormScreen(saleId: s.pathParameters['id']))),
      GoRoute(path: '/customer/new', builder: (_, _) => const CustomerFormScreen()),
      GoRoute(path: '/customer/:id', builder: (_, s) => CustomerDetailScreen(customerId: s.pathParameters['id']!)),
      GoRoute(path: '/customer/:id/edit', builder: (_, s) => CustomerFormScreen(customerId: s.pathParameters['id'])),
      GoRoute(
        path: '/incoming/new',
        builder: (_, s) => FormatPrefs.revealed(child: IncomingFormScreen(
          initialCustomerId: s.uri.queryParameters['customerId'],
          initialSaleId: s.uri.queryParameters['saleId'],
        )),
      ),
      GoRoute(path: '/incoming/:id', builder: (_, s) => IncomingDetailScreen(paymentId: s.pathParameters['id']!)),
      GoRoute(path: '/sales-report', builder: (_, _) => const SalesReportScreen()),
      GoRoute(path: '/product-report/:id', builder: (_, s) => ProductReportScreen(productId: s.pathParameters['id']!)),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/settings/products', builder: (_, _) => const ProductsScreen()),
      GoRoute(path: '/settings/backup', builder: (_, _) => const BackupScreen()),
      GoRoute(path: '/settings/deleted', builder: (_, _) => const DeletedRecordsScreen()),
      GoRoute(path: '/settings/categories', builder: (_, _) => const ExpenseCategoriesScreen()),
      GoRoute(
        path: '/settings/pin',
        builder: (_, s) => PinSetupScreen(
          mode: PinMode.values.firstWhere(
            (m) => m.name == s.uri.queryParameters['mode'],
            orElse: () => PinMode.create,
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Bottom navigation: Home, Sales, People, History, Reports.
class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        // A ruled line separates the page from the navigation, as on paper.
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.point_of_sale_outlined),
              selectedIcon: const Icon(Icons.point_of_sale),
              label: l.navSales,
            ),
            NavigationDestination(
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups),
              label: l.navPeople,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long),
              label: l.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart),
              label: l.navReports,
            ),
          ],
        ),
      ),
    );
  }
}
