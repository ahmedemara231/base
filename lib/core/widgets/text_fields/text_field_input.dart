part of 'default_text_field.dart';

class _TextFieldInput extends StatelessWidget {
  const _TextFieldInput({required this.owner, required this.secure});
  final _DefaultTextFieldState owner;
  final bool secure;
  @override
  Widget build(BuildContext context) {
    final decoration = owner
        ._decoration(context, secure)
        .applyDefaults(Theme.of(context).inputDecorationTheme);
    final Color fill =
        decoration.fillColor ?? Theme.of(context).colorScheme.surface;
    final bool glass =
        owner.widget.useGlass &&
        owner.widget.enabled &&
        Theme.of(context).extension<AppControlTheme>()?.useGlass != false &&
        decoration.isCollapsed != true &&
        decoration.filled == true &&
        fill.a > 0 &&
        !GlassAccessibilityData.of(context).reduceTransparency &&
        !MediaQuery.highContrastOf(context);
    final border = decoration.enabledBorder ?? decoration.border;
    final BorderRadius radius = border is OutlineInputBorder
        ? border.borderRadius
        : BorderRadius.circular(owner.widget.borderRadius ?? AppCircular.r12);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool minimal =
        GlassAdaptiveScopeData.maybeOf(context)?.effectiveQuality ==
        GlassQuality.minimal;
    final settings =
        (GlassThemeData.of(
                  context,
                ).settingsFor(context)?.applyTo(const LiquidGlassSettings()) ??
                const LiquidGlassSettings())
            .copyWith(
              glassColor: fill.withValues(
                alpha: minimal ? .98 : fill.a * (dark ? .78 : .72),
              ),
              blur: minimal ? 0 : (dark ? 8 : 6),
              thickness: 18,
              chromaticAberration: 0,
            );

    // Paint below the native field so caret handles, floating labels and
    // validation remain unclipped. The field owns all input and form state.
    return AppGlassPressSurface(
      enabled: glass && owner.widget.enabled,
      background: glass
          ? ClipRRect(
              borderRadius: radius,
              child: GlassContainer(
                quality: GlassQuality.standard,
                useOwnLayer: true,
                shape: LiquidRoundedRectangle(borderRadius: radius.topLeft.x),
                settings: settings,
              ),
            )
          : const SizedBox.shrink(),
      child: TextFormField(
        autovalidateMode: owner.widget.autovalidateMode,
        controller: owner.widget.controller,
        initialValue: owner.widget.initialValue,
        enabled: owner.widget.enabled,
        onChanged: owner.widget.onChanged,
        inputFormatters: owner.widget.inputFormatters,
        obscureText: owner.widget.isPassword == true
            ? secure
            : owner.widget.secure,
        onTap: owner.widget.onTap,
        onTapOutside: (event) {
          if (owner.widget.closeWhenTapOutSide == true) {
            FocusScope.of(context).unfocus();
          }
        },
        keyboardType: owner.widget.inputType,
        autofillHints:
            owner.widget.autofillHints ??
            (owner.widget.isPassword == true || owner.widget.secure
                ? const [AutofillHints.password]
                : _getAutoFillHints(owner.widget.inputType)),
        validator: owner.widget.validator,
        maxLength: owner.widget.maxLength,
        readOnly: owner.widget.readOnly,
        textAlign: owner.widget.textAlign!,
        textDirection: owner.widget.textDirection,
        maxLines: owner.widget.inputType == TextInputType.multiline
            ? owner.widget.maxLines
            : 1,
        minLines: owner.widget.minLines,
        style:
            (Theme.of(context).extension<AppTypographyTheme>()?.resolve(
                      owner.widget.style ??
                          Theme.of(context).textTheme.bodyLarge!,
                    ) ??
                    owner.widget.style)
                ?.copyWith(
                  color: owner.widget.style?.color == null
                      ? null
                      : context.appColor(owner.widget.style!.color!),
                ),
        onFieldSubmitted: owner.widget.onSubmitted,
        onEditingComplete: owner.widget.onEditingComplete,
        textInputAction: owner.widget.action,
        enableSuggestions: false,
        autocorrect: false,
        autofocus: owner.widget.autoFocus,
        focusNode: owner.widget.focusNode,
        cursorColor: context.appColor(AppColors.primary),
        decoration: glass
            ? decoration.copyWith(fillColor: Colors.transparent)
            : decoration,
      ),
    );
  }
}
