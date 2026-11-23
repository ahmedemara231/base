part of 'validators.dart';

abstract final class NumericValidators {
  static bool isValidCoordinates({
    required double latitude,
    required double longitude,
  }) =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  static bool isPositiveNumber(String value) {
    final num? parsed = num.tryParse(value.trim());
    return parsed != null && parsed.isFinite && parsed > 0;
  }

  static bool isValidPriceRange({required String min, required String max}) {
    final double? minimum = Validators.isNonBlank(min)
        ? double.tryParse(min)
        : null;
    final double? maximum = Validators.isNonBlank(max)
        ? double.tryParse(max)
        : null;
    if (Validators.isNonBlank(min) &&
        (minimum == null || !minimum.isFinite || minimum < 0)) {
      return false;
    }
    if (Validators.isNonBlank(max) &&
        (maximum == null || !maximum.isFinite || maximum < 0)) {
      return false;
    }
    return minimum == null || maximum == null || minimum <= maximum;
  }

  static bool isInteger(String value) => int.tryParse(value.trim()) != null;

  static bool isPositiveInteger(String value) =>
      isInteger(value) && int.parse(value.trim()) > 0;

  static bool isValidRating(int value) => value >= 1 && value <= 5;

  static bool isValidRatings(Iterable<int> values) =>
      values.every(isValidRating);

  static String? validateDowry({required String min, required String max}) {
    final num minNum = num.tryParse(min) ?? 0;
    final num maxNum = num.tryParse(max) ?? 0;

    if (minNum >= maxNum) {
      return LocaleKeys.theMinDowryCanNotBeGreaterThanMax;
    }

    return null;
  }

  static String? validateInteger(
    String? value, {
    String? fieldTitle,
    int min = 0,
    int max = 100,
    bool isRequired = true,
  }) {
    if (value == null || value.isEmpty) {
      if (isRequired) {
        return Validators._requiredMessage(fieldTitle: fieldTitle);
      }
      return null;
    }
    final numValue = int.tryParse(value);
    if (numValue == null) {
      return Validators._fieldMessage(LocaleKeys.validationInteger, fieldTitle);
    }
    if (numValue < min || numValue > max) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.validationNumberRange, {
          'min': min,
          'max': max,
        }),
        fieldTitle,
      );
    }
    return null;
  }

  static String? validateNumeric(
    String? value, {
    String? fieldTitle,
    double min = 0,
    double max = 1000000,
    bool isRequired = true,
  }) {
    if (value == null || value.isEmpty) {
      if (isRequired) {
        return Validators._requiredMessage(fieldTitle: fieldTitle);
      }
      return null;
    }
    final numValue = num.tryParse(value);
    if (numValue == null) {
      return Validators._fieldMessage(LocaleKeys.validationNumber, fieldTitle);
    }
    if (numValue < min || numValue > max) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.validationNumberRange, {
          'min': min,
          'max': max,
        }),
        fieldTitle,
      );
    }
    return null;
  }
}
