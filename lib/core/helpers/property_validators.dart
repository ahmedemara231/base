part of 'validators.dart';

abstract final class PropertyValidators {
  static bool isValidPropertyBasics({
    required Iterable<String> requiredFields,
    required Iterable<String> positiveNumbers,
    required String floor,
    required bool hasValidLocation,
  }) =>
      requiredFields.every(Validators.isNonBlank) &&
      positiveNumbers.every(NumericValidators.isPositiveInteger) &&
      (floor.trim().isEmpty || NumericValidators.isInteger(floor)) &&
      hasValidLocation;

  static bool isValidPropertyPricing({
    required String monthlyPrice,
    required String rentalDuration,
    required String rentalUnit,
    required String suitableFor,
    required String description,
  }) =>
      NumericValidators.isPositiveNumber(monthlyPrice) &&
      NumericValidators.isPositiveInteger(rentalDuration) &&
      Validators.isNonBlank(rentalUnit) &&
      Validators.isNonBlank(suitableFor) &&
      Validators.hasMinimumLength(description, 10);

  static bool isValidVisitSelection({
    required int selectedDayIndex,
    required int dayCount,
    required Object? selectedTime,
  }) =>
      selectedDayIndex >= 0 &&
      selectedDayIndex < dayCount &&
      selectedTime != null;
}
