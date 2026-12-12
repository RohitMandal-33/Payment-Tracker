import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/utils/date_ranges.dart';
import '../domain/report_models.dart';

final periodReportProvider = StreamProvider.autoDispose.family<PeriodReport, DateRange>(
  (ref, range) => ref.watch(reportsRepositoryProvider).watchReport(range),
);
