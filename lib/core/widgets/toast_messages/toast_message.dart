import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../config/language/locale_keys.g.dart';
import '../../../config/res/config_imports.dart';
import '../../navigation/navigator.dart';
import '../../shared/base_state.dart';
import '../app_text.dart';
import '../buttons/app_control_theme.dart';
part 'toast_design.dart';
part 'toast_icon.dart';
part 'toast_close_button.dart';

class Messages {
  static final Object _readFeedbackZone = Object();
  static const String _readFeedbackKey = 'read';

  /// Recovery callbacks may also use the toast API; share the read owner's notice.
  static R withReadFeedback<R>(R Function() callback) =>
      runZoned(callback, zoneValues: {_readFeedbackZone: true});
  static final Map<String, ToastificationItem> _groupedToasts = {};
  static final Set<String> _pendingToasts = {};

  static ToastificationItem? showReadError(
    String message, {
    Future<void> Function()? onRetry,
  }) {
    if (Go.navigatorKey.currentState?.overlay == null) return null;
    return showToast(
      msg: message,
      status: BaseStatus.error,
      alignment: Alignment.bottomCenter,
      actionLabel: onRetry == null ? null : LocaleKeys.ownerRetryAction,
      onAction: onRetry == null ? null : () => unawaited(onRetry()),
      deduplicationKey: _readFeedbackKey,
    );
  }

  static ToastificationItem showToast({
    required String msg,
    BaseStatus status = BaseStatus.success,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
    String? deduplicationKey,
    AlignmentGeometry alignment = Alignment.topCenter,
    Duration autoCloseDuration = const Duration(seconds: 4),
  }) {
    assert((actionLabel == null) == (onAction == null));
    if (status == BaseStatus.error && Zone.current[_readFeedbackZone] == true) {
      deduplicationKey = _readFeedbackKey;
    }
    _groupedToasts.removeWhere(
      (_, item) =>
          !_pendingToasts.contains(item.id) &&
          Toastification().findToastificationItem(item.id) == null,
    );
    final existing = _groupedToasts[deduplicationKey];
    if (existing != null) return existing;
    final BuildContext context = Go.context;
    // Toastification captures its surface colors at insertion. Keep the content
    // on that same theme if appearance changes while the toast is still visible.
    final toastTheme = Theme.of(context);
    Widget themed(Widget child) => Theme(data: toastTheme, child: child);
    final controls = Theme.of(context).extension<AppControlTheme>();
    final glass =
        controls?.useGlass == true &&
        !MediaQuery.highContrastOf(context) &&
        !GlassAccessibilityData.of(context).reduceTransparency;
    final blur =
        glass &&
        GlassAdaptiveScopeData.maybeOf(context)?.effectiveQuality !=
            GlassQuality.minimal;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final _ToastDesign design = _ToastDesign.fromStatus(status);
    final Widget description = AppText(
      msg,
      color: AppColors.sokoonGray,
      fontSize: 12.sp,
      fontWeight: FontWeight.w500,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      height: 1.25,
    );
    late final ToastificationItem toast;
    bool actionHandled = false;
    final heading = AppText(
      title ?? design.title,
      color: AppColors.sokoonNavy,
      fontSize: 14.sp,
      fontWeight: FontWeight.w800,
      maxLines: controls == null ? 1 : null,
      overflow: controls == null ? TextOverflow.ellipsis : null,
    );

    toast = Toastification().show(
      context: Go.context,
      overlayState: Go.navigatorKey.currentState?.overlay,
      alignment: alignment,
      animationDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      autoCloseDuration: autoCloseDuration,
      type: design.type,
      style: ToastificationStyle.flat,
      // The package's built-in close holder forces a 30px height. Opt-in apps
      // place the control in unconstrained content so its real hit area is 48px.
      title: themed(
        controls == null
            ? heading
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: heading),
                  _ToastCloseButton(
                    size: controls.minimumHeight,
                    onClose: () => Toastification().dismiss(toast),
                  ),
                ],
              ),
      ),
      description: themed(
        onAction == null
            ? description
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  description,
                  TextButton(
                    onPressed: () {
                      if (actionHandled) return;
                      actionHandled = true;
                      Toastification().dismiss(toast);
                      onAction();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: context.appColor(design.accentColor),
                    ),
                    child: AppText(actionLabel!),
                  ),
                ],
              ),
      ),
      icon: themed(_ToastIcon(design: design)),
      primaryColor: context.appColor(design.accentColor),
      backgroundColor: context
          .appColor(design.backgroundColor, surface: true)
          .withValues(alpha: blur ? .94 : 1),
      applyBlurEffect: blur,
      foregroundColor: context.appColor(design.accentColor),
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 10.w, 12.h),
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      borderRadius: BorderRadius.circular((glass ? 22 : 16).r),
      borderSide: BorderSide(
        color: glass
            ? Color.alphaBlend(
                Colors.white.withValues(alpha: .25),
                context.appColor(design.borderColor),
              )
            : context.appColor(design.borderColor),
      ),
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadowBlack04,
          offset: Offset(0, 2),
          blurRadius: 4,
        ),
      ],
      progressBarTheme: ProgressIndicatorThemeData(
        color: context.appColor(design.accentColor),
        linearMinHeight: 2.r,
        linearTrackColor: design.borderColor,
      ),
      closeButton: ToastCloseButton(
        showType: controls == null
            ? CloseButtonShowType.always
            : CloseButtonShowType.none,
        buttonBuilder: (context, onClose) =>
            themed(_ToastCloseButton(size: 32.r, onClose: onClose)),
      ),
      dragToClose: true,
      showIcon: true,
      dismissDirection: DismissDirection.horizontal,
      pauseOnHover: true,
      showProgressBar: !reduceMotion,
    );
    if (deduplicationKey != null) {
      _groupedToasts[deduplicationKey] = toast;
      // Toastification inserts the item after this frame. It must also be
      // grouped during that gap when several GETs fail together.
      _pendingToasts.add(toast.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pendingToasts.remove(toast.id);
      });
    }
    return toast;
  }
}
