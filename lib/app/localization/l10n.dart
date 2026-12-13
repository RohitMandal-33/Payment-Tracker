import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../core/utils/app_exception.dart';
import '../../shared/models/enums.dart';
import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension PersonCategoryText on PersonCategory {
  String label(AppLocalizations l) => switch (this) {
    PersonCategory.driver => l.categoryDriver,
    PersonCategory.labour => l.categoryLabour,
    PersonCategory.client => l.categoryClient,
    PersonCategory.employee => l.categoryEmployee,
  };

  String pluralLabel(AppLocalizations l) => switch (this) {
    PersonCategory.driver => l.categoryDrivers,
    PersonCategory.labour => l.categoryLabourers,
    PersonCategory.client => l.categoryClients,
    PersonCategory.employee => l.categoryEmployees,
  };
}

extension PaymentTypeText on PaymentType {
  String label(AppLocalizations l) => switch (this) {
    PaymentType.advance => l.typeAdvance,
    PaymentType.normal => l.typeNormal,
  };
}

/// Built-in categories are shown in the owner's language; custom ones as typed.
String expenseCategoryName(ExpenseCategory c, AppLocalizations l) => switch (c.systemKey) {
  'fuel' => l.expenseCatFuel,
  'packaging' => l.expenseCatPackaging,
  'food' => l.expenseCatFood,
  'transport' => l.expenseCatTransport,
  'vehicle' => l.expenseCatVehicle,
  'materials' => l.expenseCatMaterials,
  'other' => l.expenseCatOther,
  _ => c.name,
};

/// Quick purpose suggestions on the payment screen, in display order.
List<String> purposeSuggestions(AppLocalizations l) => [
  l.purposeDailyWages,
  l.purposeSalary,
  l.purposeFuel,
  l.purposeTravel,
  l.purposeFood,
  l.purposeLoading,
  l.purposeTransport,
  l.purposeMaterial,
  l.purposeAdvance,
  l.purposeOther,
];

/// Description suggestions for each built-in expense category.
List<String> expenseSuggestions(String? iconKey, AppLocalizations l) => switch (iconKey) {
  'fuel' => [l.suggestDiesel, l.suggestPetrol, l.suggestEngineOil],
  'packaging' => [l.suggestSacks, l.suggestPlasticBags, l.suggestRope],
  'food' => [l.suggestTea, l.suggestLunch, l.suggestWater],
  'transport' => [l.suggestTruckRent, l.suggestTractorRent, l.suggestBusFare],
  'vehicle' => [l.suggestTyre, l.suggestEngineOil, l.suggestServicing],
  'materials' => [l.suggestTools, l.suggestStationery, l.suggestSacks],
  _ => const [],
};

String errorMessage(Object error, AppLocalizations l) {
  if (error is AppException) {
    return switch (error.code) {
      AppErrorCode.invalidAmount => l.invalidAmountError,
      AppErrorCode.nameRequired => l.nameRequiredError,
      AppErrorCode.purposeRequired => l.purposeRequiredError,
      AppErrorCode.descriptionRequired => l.descriptionRequiredError,
      AppErrorCode.personDeleted => l.errorPersonDeleted,
      AppErrorCode.categoryInUse => l.categoryInUseMessage,
      AppErrorCode.categoryNotFound => l.errorCategoryMissing,
      AppErrorCode.personNotFound || AppErrorCode.recordNotFound => l.recordNotFound,
      AppErrorCode.duplicateName => l.errDuplicateName,
      AppErrorCode.customerNotFound => l.errCustomerNotFound,
      AppErrorCode.customerArchived => l.errCustomerArchived,
      AppErrorCode.customerHasRecords => l.errCustomerHasRecords,
      AppErrorCode.productNotFound => l.errProductNotFound,
      AppErrorCode.saleNotFound => l.errSaleNotFound,
      AppErrorCode.saleHasPayments => l.errSaleHasPayments,
      AppErrorCode.saleTotalBelowPayments => l.errSaleTotalBelowPayments,
      AppErrorCode.customerLocked => l.errCustomerLocked,
      AppErrorCode.linesRequired => l.errLinesRequired,
      AppErrorCode.invalidQuantity => l.invalidQuantityError,
      AppErrorCode.overAllocation => l.errOverAllocation,
      AppErrorCode.unallocatedAmount => l.errUnallocated,
      AppErrorCode.duplicateCheque => l.errDuplicateCheque,
      AppErrorCode.chequeDetailsRequired => l.errChequeDetailsRequired,
      AppErrorCode.invalidConfirmedAmount => l.errInvalidConfirmed,
      AppErrorCode.invalidChequeChange => l.errInvalidChequeChange,
    };
  }
  return l.errorGeneric;
}
