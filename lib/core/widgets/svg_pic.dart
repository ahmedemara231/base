import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgPic extends StatelessWidget {
  final String assetName;
  final Color? color;
  final double? size;
  final String? packageName;
  final ColorFilter? colorFilter;

  const SvgPic({
    super.key,
    required this.assetName,
    this.color,
    this.size,
    this.packageName,
    this.colorFilter,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: SvgPicture.asset(
        assetName,
        package: packageName,
        colorFilter: colorFilter,
      ),
    );
  }
}
