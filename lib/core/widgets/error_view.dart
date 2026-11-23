import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../config/res/config_imports.dart';
import '../extensions/context_extension.dart';
import '../extensions/text_style_extensions.dart';

class ErrorView extends StatelessWidget {
  final String error;
  final double? width, height;
  const ErrorView({super.key, required this.error, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? context.width,
      height: height ?? context.height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppMargin.mH10,
        children: [
          Lottie.asset(
            'assets/lottie/doorway_retry.json',
            package: null,
            width: width ?? context.width * .8,
            height: height != null ? (height! * .8) : context.height * .3,
            fit: BoxFit.contain,
            animate:
                !MediaQuery.disableAnimationsOf(context) &&
                !MediaQuery.accessibleNavigationOf(context),
          ),
          Text(
            error,
            style: const TextStyle().setSecondryColor.s13.medium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
