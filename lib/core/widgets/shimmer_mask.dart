part of 'custom_shimmer.dart';

class _ShimmerMask extends SingleChildRenderObjectWidget {
  const _ShimmerMask({
    required this.scope,
    required this.base,
    required this.highlight,
    required this.enabled,
    required super.child,
  });
  final _ShimmerScopeState scope;
  final Color base, highlight;
  final bool enabled;

  @override
  _RenderShimmerMask createRenderObject(BuildContext context) =>
      _RenderShimmerMask(scope, base, highlight, enabled);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShimmerMask renderObject,
  ) => renderObject.update(scope, base, highlight, enabled);
}

class _RenderShimmerMask extends RenderProxyBox {
  _RenderShimmerMask(this._scope, this._base, this._highlight, this._enabled);
  _ShimmerScopeState _scope;
  Color _base, _highlight;
  bool _enabled;

  void update(
    _ShimmerScopeState scope,
    Color base,
    Color highlight,
    bool enabled,
  ) {
    if (scope != _scope || enabled != _enabled) {
      if (attached && _enabled) _scope._detach(this);
      _scope = scope;
      _enabled = enabled;
      if (attached && _enabled) _scope._attach(this);
    }
    _base = base;
    _highlight = highlight;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (_enabled) _scope._attach(this);
  }

  @override
  void detach() {
    if (_enabled) _scope._detach(this);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;
  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || size.isEmpty) {
      layer = null;
      return;
    }
    final viewport = _scope._viewport;
    final viewportSize = viewport?.hasSize == true ? viewport!.size : size;
    final origin = viewport?.attached == true
        ? MatrixUtils.transformPoint(getTransformTo(viewport), Offset.zero)
        : Offset.zero;
    // Project ALL four viewport corners onto the band's normal. A fixed
    // alignment range truncates diagonal sweeps on tall/wide layouts.
    final normal = Offset(.16, math.sqrt(1 - .16 * .16));
    final extent =
        viewportSize.width * normal.dx + viewportSize.height * normal.dy;
    final band = (viewportSize.height * .22).clamp(120.0, 240.0);
    final progress = _enabled && _scope.moving
        ? math.min(1.0, _scope._clock.value / .9)
        : 1.0;
    final center = -band / 2 + (extent + band) * progress;
    layer ??= ShaderMaskLayer();
    layer!
      ..shader = ui.Gradient.linear(
        normal * (center - band / 2) - origin,
        normal * (center + band / 2) - origin,
        [
          _base,
          Color.lerp(_base, _highlight, .45)!,
          _highlight,
          Color.lerp(_base, _highlight, .45)!,
          _base,
        ],
        const [0, .25, .5, .75, 1],
      )
      ..maskRect = offset & size
      ..blendMode = BlendMode.srcATop;
    context.pushLayer(layer!, super.paint, offset);
  }
}
