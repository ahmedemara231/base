import 'dart:math';
import 'image_delivery_scope.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../../config/res/config_imports.dart';

class CachedImage extends StatelessWidget {
  final String url;
  final BoxFit? fit;
  final double? height, width, borderWidth;
  final BorderRadius? borderRadius;
  final ColorFilter? colorFilter;
  final Alignment? alignment;
  final Widget? child;
  final Widget? placeHolder;
  final Widget? loadingPlaceholder;
  final Color? borderColor;
  final Color? bgColor;
  final BoxShape? boxShape;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;
  final VoidCallback? onImageError;
  const CachedImage({
    super.key,
    required this.url,
    this.fit,
    this.width,
    this.height,
    this.placeHolder,
    this.loadingPlaceholder,
    this.borderRadius,
    this.colorFilter,
    this.alignment,
    this.child,
    this.boxShape,
    this.borderColor,
    this.borderWidth,
    this.bgColor,
    this.fadeInDuration = const Duration(milliseconds: 500),
    this.fadeOutDuration = const Duration(milliseconds: 1000),
    this.onImageError,
  });

  @override
  Widget build(BuildContext context) {
    final delivery = ImageDeliveryScope.maybeOf(context);
    if (delivery?.saving == true) {
      return ImageDeliveryChoice(
        url: url,
        policy: delivery!,
        width: width,
        height: height,
        builder: (target) => _buildImage(context, target),
      );
    }
    return _buildImage(context, url);
  }

  Widget _buildImage(BuildContext context, String deliveredUrl) {
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    final bool haveRadius = BoxShape.circle != boxShape;
    return CachedNetworkImage(
      fadeInDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : fadeInDuration,
      fadeOutDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : fadeOutDuration,
      errorListener: onImageError == null ? null : (_) => onImageError!(),
      imageUrl: deliveredUrl,
      width: width,
      height: height,
      memCacheHeight: height != null
          ? min((height! * devicePixelRatio).toInt(), 2048)
          : null,
      memCacheWidth: width != null
          ? min((width! * devicePixelRatio).toInt(), 2048)
          : null,
      maxHeightDiskCache: height != null
          ? min((height! * devicePixelRatio).toInt(), 2048)
          : null,
      maxWidthDiskCache: width != null
          ? min((width! * devicePixelRatio).toInt(), 2048)
          : null,
      imageBuilder: (context, imageProvider) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: imageProvider,
            fit: fit ?? BoxFit.fill,
            colorFilter: colorFilter,
          ),
          borderRadius: haveRadius
              ? borderRadius ?? BorderRadius.circular(AppCircular.r2)
              : null,
          shape: boxShape ?? BoxShape.rectangle,
          border: Border.all(
            color: borderColor ?? Colors.transparent,
            width: borderWidth ?? 1,
          ),
        ),
        alignment: alignment ?? Alignment.center,
        child: child,
      ),
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: haveRadius
              ? borderRadius ?? BorderRadius.circular(AppCircular.r2)
              : null,
          border: Border.all(
            color: borderColor ?? Colors.transparent,
            width: 1,
          ),
          shape: boxShape ?? BoxShape.rectangle,
          color:
              bgColor ??
              context
                  .appColor(AppColors.primary, surface: true)
                  .withValues(alpha: .5),
        ),
        child:
            loadingPlaceholder ??
            SpinKitFadingCircle(
              color: context.appColor(AppColors.primary),
              size: AppSize.sH30,
            ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              bgColor ??
              context
                  .appColor(AppColors.primary, surface: true)
                  .withValues(alpha: .5),
          borderRadius: haveRadius
              ? borderRadius ?? BorderRadius.circular(AppCircular.r2)
              : null,
          border: Border.all(
            color: borderColor ?? Colors.transparent,
            width: 1,
          ),
          shape: boxShape ?? BoxShape.rectangle,
        ),
        child: Stack(
          children: [placeHolder ?? child ?? Container(), child ?? Container()],
        ),
      ),
    );
  }
}
