/// Errors that the UI turns into a friendly message.
enum AppErrorCode {
  invalidAmount,
  nameRequired,
  purposeRequired,
  descriptionRequired,
  personNotFound,
  personDeleted,
  categoryNotFound,
  categoryInUse,
  recordNotFound,
  duplicateName,
  customerNotFound,
  customerArchived,
  customerHasRecords,
  productNotFound,
  saleNotFound,
  saleHasPayments,
  saleTotalBelowPayments,
  customerLocked,
  linesRequired,
  invalidQuantity,
  overAllocation,
  unallocatedAmount,
  duplicateCheque,
  chequeDetailsRequired,
  invalidConfirmedAmount,
  invalidChequeChange,
}

class AppException implements Exception {
  const AppException(this.code, [this.detail]);
  final AppErrorCode code;
  final String? detail;

  @override
  String toString() => 'AppException($code${detail == null ? '' : ': $detail'})';
}
