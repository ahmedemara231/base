import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'app_glass_interaction.dart';

/// Pulses a glass backdrop while its native control retains input and focus.
class AppGlassPressSurface extends StatefulWidget {
  const AppGlassPressSurface({
    super.key,
    required this.background,
    required this.child,
    this.enabled = true,
    this.pressScale = 1.025,
  });

  final Widget background;
  final Widget child;
  final bool enabled;
  final double pressScale;

  @override
  State<AppGlassPressSurface> createState() => _AppGlassPressSurfaceState();
}

class _AppGlassPressSurfaceState extends State<AppGlassPressSurface> {
  int? _pointer;
  Offset _origin = Offset.zero;

  bool get _animate =>
      widget.enabled && !AppGlassInteraction.reduceMotion(context);

  @override
  void didUpdateWidget(AppGlassPressSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _pointer = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_animate) _pointer = null;
  }

  void _release(PointerEvent event) {
    if (event.pointer == _pointer) setState(() => _pointer = null);
  }

  @override
  Widget build(BuildContext context) => Listener(
    // Observe pointers without entering the field/menu's gesture arena.
    onPointerDown: (event) {
      if (!_animate || _pointer != null || event.buttons != kPrimaryButton) {
        return;
      }
      setState(() {
        _pointer = event.pointer;
        _origin = event.position;
      });
    },
    onPointerMove: (event) {
      if ((event.position - _origin).distance > kTouchSlop) _release(event);
    },
    onPointerUp: _release,
    onPointerCancel: _release,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: SpringBuilder(
                value: _animate && _pointer != null ? widget.pressScale : 1,
                spring: GlassSpring.bouncy(
                  duration: const Duration(milliseconds: 280),
                  extraBounce: .08,
                ),
                builder: (context, scale, child) =>
                    Transform.scale(scale: _animate ? scale : 1, child: child),
                child: widget.background,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    ),
  );
}
