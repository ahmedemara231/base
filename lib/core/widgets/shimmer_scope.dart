part of 'custom_shimmer.dart';

/// A paint-only clock and viewport shared by a page's loading regions.
/// No ticker runs until a visible shimmer attaches. Nested page scopes remain
/// independent; embedded skeletons simply reuse the nearest scope.
class ShimmerScope extends StatefulWidget {
  const ShimmerScope({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 2000),
    this.fill = false,
  });

  static Widget inheritOrCreate(BuildContext context, Widget child) =>
      _ShimmerInherited.maybeOf(context) == null
      ? ShimmerScope(child: child)
      : child;

  final Widget child;
  final Duration duration;
  final bool fill;

  @override
  State<ShimmerScope> createState() => _ShimmerScopeState();
}

class _ShimmerScopeState extends State<ShimmerScope>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _clock;
  final Set<_RenderShimmerMask> _clients = {};
  _RenderShimmerViewport? _viewport;
  bool _motion = true;
  bool _foreground = true;
  bool _disposed = false;

  bool get moving => _motion && _foreground;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(vsync: this, duration: widget.duration);
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.maybeOf(context);
    _motion =
        media?.disableAnimations != true &&
        media?.accessibleNavigation != true &&
        TickerMode.valuesOf(context).enabled;
    _sync();
  }

  @override
  void didUpdateWidget(ShimmerScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _clock.duration = widget.duration;
      _clock.stop();
      _sync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _attach(_RenderShimmerMask client) {
    if (_disposed) return;
    if (_clients.isEmpty) _clock.value = 0;
    _clients.add(client);
    _clock.addListener(client.markNeedsPaint);
    _sync();
  }

  void _detach(_RenderShimmerMask client) {
    if (_disposed) return;
    _clock.removeListener(client.markNeedsPaint);
    _clients.remove(client);
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    if (moving && _clients.isNotEmpty) {
      if (!_clock.isAnimating) _clock.repeat();
    } else {
      _clock.stop();
    }
    for (final client in _clients) {
      client.markNeedsPaint();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    _clients.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ShimmerInherited(
    scope: this,
    child: _ShimmerViewport(
      scope: this,
      fill: widget.fill,
      child: widget.child,
    ),
  );
}

class _ShimmerInherited extends InheritedWidget {
  const _ShimmerInherited({required this.scope, required super.child});
  final _ShimmerScopeState scope;

  static _ShimmerScopeState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerInherited>()?.scope;

  @override
  bool updateShouldNotify(_ShimmerInherited oldWidget) =>
      scope != oldWidget.scope;
}

class _ShimmerViewport extends SingleChildRenderObjectWidget {
  const _ShimmerViewport({
    required this.scope,
    required this.fill,
    required super.child,
  });
  final _ShimmerScopeState scope;
  final bool fill;

  @override
  _RenderShimmerViewport createRenderObject(BuildContext context) {
    final viewport = _RenderShimmerViewport(fill);
    scope._viewport = viewport;
    return viewport;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShimmerViewport renderObject,
  ) {
    scope._viewport = renderObject;
    if (renderObject.fill != fill) {
      renderObject.fill = fill;
      renderObject.markNeedsLayout();
    }
  }
}

class _RenderShimmerViewport extends RenderProxyBox {
  _RenderShimmerViewport(this.fill);
  bool fill;

  @override
  void performLayout() {
    super.performLayout();
    if (fill) {
      size = constraints.constrain(
        Size(
          constraints.hasBoundedWidth ? constraints.maxWidth : size.width,
          constraints.hasBoundedHeight ? constraints.maxHeight : size.height,
        ),
      );
    }
  }
}
