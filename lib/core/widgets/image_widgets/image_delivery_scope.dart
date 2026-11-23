import 'package:flutter/material.dart';

/// Opt-in delivery behavior owned by the host app. Other core consumers retain
/// their original image requests unless they install this scope.
class ImageDeliveryScope extends InheritedWidget {
  const ImageDeliveryScope({
    super.key,
    required super.child,
    required this.saving,
    required this.smallUrl,
    required this.originalLabel,
  });
  final bool saving;
  final String? Function(String) smallUrl;
  final String originalLabel;
  static ImageDeliveryScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ImageDeliveryScope>();
  @override
  bool updateShouldNotify(ImageDeliveryScope old) =>
      saving != old.saving || originalLabel != old.originalLabel;
}

class ImageDeliveryChoice extends StatefulWidget {
  const ImageDeliveryChoice({
    super.key,
    required this.url,
    required this.policy,
    required this.builder,
    this.width,
    this.height,
  });
  final String url;
  final ImageDeliveryScope policy;
  final Widget Function(String) builder;
  final double? width, height;
  @override
  State<ImageDeliveryChoice> createState() => _ImageDeliveryChoiceState();
}

class _ImageDeliveryChoiceState extends State<ImageDeliveryChoice> {
  final _original = ValueNotifier(false);
  @override
  void didUpdateWidget(covariant ImageDeliveryChoice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _original.value = false;
  }

  @override
  void dispose() {
    _original.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _original,
    builder: (_, original, __) {
      final target = original ? widget.url : widget.policy.smallUrl(widget.url);
      return Stack(
        children: [
          if (target != null)
            widget.builder(target)
          else
            SizedBox(
              width: widget.width ?? 120,
              height: widget.height ?? 100,
              child: const Center(child: Icon(Icons.image_outlined)),
            ),
          if (!original)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: IconButton.filledTonal(
                tooltip: widget.policy.originalLabel,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => _original.value = true,
                icon: const Icon(Icons.hd_outlined),
              ),
            ),
        ],
      );
    },
  );
}
