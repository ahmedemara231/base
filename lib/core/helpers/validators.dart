import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import '../../config/language/locale_keys.g.dart';
part 'credential_validators.dart';
part 'identity_validators.dart';
part 'media_validators.dart';
part 'property_validators.dart';
part 'numeric_validators.dart';

/// The single entry point for client input validation and normalization.
/// Uniqueness, credentials, OTP state, and Django password checks stay server-side.
class Validators {
  static const int nameMaxLength = 50;
  static const int fullNameMaxLength = 100;
  static const int emailMaxLength = 254;
  static const int emailLocalPartMaxLength = 64;
  static const int passwordMinLength = 8;
  static const int otpLength = 6;
  static const int nationalIdLength = 14;
  static const int accountImageMaxBytes = 10 * 1024 * 1024;
  static const int accountImageMaxMegabytes =
      accountImageMaxBytes ~/ (1024 * 1024);
  static const int chatMessageMaxLength = 5000;
  static const Duration propertyVideoMaxDuration = Duration(seconds: 60);
  static const Duration propertyVideoMinDuration = Duration(seconds: 1);
  static const int propertyMinPhotoCount = 10;
  static const int propertyMaxPhotoCount = 25;
  static final TextInputFormatter asciiDigitsOnly =
      FilteringTextInputFormatter.digitsOnly;

  static TextEditingValue formatLocalizedDigits(
    TextEditingValue oldValue,
    TextEditingValue newValue, {
    bool allowNegative = false,
    bool allowDecimal = false,
  }) {
    final TextEditingValue normalized = newValue.copyWith(
      text: String.fromCharCodes(
        newValue.text.runes.map((rune) {
          if (rune >= 0x0660 && rune <= 0x0669) return rune - 0x0660 + 0x30;
          if (rune >= 0x06f0 && rune <= 0x06f9) return rune - 0x06f0 + 0x30;
          if (allowDecimal && rune == 0x066b) return 0x2e;
          return rune;
        }),
      ),
    );
    if (allowNegative || allowDecimal) {
      final String sign = allowNegative ? '-?' : '';
      final String decimal = allowDecimal ? r'(\.[0-9]*)?' : '';
      return RegExp('^$sign[0-9]*$decimal\$').hasMatch(normalized.text)
          ? normalized
          : oldValue;
    }
    return asciiDigitsOnly.formatEditUpdate(oldValue, normalized);
  }

  // Quoted local parts and domain literals follow Django's EmailValidator:
  // https://github.com/django/django/blob/stable/5.2.x/django/core/validators.py

  static String normalizeVisitTime(String value) =>
      RegExp(r'^[0-9]{2}:[0-9]{2}$').hasMatch(value) ? '$value:00' : value;

  static bool isNonBlank(String? value) => value?.trim().isNotEmpty ?? false;
  static String? skipValidation<T>(T? value) => null;

  static String _message(String template, Map<String, Object> values) {
    return values.entries.fold(template, (message, entry) {
      final Object value = entry.value;
      final String text =
          value is num && value.isFinite && value == value.roundToDouble()
          ? '${value.toInt()}'
          : '$value';
      return message.replaceAll('{${entry.key}}', text);
    });
  }

  static String _requiredMessage({String? fieldTitle, String? fallback}) =>
      isNonBlank(fieldTitle)
      ? _message(LocaleKeys.validationFieldRequired, {'field': fieldTitle!})
      : fallback ?? LocaleKeys.fillField;

  static String _fieldMessage(String message, String? fieldTitle) =>
      isNonBlank(fieldTitle) ? '$fieldTitle: $message' : message;

  static String? validateRequired<T>(T? value, {String? message}) =>
      value == null || (value is String && value.trim().isEmpty)
      ? message ?? LocaleKeys.fillField
      : null;

  static bool hasMinimumLength(String value, int minimum) =>
      value.trim().length >= minimum;

  static bool isValidChatContent(String value) =>
      isNonBlank(value) && value.trim().length <= chatMessageMaxLength;

  static String? validateChatMessage(String? value, {String? fieldTitle}) {
    final regex = RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$');
    final emptyRegex = RegExp(r'^(?!\s*$).+');
    if (value == null || value.isEmpty) {
      return null;
    }

    if (!emptyRegex.hasMatch(value)) {
      return _requiredMessage(
        fieldTitle: fieldTitle,
        fallback: LocaleKeys.chatMessageRequired,
      );
    }

    if (!regex.hasMatch(value)) {
      return _fieldMessage(LocaleKeys.chatMessageLettersValidation, fieldTitle);
    }

    return null;
  }

  static String? validateEmpty(String? value, {String? fieldTitle}) {
    if (value == null || value.trim().isEmpty) {
      return _requiredMessage(fieldTitle: fieldTitle);
    } else if (RegExp(r'[<>]').hasMatch(value)) {
      return _fieldMessage(LocaleKeys.scripInjectionValidate, fieldTitle);
    }

    return null;
  }

  static String? validateString(
    String? value, {
    String? fieldTitle,
    int min = 0,
    int max = 255,
    bool isRequired = true,
  }) {
    if (value == null || value.isEmpty) {
      if (isRequired) {
        return _requiredMessage(fieldTitle: fieldTitle);
      }
      return null;
    }
    if (value.length < min) {
      return _fieldMessage(
        _message(LocaleKeys.validationMinLength, {'min': min}),
        fieldTitle,
      );
    }
    if (value.length > max) {
      return _fieldMessage(
        _message(LocaleKeys.validationMaxLength, {'max': max}),
        fieldTitle,
      );
    }
    return null;
  }

  static String? noValidate(String value) {
    if (RegExp(r'[<>]').hasMatch(value)) {
      return LocaleKeys.scripInjectionValidate;
    } else {
      return null;
    }
  }
}
