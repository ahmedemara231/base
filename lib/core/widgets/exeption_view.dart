import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/language/locale_keys.g.dart';
import '../../config/res/config_imports.dart';
import 'app_text.dart';
import 'buttons/retry_button.dart';
import 'retry_view.dart';
import 'pull_refresher.dart';

class ExceptionView extends StatelessWidget {
  final Size? size;
  final String? msg;
  final Future<void> Function()? onRetry;
  final Future<void> Function()? onRefresh;

  const ExceptionView({
    super.key,
    this.size,
    this.msg,
    this.onRetry,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    final refresh = onRefresh;
    if (refresh == null ||
        context.findAncestorWidgetOfExactType<PullRefresherWidget>() != null) {
      return content;
    }
    return PullRefresherWidget(onRefresh: refresh, child: content);
  }

  Widget _buildContent(BuildContext context) {
    final Future<void> Function()? retry = onRetry;
    if (msg?.trim() == LocaleKeys.checkInternet.trim()) {
      return AppRetryView(onRetry: retry);
    }

    if (msg == null && retry == null && onRefresh == null) {
      return Center(child: _illustration(context));
    }

    final String message = msg?.trim() ?? '';
    final content = Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _illustration(context),
          SizedBox(height: 12.h),
          AppText(
            message.isEmpty ? LocaleKeys.exceptionError : message,
            color: context.appColor(AppColors.sokoonNavy),
            fontSize: 16.sp,
            textAlign: TextAlign.center,
          ),
          if (retry != null) ...[
            SizedBox(height: 18.h),
            RetryButton(onRetry: retry),
          ],
        ],
      ),
    );
    return Center(
      child:
          ScrollConfiguration.of(context).getScrollPhysics(context)
              is NeverScrollableScrollPhysics
          ? content
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: content,
            ),
    );
  }

  // This view also represents permissions and feature availability. Its
  // illustration must not label every refusal as an HTTP 500 server failure.
  Widget _illustration(BuildContext context) => SizedBox(
    width: size?.width ?? 72.w,
    height: size?.height ?? 72.h,
    child: Icon(
      Icons.info_outline_rounded,
      size: 40.r,
      color: context.appColor(AppColors.sokoonTeal),
    ),
  );
}
