part of 'app_pagify.dart';

class _PagifyReadState<T> extends StatelessWidget {
  const _PagifyReadState({required this.owner, required this.child});
  final _AppPagifyState<T> owner;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final Widget content = owner._padContent(child);
    if (owner._usesStableHeader) {
      // The collection's sliver viewport owns drag/refresh even while empty or
      // failed. A placeholder's scroll view must not intercept that gesture.
      return ScrollConfiguration(
        behavior: ScrollConfiguration.of(
          context,
        ).copyWith(physics: const NeverScrollableScrollPhysics()),
        child: content,
      );
    }
    final Widget? header = owner.widget.header;
    if (owner.widget.enablePullRefresh) {
      final List<Widget> slivers = [
        if (header != null) SliverToBoxAdapter(child: header),
        // Skeletons can use LayoutBuilder and must not be asked for intrinsic
        // dimensions by SliverFillRemaining(hasScrollBody: false).
        SliverLayoutBuilder(
          builder: (context, constraints) => SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    (constraints.viewportMainAxisExtent -
                            constraints.precedingScrollExtent)
                        .clamp(0.0, double.infinity),
              ),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(physics: const NeverScrollableScrollPhysics()),
                child: content,
              ),
            ),
          ),
        ),
      ];
      return CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(parent: owner.widget.physics),
        shrinkWrap: owner.widget.shrinkWrap,
        slivers: owner.widget.scrollPadding == EdgeInsets.zero
            ? slivers
            : [
                SliverPadding(
                  padding: owner.widget.scrollPadding,
                  sliver: SliverMainAxisGroup(slivers: slivers),
                ),
              ],
      );
    }
    if (header == null) {
      return owner.widget.scrollPadding == EdgeInsets.zero
          ? content
          : Padding(padding: owner.widget.scrollPadding, child: content);
    }
    return ListView(
      padding: owner.widget.scrollPadding,
      physics: owner.widget.physics,
      shrinkWrap: owner.widget.shrinkWrap,
      children: [
        header,
        if (owner._showingSavedData)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Semantics(
              liveRegion: true,
              child: AppText(LocaleKeys.professionalSavedData),
            ),
          ),
        content,
      ],
    );
  }
}
