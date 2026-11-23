import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../helpers/loading_manager.dart';

class CustomLoading {
  static Center showLoadingView({Color? color, double? size}) {
    return Center(
      child: CustomLoadingIndicator(color: color, size: size),
    );
  }

  static void showFullScreenLoading() => FullScreenLoadingManager.show();

  static void hideFullScreenLoading() => FullScreenLoadingManager.hide();
  static Future<T> manageFullScreenLoading<T>(Future<T> Function() call) async {
    showFullScreenLoading();
    try {
      return await call();
    } finally {
      hideFullScreenLoading();
    }
  }
}

/// The same loading treatment for pages, images, actions and refresh feedback.
/// Keeps compact button constraints and honors the system motion preference.
class CustomLoadingIndicator extends StatelessWidget {
  const CustomLoadingIndicator({super.key, this.color, this.size});

  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? Theme.of(context).colorScheme.primary;
    final dimension = size ?? 24.0;
    final media = MediaQuery.maybeOf(context);
    return SizedBox.square(
      dimension: dimension,
      child:
          media?.disableAnimations == true ||
              media?.accessibleNavigation == true
          ? Icon(Icons.hourglass_top_rounded, size: dimension, color: ink)
          : SpinKitCircle(color: ink, size: dimension),
    );
  }
}
