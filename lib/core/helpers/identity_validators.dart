part of 'validators.dart';

abstract final class IdentityValidators {
  static final RegExp _name = RegExp(r"^[\p{L}\p{M} '’\-]+$", unicode: true);

  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);

  static String normalizeEgyptianMobile(String value) =>
      value.trim().replaceAll(RegExp(r'[ ()\-]'), '');

  static bool isValidName(
    String value, {
    int maxLength = Validators.nameMaxLength,
    bool isRequired = true,
  }) {
    final String name = value.trim();
    if (name.isEmpty) return !isRequired;
    return name.runes.length <= maxLength &&
        _name.hasMatch(name) &&
        _letter.hasMatch(name);
  }

  static bool isValidEgyptianMobile(String value, {bool isRequired = true}) {
    final String phone = normalizeEgyptianMobile(value);
    if (phone.isEmpty) return !isRequired;
    return RegExp(
      r'^(?:01[0125][0-9]{8}|\+201[0125][0-9]{8})$',
    ).hasMatch(phone);
  }

  static bool isValidEgyptianNationalId(
    String value, {
    bool isRequired = true,
  }) => value.trim().isEmpty
      ? !isRequired
      : RegExp(r'^[0-9]{14}$').hasMatch(value.trim());

  static String? validateFullName(String? value) => validateName(
    value,
    maxLength: Validators.fullNameMaxLength,
    isRequired: false,
  );

  static String? validateGender(String? value, {bool isRequired = false}) {
    if (value == null || value.isEmpty) {
      return isRequired ? LocaleKeys.pleaseEnterTheGender : null;
    }
    return value == 'male' || value == 'female'
        ? null
        : LocaleKeys.accountGenderValidation;
  }

  static String? validateBirthDate(String? value, {bool isRequired = false}) {
    if (!Validators.isNonBlank(value)) {
      return isRequired ? LocaleKeys.accountBirthDateRequired : null;
    }
    final String date = value!.trim();
    if (!RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(date)) {
      return LocaleKeys.accountBirthDateValidation;
    }
    final DateTime? parsed = DateTime.tryParse(date);
    return parsed != null &&
            parsed.year >= 1 &&
            parsed.toIso8601String().startsWith(date)
        ? null
        : LocaleKeys.accountBirthDateValidation;
  }

  static String? validateName(
    String? value, {
    String? fieldTitle,
    int maxLength = Validators.nameMaxLength,
    bool isRequired = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      if (!isRequired) return null;
      return Validators._requiredMessage(
        fieldTitle: fieldTitle,
        fallback: LocaleKeys.accountNameRequired,
      );
    } else if (value.trim().runes.length > maxLength) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.accountNameTooLong, {'max': maxLength}),
        fieldTitle,
      );
    } else if (!isValidName(value, maxLength: maxLength)) {
      return Validators._fieldMessage(
        LocaleKeys.accountNameValidation,
        fieldTitle,
      );
    }
    return null;
  }

  static String? validateIdentityNumber(String? value, {String? fieldTitle}) {
    if (value == null || value.trim().isEmpty) {
      return Validators._requiredMessage(
        fieldTitle: fieldTitle,
        fallback: LocaleKeys.validationIdentityRequired,
      );
    } else if (value.length < 10 || value.length > 255) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.validationIdentityLength, {
          'min': 10,
          'max': 255,
        }),
        fieldTitle,
      );
    }
    return null;
  }

  static String? validateAge(
    String? value, {
    String? fieldTitle,
    bool isRequired = false,
  }) {
    if (value == null || value.isEmpty) {
      if (isRequired) {
        return Validators._requiredMessage(fieldTitle: fieldTitle);
      }
      return null;
    } else if (num.tryParse(value) == null) {
      return Validators._fieldMessage(
        LocaleKeys.theAgeMustBeANumber,
        fieldTitle,
      );
    } else {
      final age = num.parse(value);
      if (age < 18 || age > 150) {
        return Validators._fieldMessage(
          LocaleKeys.theAgeMustBeAtLeast18YearsOld,
          fieldTitle,
        );
      }
    }

    return null;
  }

  static String? validateEgyptianMobile(
    String? value, {
    bool isRequired = false,
  }) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? LocaleKeys.accountPhoneRequired : null;
    }
    return isValidEgyptianMobile(value)
        ? null
        : Validators._message(LocaleKeys.accountEgyptianMobileValidation, {
            'internationalExample': '+201012345678',
          });
  }

  static String? validateEgyptianNationalId(
    String? value, {
    bool isRequired = false,
  }) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? LocaleKeys.accountNationalIdRequired : null;
    }
    return isValidEgyptianNationalId(value)
        ? null
        : Validators._message(LocaleKeys.accountNationalIdValidation, {
            'length': Validators.nationalIdLength,
          });
  }

  static String? validatePhone(String? value, {String? message}) {
    if (value?.trim().isEmpty ?? true) {
      return message ?? LocaleKeys.accountPhoneRequired;
    } else if (!value!.startsWith('5')) {
      return LocaleKeys.thePhoneMustStartsWith5;
    } else if (value.length != 9) {
      return LocaleKeys.phoneShouldBe9Digits;
    } else if (!RegExp(
          r'^(5)(5|0|3|6|4|9|1|8|7)([0-9]{7})$',
        ).hasMatch(value.trim()) ||
        value.length < 9) {
      return message ?? LocaleKeys.phoneValidation;
    }

    return null;
  }
}
