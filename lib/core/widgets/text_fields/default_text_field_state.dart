part of 'default_text_field.dart';

class _DefaultTextFieldState extends State<DefaultTextField> {
  late final ValueNotifier<bool> _isSecure;

  @override
  void initState() {
    super.initState();
    _isSecure = ValueNotifier(widget.isPassword == true);
  }

  @override
  void dispose() {
    _isSecure.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5.h,
      children: [
        if (widget.withTitle == TitleStatus.withTitle)
          AppText(
            widget.upperTitle!,
            fontWeight: FontWeight.w500,
            fontSize: Theme.of(context).extension<AppControlTheme>() == null
                ? 11.sp
                : 14.sp,
          ),

        ValueListenableBuilder<bool>(
          valueListenable: _isSecure,
          builder: (context, secure, _) => _buildInput(context, secure),
        ),
      ],
    );
  }

  Widget _buildInput(BuildContext context, bool secure) =>
      _TextFieldInput(owner: this, secure: secure);
}
