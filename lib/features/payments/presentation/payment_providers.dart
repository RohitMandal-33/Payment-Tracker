import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/payment_models.dart';

final paymentsProvider = StreamProvider.autoDispose.family<List<PaymentWithPerson>, PaymentFilter>(
  (ref, filter) => ref.watch(paymentsRepositoryProvider).watchPayments(filter),
);

final recentPaymentsProvider = StreamProvider.autoDispose<List<PaymentWithPerson>>(
  (ref) => ref.watch(paymentsRepositoryProvider).watchPayments(const PaymentFilter(), limit: 5),
);

final paymentProvider = StreamProvider.autoDispose.family<PaymentWithPerson?, String>(
  (ref, id) => ref.watch(paymentsRepositoryProvider).watchPayment(id),
);

final deletedPaymentsProvider = StreamProvider.autoDispose<List<PaymentWithPerson>>(
  (ref) => ref.watch(paymentsRepositoryProvider).watchDeletedPayments(),
);
