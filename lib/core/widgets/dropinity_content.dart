part of 'app_dropinity.dart';

class _DropinityContent<FullResponse, Model> extends StatelessWidget {
  const _DropinityContent({required this.owner});
  final _AppDropinityState<FullResponse, Model> owner;

  bool _usesGlass(BuildContext context) =>
      Theme.of(context).extension<AppControlTheme>()?.useGlass == true &&
      !GlassAccessibilityData.of(context).reduceTransparency &&
      !MediaQuery.highContrastOf(context);

  @override
  Widget build(BuildContext context) {
    final content = _content(context);
    if (!_usesGlass(context)) return content;
    final radius = Theme.of(context).extension<AppControlTheme>()!.radius;
    final settings =
        (GlassThemeData.of(
                  context,
                ).settingsFor(context)?.applyTo(const LiquidGlassSettings()) ??
                const LiquidGlassSettings())
            .copyWith(
              glassColor: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: .88),
              chromaticAberration: 0,
            );
    return GlassContainer(
      quality: GlassQuality.standard,
      settings: settings,
      useOwnLayer: true,
      shape: LiquidRoundedRectangle(borderRadius: radius),
      child: content,
    );
  }

  Widget _content(BuildContext context) {
    switch (owner.widget.type) {
      case DropinityType.local:
        return Dropinity<void, Model>(
          controller: owner.dropinityController,
          showNoDataAlert: false,
          autoValidateMode: AutovalidateMode.always,
          listHeight: owner.widget.listHeight,
          dropdownTitle: AppText(
            owner.widget.title,
            fontWeight: FontWeight.bold,
            fontSize: 11.sp,
          ),
          buttonData: ButtonData(
            hint: AppText(
              owner.widget.hint,
              color: Theme.of(context).extension<AppColorTheme>() == null
                  ? Colors.grey
                  : context.appColor(AppColors.sokoonMuted),
              fontSize: 12.sp,
            ),
            initialValue: owner.widget.initialValue,
            color: _usesGlass(context)
                ? Colors.transparent
                : Theme.of(context).extension<AppColorTheme>() == null
                ? Colors.grey[50]
                : context.appColor(AppColors.white, surface: true),
            buttonBorderRadius: ConstantManager.buttonBorderRadius,
            selectedItemWidget: (e) =>
                AppText(owner.widget.getLabel.call(e as Model)),
            // collapsedListIcon: const SvgPic(assetName: Assets.svgArrowDown)
          ),
          textFieldData: TextFieldData(
            controller: owner._searchController,
            onSearch: owner.widget.asyncSearchCall != null
                ? (pattern, element) => true
                : (pattern, element) => owner.widget.getLabel.call(element as Model)
                      .toLowerCase()
                      .contains((pattern ?? '').toLowerCase()),
            suffixIcon: const Icon(Icons.search),
            title: LocaleKeys.search,
          ),
          onChanged: owner.widget.onChanged,
          values: owner.widget.values,
          valuesData: ValuesData(
            itemBuilder: (context, i, e) => AppText(
              owner.widget.getLabel.call(e),
              textAlign: TextAlign.start,
            ).paddingBottom(5.h),
          ),
        );

      default:
        return ValueListenableBuilder<(bool, String?)>(
          valueListenable: owner._feedback,
          builder: (context, feedback, child) =>
              NotificationListener<ScrollNotification>(
                onNotification: (_) => true,
                child: PullRefresherWidget(
                  onRefresh: owner._retry,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      child!,
                      if (feedback.$2 != null && !owner._hasData)
                        ReadErrorNotice(
                          message: feedback.$2,
                          onRefresh: owner._retry,
                        ),
                    ],
                  ),
                ),
              ),
          child: Dropinity<FullResponse, Model>.withApiRequest(
            showNoDataAlert: false,
            validator: owner.widget.validator,
            controller: owner.dropinityController,
            listHeight: owner.widget.listHeight,
            maintainState: false,
            dropdownTitle: AppText(
              owner.widget.title,
              fontWeight: FontWeight.bold,
              fontSize: 11.sp,
            ),
            buttonData: ButtonData(
              hint: AppText(
                owner.widget.hint,
                color: Theme.of(context).extension<AppColorTheme>() == null
                    ? Colors.grey
                    : context.appColor(AppColors.sokoonMuted),
                fontSize: 12.sp,
              ),
              initialValue: owner.widget.initialValue,
              color: _usesGlass(context)
                  ? Colors.transparent
                  : Theme.of(context).extension<AppColorTheme>() == null
                  ? Colors.grey[50]
                  : context.appColor(AppColors.white, surface: true),
              buttonBorderRadius: ConstantManager.buttonBorderRadius,
              selectedItemWidget: (e) =>
                  AppText(owner.widget.getLabel.call(e as Model)),
              // collapsedListIcon: const SvgPic(assetName: Assets.svgArrowDown)
            ),
            textFieldData: TextFieldData(
              controller: owner._searchController,
              onSearch: owner.widget.asyncSearchCall != null
                  ? (pattern, element) => true
                  : (pattern, element) => owner.widget.getLabel.call(element as Model)
                        .toLowerCase()
                        .contains((pattern ?? '').toLowerCase()),
              suffixIcon: const Icon(Icons.search),
              title: LocaleKeys.search,
            ),
            onChanged: (val) {
              owner.widget.onChanged.call(val);
            },
            onCollapse: owner._onCollapse,
            pagifyData: DropinityPagifyData(
              controller: owner._pagifyController,
              onLoading: owner._onLoading,
              onSuccess: owner._onSuccess,
              onError: owner._onError,
              loadingBuilder: Builder(
                builder: (_) => owner._hasData && owner._lastItems.isEmpty
                    ? AppText(LocaleKeys.notFound)
                    : CustomLoading.showLoadingView(),
              ),
              // Keep recovery outside the package's fixed-height results box.
              errorBuilder: (_) => owner._hasData && owner._lastItems.isEmpty
                  ? AppText(LocaleKeys.notFound)
                  : SizedBox(
                      width: double.infinity,
                      height: owner.widget.listHeight ?? 200,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: const SizedBox(height: 1),
                      ),
                    ),
              asyncCall: owner._loadRead,
              mapper: (response) => PagifyData(
                data: response as List<Model>,
                paginationData: PaginationData(totalPages: 1, perPage: 10),
              ),
              errorMapper: PagifyErrorMapper(
                errorWhenDio: (e) {
                  final data = e.response?.data;
                  final String? msg = data is Map
                      ? (data['message'] ?? data['msg'])?.toString()
                      : null;
                  return PagifyApiRequestException(
                    msg ?? LocaleKeys.exceptionError,
                    pagifyFailure: RequestFailureData(
                      statusCode: e.response?.statusCode,
                      statusMsg: e.response?.statusMessage,
                    ),
                  );
                },
              ),
              itemBuilder: (context, data, index, element) => AppText(
                owner.widget.getLabel.call(element),
                textAlign: TextAlign.start,
              ).paddingBottom(5.h),
            ),
          ),
        );
    }
  }
}
