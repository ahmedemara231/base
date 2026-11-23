part of 'toast_message.dart';

class _ToastCloseButton extends StatelessWidget {
  const _ToastCloseButton({required this.size, required this.onClose});
  final double size;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onClose,
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    visualDensity: VisualDensity.standard,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tight(Size.square(size)),
    icon: Icon(
      Icons.close_rounded,
      color: context.appColor(AppColors.sokoonGray),
      size: 18.r,
    ),
  );
}
