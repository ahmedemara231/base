import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:base/config/language/locale_keys.g.dart';
import 'package:base/core/extensions/string_extension.dart';

import '../base_crud/code/presentation/cubit/base_cubit/async_cubit.dart';
import '../error/exceptions.dart';
import '../shared/base_state.dart';
import '../widgets/buttons/retry_button.dart';
import '../widgets/custom_loading.dart';
import '../widgets/custom_shimmer.dart';
import '../widgets/exeption_view.dart';
import '../widgets/not_contain_data.dart';
import '../widgets/pull_refresher.dart';
import '../widgets/toast_messages/toast_message.dart';

enum LoadingType { loadingIndicator, shimmer, skeleton }

enum ErrorType { withData, customView, defaultView }

class StatusBuilder<C extends BaseAsyncCubit<dynamic>, T>
    extends StatelessWidget {
  final Widget Function(T data) builder;

  final LoadingType loadingType;
  final ErrorType errorType;

  final bool showMsgOnSuccess;
  final bool showMsgOnError;

  final FutureOr<void> Function(Failure failure)? onConnectionError;
  final FutureOr<void> Function(Failure failure)? onSendTimeout;
  final FutureOr<void> Function(Failure failure)? onReceiveTimeout;
  final FutureOr<void> Function(Failure failure)? onUnknownTransportError;
  final FutureOr<void> Function(Failure failure)? onMalformedResponse;

  final Widget? errorWidget;
  final Widget? emptyView;

  final T? initialDataForShimmer;
  final T? skeletonData;

  final WidgetBuilder? skeletonBuilder;
  final Widget Function(T data)? shimmerBuilder;

  final Future<void> Function() onRefresh;

  const StatusBuilder({
    super.key,
    required this.builder,
    required this.onRefresh,
    this.skeletonData,
    this.skeletonBuilder,
    this.errorType = ErrorType.defaultView,
    this.showMsgOnSuccess = false,
    this.showMsgOnError = true,
    this.onConnectionError,
    this.onSendTimeout,
    this.onReceiveTimeout,
    this.onUnknownTransportError,
    this.onMalformedResponse,
    this.errorWidget,
    this.emptyView,
  }) : assert(skeletonData == null || skeletonBuilder == null),
       loadingType = LoadingType.loadingIndicator,
       shimmerBuilder = null,
       initialDataForShimmer = null;

  @Deprecated('Use StatusBuilder with skeletonData or skeletonBuilder.')
  const StatusBuilder.withShimmer({
    super.key,
    required this.builder,
    required this.onRefresh,
    this.errorType = ErrorType.defaultView,
    this.showMsgOnSuccess = false,
    this.showMsgOnError = true,
    this.onConnectionError,
    this.onSendTimeout,
    this.onReceiveTimeout,
    this.onUnknownTransportError,
    this.onMalformedResponse,
    required this.initialDataForShimmer,
    this.shimmerBuilder,
    this.errorWidget,
    this.emptyView,
  }) : loadingType = LoadingType.shimmer,
       skeletonData = null,
       skeletonBuilder = null;

  @Deprecated('Use StatusBuilder with skeletonBuilder.')
  const StatusBuilder.withSkeleton({
    super.key,
    required this.builder,
    required this.onRefresh,
    required WidgetBuilder this.skeletonBuilder,
    this.errorType = ErrorType.defaultView,
    this.showMsgOnSuccess = false,
    this.showMsgOnError = true,
    this.onConnectionError,
    this.onSendTimeout,
    this.onReceiveTimeout,
    this.onUnknownTransportError,
    this.onMalformedResponse,
    this.errorWidget,
    this.emptyView,
  }) : loadingType = LoadingType.skeleton,
       skeletonData = null,
       initialDataForShimmer = null,
       shimmerBuilder = null;

  Widget _loadingView(BuildContext context) {
    if (skeletonBuilder != null) {
      return skeletonBuilder!(context);
    }

    final T? placeholder = skeletonData;

    if (placeholder != null) {
      final ColorScheme colors = Theme.of(context).colorScheme;

      final Color base = Color.lerp(colors.surface, colors.onSurface, .10)!;

      final bool reduceMotion =
          MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context);

      return Semantics(
        label: LocaleKeys.contentLoading,
        liveRegion: true,
        child: ExcludeFocus(
          child: ExcludeSemantics(
            child: Skeletonizer(
              ignorePointers: true,
              ignoreContainers: true,
              enableSwitchAnimation: false,
              effect: reduceMotion
                  ? SolidColorEffect(color: base)
                  : ShimmerEffect(
                      baseColor: base,
                      highlightColor: colors.surface,
                    ),
              child: builder(placeholder),
            ),
          ),
        ),
      );
    }

    final T? shimmerData = initialDataForShimmer;

    if (loadingType == LoadingType.shimmer && shimmerData != null) {
      return CustomShimmer(
        child: (shimmerBuilder ?? builder).call(shimmerData),
      );
    }

    return CustomLoading.showLoadingView(size: 32);
  }

  Widget _successView(T? data) {
    if (data == null || _isEmpty(data)) {
      return _emptyView;
    }

    return builder(data);
  }

  bool _isEmpty(T data) {
    return data is List && data.isEmpty;
  }

  Widget get _emptyView {
    if (emptyView != null) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: emptyView!,
      );
    }

    return NotContainData();
  }

  Widget _errorView(AsyncState<T?> state) {
    final Widget? customError = errorWidget;

    if (errorType == ErrorType.customView && customError != null) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            customError,
            RetryButton(onRetry: onRefresh),
          ],
        ),
      );
    }

    return ExceptionView(msg: _feedbackMessage(state), onRetry: onRefresh);
  }

  String? _feedbackMessage(AsyncState<T?> state) {
    final Failure? failure = state.failure;

    if (failure == null) {
      return state.baseModel.msg;
    }

    if (failure.statusCode != null && failure.message.hasValue) {
      return failure.message;
    }

    return switch (failure.transport) {
      TransportFailureKind.connection => LocaleKeys.checkInternet,

      TransportFailureKind.sendTimeout => LocaleKeys.requestSendTimeout,

      TransportFailureKind.receiveTimeout => LocaleKeys.requestReceiveTimeout,

      TransportFailureKind.malformedResponse =>
        failure.message.hasValue
            ? failure.message
            : LocaleKeys.requestMalformedResponse,

      TransportFailureKind.unknown =>
        failure.message.hasValue ? failure.message : LocaleKeys.exceptionError,

      null =>
        failure.message.hasValue ? failure.message : LocaleKeys.exceptionError,
    };
  }

  Future<void> _showFeedback(BuildContext context, AsyncState<T?> state) async {
    if (state.isError) {
      final String? message = _feedbackMessage(state);

      if (showMsgOnError) {
        Messages.showToast(
          msg: message.hasValue ? message! : LocaleKeys.exceptionError,
          status: BaseStatus.error,
        );
      }

      final Failure? failure = state.failure;

      if (failure == null) return;

      final FutureOr<void> Function(Failure)? callback =
          switch (failure.transport) {
            TransportFailureKind.connection => onConnectionError,

            TransportFailureKind.sendTimeout => onSendTimeout,

            TransportFailureKind.receiveTimeout => onReceiveTimeout,

            TransportFailureKind.unknown => onUnknownTransportError,

            TransportFailureKind.malformedResponse => onMalformedResponse,

            null => null,
          };

      await callback?.call(failure);
    } else if (state.isSuccess &&
        showMsgOnSuccess &&
        state.baseModel.msg.hasValue) {
      Messages.showToast(msg: state.baseModel.msg, status: BaseStatus.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<C>();

    final content = BlocConsumer<BaseAsyncCubit<T?>, AsyncState<T?>>(
      bloc: cubit as BaseAsyncCubit<T?>,

      listenWhen: (previous, current) =>
          (current.isError || current.isSuccess) &&
          (previous.status != current.status ||
              previous.baseModel.msg != current.baseModel.msg ||
              previous.failure != current.failure),

      listener: _showFeedback,
      builder: (context, state) {
        return state.status.when(
          onInitial: () => _loadingView(context),
          onLoading: () => _loadingView(context),
          onSuccess: () => _successView(state.baseModel.data),
          onError: () => _errorView(state),
          onLoadMore: () => CustomLoading.showLoadingView(size: 24),
        );
      },
    );

    return context.findAncestorWidgetOfExactType<PullRefresherWidget>() != null
        ? content
        : PullRefresherWidget(onRefresh: onRefresh, child: content);
  }
}
