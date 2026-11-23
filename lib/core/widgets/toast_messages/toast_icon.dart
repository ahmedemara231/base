part of 'toast_message.dart';

class _ToastIcon extends StatelessWidget {
  final _ToastDesign design;

  const _ToastIcon({required this.design});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.r,
      height: 32.r,
      decoration: BoxDecoration(
        color: context.appColor(design.iconBackgroundColor, surface: true),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(
        design.icon,
        color: context.appColor(design.accentColor),
        size: 18.r,
      ),
    );
  }
}
