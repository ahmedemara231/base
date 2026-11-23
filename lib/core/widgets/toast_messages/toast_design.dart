part of 'toast_message.dart';

class _ToastDesign {
  final String title;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final IconData icon;
  final ToastificationType type;

  const _ToastDesign({
    required this.title,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.icon,
    required this.type,
  });

  factory _ToastDesign.fromStatus(BaseStatus status) {
    switch (status) {
      case BaseStatus.success:
        return _ToastDesign(
          title: LocaleKeys.successDone,
          accentColor: AppColors.green,
          backgroundColor: AppColors.greenPale,
          borderColor: AppColors.greenAlpha19,
          iconBackgroundColor: AppColors.greenAlpha09,
          icon: Icons.check_rounded,
          type: const ToastificationType.custom(
            'sokoun_success',
            AppColors.green,
            Icons.check_rounded,
          ),
        );
      case BaseStatus.error:
        return _ToastDesign(
          title: LocaleKeys.operationFaild,
          accentColor: AppColors.sokoonRose,
          backgroundColor: AppColors.redPale,
          borderColor: AppColors.roseAlpha19,
          iconBackgroundColor: AppColors.roseAlpha07,
          icon: Icons.close_rounded,
          type: const ToastificationType.custom(
            'sokoun_error',
            AppColors.sokoonRose,
            Icons.close_rounded,
          ),
        );
      case BaseStatus.initial:
      case BaseStatus.loading:
      case BaseStatus.loadingMore:
        return _ToastDesign(
          title: ConstantManager.projectName,
          accentColor: AppColors.blue,
          backgroundColor: AppColors.bluePale,
          borderColor: AppColors.grayPale,
          iconBackgroundColor: AppColors.grayOffWhite,
          icon: Icons.info_outline_rounded,
          type: const ToastificationType.custom(
            'sokoun_info',
            AppColors.blue,
            Icons.info_outline_rounded,
          ),
        );
    }
  }
}
