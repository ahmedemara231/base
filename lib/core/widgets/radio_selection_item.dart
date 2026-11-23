part of 'radio_bottom_sheet.dart';

class _RadioItem<T> extends StatelessWidget {
  final Widget title;
  final T value;
  final void Function(T? val) onChanged;
  final bool isSelected;
  final Color selectedBackgroundColor;
  final Color unSelectedBackgroundColor;

  const _RadioItem({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.isSelected,
    required this.selectedBackgroundColor,
    required this.unSelectedBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged.call(value),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7.r),
          border: Border.all(
            color: isSelected ? selectedBackgroundColor : Colors.grey,
          ),
          color: isSelected
              ? selectedBackgroundColor
              : unSelectedBackgroundColor,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio<T>(
              value: value,
              activeColor: context.appColor(AppColors.primary),
            ),
            title,
          ],
        ),
      ),
    );
  }
}
