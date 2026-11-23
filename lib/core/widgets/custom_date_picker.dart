import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/language/languages.dart';
import '../../config/res/config_imports.dart';
import '../navigation/navigator.dart';

Future<DateTime?> showCustomDatePicker({
  TextEditingController? controller,
  String? dateFormat,
  BuildContext? context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  SelectableDayPredicate? selectableDayPredicate,
}) async {
  final pickerContext = context ?? Go.context;
  final first = DateUtils.dateOnly(firstDate ?? DateTime.now());
  final last = DateUtils.dateOnly(
    lastDate ?? DateTime.now().add(const Duration(days: 365 * 4)),
  );
  final requested = DateUtils.dateOnly(initialDate ?? DateTime.now());
  final initial = requested.isBefore(first)
      ? first
      : requested.isAfter(last)
      ? last
      : requested;
  final DateTime? pickedDate = await showDatePicker(
    locale: Localizations.localeOf(pickerContext),
    context: pickerContext,
    initialDate: initial,
    firstDate: first,
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    lastDate: last,
    selectableDayPredicate: selectableDayPredicate,
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).extension<AppColorTheme>() != null
              ? Theme.of(context).colorScheme
              : const ColorScheme.light(
                  primary: AppColors.primary,
                  onPrimary: AppColors.white,
                  onSurface: AppColors.primary,
                ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: context.appColor(AppColors.primary),
            ),
          ),
        ),
        child: child!,
      );
    },
  );
  if (pickedDate != null && controller != null && pickerContext.mounted) {
    final String formattedDate = DateFormat(
      dateFormat ?? 'EEE, M/d/y',
      Languages.currentLanguage.locale.languageCode,
    ).format(pickedDate);
    controller.text = formattedDate;
  }
  return pickedDate;
}
