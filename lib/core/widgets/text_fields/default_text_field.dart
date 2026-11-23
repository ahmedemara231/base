import '../app_typography_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../config/res/config_imports.dart';
import '../../../config/language/locale_keys.g.dart';
import '../app_text.dart';
import '../buttons/app_control_theme.dart';
import '../buttons/app_glass_press_surface.dart';
part 'text_field_input.dart';
part 'text_field_decoration.dart';
part 'default_text_field_state.dart';

enum TitleStatus { withTitle, withoutTitle }

class DefaultTextField extends StatefulWidget {
  final double? borderRadius;
  final TitleStatus withTitle;
  final String? title;
  final bool secure;
  final TextInputType inputType;
  final Iterable<String>? autofillHints;
  final TextEditingController? controller;
  final String? initialValue;
  final bool enabled;
  final FormFieldValidator<String?>? validator;
  final AutovalidateMode autovalidateMode;
  final String? label;
  final Function(String?)? onSubmitted;
  final VoidCallback? onEditingComplete;
  final InputDecoration? decoration;
  final Color? fillColor;
  final Widget? prefixIcon;
  final bool readOnly;
  final bool filled;

  /// Uses a standard-quality glass surface for filled inputs. Explicitly
  /// unfilled or collapsed inputs and reduced-transparency settings keep their
  /// plain surface. Collapsed inputs share their surrounding control's surface.
  final bool useGlass;
  final int? maxLength;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final EdgeInsetsGeometry? contentPadding;
  final GestureTapCallback? onTap;
  final String? suffixText;
  /// Defaults to [TextInputAction.next], which moves focus to the next
  /// focusable field (for example, email to password) without manually creating
  /// [FocusNode]s. Leave [onEditingComplete] unset to keep this default behavior.
  /// Use [TextInputAction.done] for the final field in a form.
  final TextInputAction action;
  final bool autoFocus;
  final FocusNode? focusNode;
  final Widget? prefixWidget;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final bool? isPassword;

  /// Multiline fields default to seven lines; null allows unlimited growth.
  final int? maxLines;
  final int? minLines;
  final bool? hasBorderColor;
  final Color? borderColor;
  final void Function(String?)? onChanged;
  final bool closeWhenTapOutSide;
  final TextStyle? style;
  final String? upperTitle;

  const DefaultTextField({
    super.key,
    this.title,
    this.borderRadius,
    this.secure = false,
    this.inputType = TextInputType.text,
    this.autofillHints,
    this.borderColor,
    this.onTap,
    this.controller,
    this.initialValue,
    this.enabled = true,
    this.contentPadding,
    this.closeWhenTapOutSide = true,
    this.hasBorderColor = true,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.label,
    this.onSubmitted,
    this.onEditingComplete,
    this.decoration,
    this.isPassword = false,
    this.fillColor,
    this.inputFormatters,
    this.prefixIcon,
    this.prefixWidget,
    this.maxLength,
    this.filled = true,
    this.useGlass = true,
    this.readOnly = false,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.action = TextInputAction.next,
    this.focusNode,
    this.autoFocus = false,
    this.suffixText,
    this.suffixIcon,
    this.maxLines = 7,
    this.minLines,
    this.onChanged,
    this.style,
  }) : assert(initialValue == null || controller == null),
       upperTitle = null,
       withTitle = TitleStatus.withoutTitle;

  const DefaultTextField.withTitle({
    super.key,
    this.title,
    this.borderRadius,
    this.secure = false,
    this.inputType = TextInputType.text,
    this.autofillHints,
    this.borderColor,
    this.onTap,
    this.controller,
    this.initialValue,
    this.enabled = true,
    this.contentPadding,
    this.closeWhenTapOutSide = true,
    this.hasBorderColor = true,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.label,
    this.onSubmitted,
    this.onEditingComplete,
    this.decoration,
    this.isPassword = false,
    this.fillColor,
    this.inputFormatters,
    this.prefixIcon,
    this.prefixWidget,
    this.maxLength,
    this.filled = true,
    this.useGlass = true,
    this.readOnly = false,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.action = TextInputAction.next,
    this.focusNode,
    this.autoFocus = false,
    this.suffixText,
    this.suffixIcon,
    this.maxLines = 7,
    this.minLines,
    this.onChanged,
    this.style,
    required this.upperTitle,
  }) : assert(initialValue == null || controller == null),
       withTitle = TitleStatus.withTitle;

  @override
  State<DefaultTextField> createState() => _DefaultTextFieldState();
}

List<String> _getAutoFillHints(TextInputType inputType) {
  if (inputType == TextInputType.emailAddress) {
    return [AutofillHints.email];
  } else if (inputType == TextInputType.datetime) {
    return [AutofillHints.birthday];
  } else if (inputType == TextInputType.phone) {
    return [AutofillHints.telephoneNumber];
  } else if (inputType == TextInputType.url) {
    return [AutofillHints.url];
  }
  return [AutofillHints.name, AutofillHints.username];
}
