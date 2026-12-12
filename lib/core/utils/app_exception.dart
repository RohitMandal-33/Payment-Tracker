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
}

class AppException implements Exception {
  const AppException(this.code, [this.detail]);
  final AppErrorCode code;
  final String? detail;

  @override
  String toString() => 'AppException($code${detail == null ? '' : ': $detail'})';
}
