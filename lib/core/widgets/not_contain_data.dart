import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../config/language/locale_keys.g.dart';
import '../../config/res/config_imports.dart';
import '../extensions/context_extension.dart';
import '../extensions/text_style_extensions.dart';

class NotContainData extends StatelessWidget {
  final double? width, height;
  final String? errorMessage;
  final Widget? placeHolder;
  const NotContainData({
    super.key,
    this.width,
    this.height,
    this.errorMessage,
    this.placeHolder,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: AppMargin.mH10,
          children: [
            Visibility(
              visible: placeHolder != null,
              replacement: Lottie.asset(
                'assets/lottie/record_search_empty.json',
                package: null,
                width: width ?? context.width * .8,
                height: height != null ? (height! * .8) : context.height * .3,
                animate:
                    !MediaQuery.disableAnimationsOf(context) &&
                    !MediaQuery.accessibleNavigationOf(context),
              ),
              child: placeHolder ?? const SizedBox.shrink(),
            ),
            Text(
              errorMessage ?? LocaleKeys.errorExceptionNotContain,
              style: const TextStyle().setPrimaryColor.s12.medium,
            ),
          ],
        ),
      ),
    );
  }
}
