import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../config/language/locale_keys.g.dart';
import '../../config/res/config_imports.dart';
import '../extensions/context_extension.dart';
import '../extensions/text_style_extensions.dart';

class InternetExpetion extends StatelessWidget {
  const InternetExpetion({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppMargin.mH10,
        children: [
          Lottie.asset(
            'assets/lottie/connection_unavailable.json',
            package: null,
            width: context.width * .7,
            height: context.height * .3,
            animate:
                !MediaQuery.disableAnimationsOf(context) &&
                !MediaQuery.accessibleNavigationOf(context),
          ),
          Text(
            LocaleKeys.errorExeptionNointernetDesc,
            style: const TextStyle().setPrimaryColor.s13.medium,
          ),
        ],
      ),
    );
  }
}
