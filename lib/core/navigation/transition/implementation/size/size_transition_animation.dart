import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../constants/imports_constants.dart';
import '../../factory/transition_creator.dart';
import 'Animator/size_animator.dart';
import 'Option/size_animation_option.dart';

class SizeTransitionAnimation implements TransitionCreator {
  final SizeAnimationOptions options;

  const SizeTransitionAnimation({required this.options});

  @override
  Widget animate(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return Align(
      alignment: options.alignment,
      child:
          SizeTransition(
            sizeFactor: SizeAnimator(options).animator(animation),
            axis: options.axis,
            alignment: options.axis == Axis.vertical
                ? Alignment(0, options.axisAlignment)
                : Alignment(options.axisAlignment, 0),
            child: child,
          ).buildSecondaryTransition(
            animation: animation,
            applySecondaryTransition: options.secondaryTransition,
          ),
    );
  }
}
