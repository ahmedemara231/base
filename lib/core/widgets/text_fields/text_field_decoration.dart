part of 'default_text_field.dart';

extension _TextFieldDecoration on _DefaultTextFieldState {
  InputDecoration _decoration(BuildContext context, bool secure) {
    final bool isLabel = widget.label != null;
    final controls = Theme.of(context).extension<AppControlTheme>();
    final radius = widget.borderRadius ?? controls?.radius ?? AppCircular.r12;
    return widget.decoration ??
        InputDecoration(
          isDense: true,
          errorMaxLines: 3,
          contentPadding: widget.contentPadding,
          counterText: ConstantManager.emptyText,
          filled: widget.filled,
          suffixText: widget.suffixText,
          prefixIcon: widget.isPassword == true
              ? const Icon(Icons.lock_outline, color: Colors.grey)
              : widget.prefixIcon,
          suffixIcon: widget.isPassword == true
              ? IconButton(
                  tooltip: secure
                      ? LocaleKeys.showPassword
                      : LocaleKeys.hidePassword,
                  onPressed: () => _isSecure.value = !secure,
                  icon: Icon(
                    secure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.grey,
                  ),
                )
              : widget.suffixIcon,
          prefix: widget.prefixWidget,
          fillColor: context.appColor(
            widget.fillColor ?? AppColors.white,
            surface: true,
          ),
          hintText: widget.title,
          label: isLabel ? Text(widget.label!) : null,
          labelStyle: isLabel
              ? TextStyle(color: context.appColor(AppColors.primary))
              : null,
          hintStyle: TextStyle(
            fontSize: 13,
            color: Theme.of(context).extension<AppColorTheme>() == null
                ? Colors.grey[600]
                : context.appColor(AppColors.sokoonMuted),
            fontWeight: FontWeight.w300,
            fontFamily:
                Theme.of(context).extension<AppTypographyTheme>()?.bodyFamily ??
                ConstantManager.fontFamily,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: widget.hasBorderColor == true
                ? BorderSide(
                    color: context.appColor(
                      widget.borderColor ?? AppColors.border,
                    ),
                  )
                : BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: context.appColor(AppColors.primary)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.error,
              width: 2,
            ),
          ),
          disabledBorder: controls?.useThemeColors == true
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(radius),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: .5),
                  ),
                )
              : null,
        );
  }
}
