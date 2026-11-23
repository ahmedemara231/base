part of 'validators.dart';

abstract final class CredentialValidators {
  static final RegExp _emailLocalPart = RegExp(
    r"^[a-zA-Z0-9!#$%&'*+/=?^_`{|}~\-]+(?:\.[a-zA-Z0-9!#$%&'*+/=?^_`{|}~\-]+)*$",
  );

  static final RegExp _quotedEmailLocalPart = RegExp(
    r'^"([\x01-\x08\x0b\x0c\x0e-\x1f!#-\[\]-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*"$',
  );

  static final RegExp _domainLabel = RegExp(
    r'^[a-zA-Z0-9\u00a1-\uffff](?:[a-zA-Z0-9\u00a1-\uffff\-]*[a-zA-Z0-9\u00a1-\uffff])?$',
    unicode: true,
  );

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String normalizeOtpCode(String value) => value.trim();

  static bool isValidEmail(String value) {
    final String email = value.trim();
    if (email.runes.length > Validators.emailMaxLength ||
        RegExp(r'[\r\n]').hasMatch(email)) {
      return false;
    }
    final int separator = email.lastIndexOf('@');
    if (separator < 1) return false;
    final String local = email.substring(0, separator);
    final String domain = email.substring(separator + 1);
    if (local.length > Validators.emailLocalPartMaxLength ||
        (!_emailLocalPart.hasMatch(local) &&
            !_quotedEmailLocalPart.hasMatch(local))) {
      return false;
    }
    if (domain == 'localhost') return true;
    if (domain.startsWith('[') && domain.endsWith(']')) {
      return InternetAddress.tryParse(domain.substring(1, domain.length - 1)) !=
          null;
    }
    final List<String> labels = domain.split('.');
    return labels.length >= 2 &&
        labels.every(
          (label) => label.runes.length <= 63 && _domainLabel.hasMatch(label),
        ) &&
        RegExp(
          r'^(?:[a-zA-Z\u00a1-\uffff\-]{2,63}|xn--[a-zA-Z0-9]{1,59})$',
          unicode: true,
        ).hasMatch(labels.last);
  }

  static bool isValidOtpCode(String value) =>
      RegExp(r'^[0-9]{6}$').hasMatch(normalizeOtpCode(value));

  static String? validateGoogleToken(String? value) =>
      Validators.isNonBlank(value) ? null : LocaleKeys.googleSignInFailed;

  static String? validateOtpCode(String? value, {String? fieldTitle}) {
    if (value == null || value.trim().isEmpty) {
      return Validators._requiredMessage(
        fieldTitle: fieldTitle,
        fallback: LocaleKeys.accountOtpRequired,
      );
    } else if (!isValidOtpCode(value)) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.accountOtpValidation, {
          'length': Validators.otpLength,
        }),
        fieldTitle,
      );
    }

    return null;
  }

  static String? validateEmail(String? value, {String? fieldTitle}) {
    if (value?.trim().isEmpty ?? true) {
      return Validators._requiredMessage(
        fieldTitle: fieldTitle,
        fallback: LocaleKeys.accountEmailRequired,
      );
    }
    final String email = value!.trim();
    if (email.runes.length > Validators.emailMaxLength) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.accountEmailTooLong, {
          'max': Validators.emailMaxLength,
        }),
        fieldTitle,
      );
    }
    if (email.lastIndexOf('@') > Validators.emailLocalPartMaxLength) {
      return Validators._fieldMessage(
        Validators._message(LocaleKeys.accountEmailLocalPartTooLong, {
          'max': Validators.emailLocalPartMaxLength,
        }),
        fieldTitle,
      );
    }
    if (!isValidEmail(email)) {
      return Validators._fieldMessage(LocaleKeys.mailValidation, fieldTitle);
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.passRequiredValidation;
    }

    if (value.trim().isEmpty) {
      return LocaleKeys.accountPasswordWhitespaceValidation;
    }

    if (value.runes.length < Validators.passwordMinLength) {
      return Validators._message(LocaleKeys.accountPasswordTooShort, {
        'min': Validators.passwordMinLength,
      });
    }

    return null;
  }

  /// Login submits existing credentials exactly, without a creation policy.
  static String? validateLoginPassword(String? value) =>
      value == null || value.isEmpty ? LocaleKeys.passRequiredValidation : null;

  static String? validatePasswordConfirmation(
    String? value, {
    required String? password,
  }) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.accountPasswordConfirmationRequired;
    }

    if (password != null && value != password) {
      return LocaleKeys.confirmValidation;
    }

    return validatePassword(value);
  }
}
