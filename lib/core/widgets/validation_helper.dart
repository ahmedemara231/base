import 'package:flutter/material.dart';

class ValidationHost<T> extends FormField<T> {
  final Widget Function(FormFieldState<T> state) builderWidget;
  final AutovalidateMode validationMode;
  ValidationHost({
    super.key,
    required this.builderWidget,
    required FormFieldValidator<T> super.validator,
    this.validationMode = AutovalidateMode.onUserInteraction,
    super.onSaved,
    super.initialValue,
  }) : super(
         builder: (field) => builderWidget(field),
         autovalidateMode: validationMode,
       );
}

//
