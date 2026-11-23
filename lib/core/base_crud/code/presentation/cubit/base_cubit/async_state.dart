part of 'base_async_cubit.dart';

const Object _unchangedAsyncField = Object();

class AsyncState<T> extends Equatable {
  final BaseModel<T> baseModel;
  final BaseStatus status;
  final Failure? failure;

  /// A response has loaded, including a successful empty or nullable response.
  final bool hasData;

  const AsyncState({
    required this.baseModel,
    this.status = BaseStatus.initial,
    this.failure,
    bool? hasData,
  }) : hasData = hasData ?? (status == BaseStatus.success);

  factory AsyncState.initial({required BaseModel<T> baseModel}) =>
      AsyncState<T>(baseModel: baseModel);

  AsyncState<T> loading() => copyWith(
    status: BaseStatus.loading,
    baseModel: baseModel.copyWith(msg: ''),
    failure: null,
  );

  AsyncState<T> success({required BaseModel<T> baseModel}) => copyWith(
    status: BaseStatus.success,
    baseModel: baseModel,
    failure: null,
    hasData: true,
  );

  bool get isRefreshing => (isLoading || isSuccess) && hasData;
  bool get isInitial => status.isInitial;
  bool get isLoading => status.isLoading;
  bool get isLoadingMore => status.isLoadingMore;
  bool get isSuccess => status.isSuccess;
  bool get isError => status.isError;

  AsyncState<T> copyWith({
    BaseModel<T>? baseModel,
    BaseStatus? status,
    Object? failure = _unchangedAsyncField,
    bool? hasData,
  }) => AsyncState<T>(
    baseModel: baseModel ?? this.baseModel,
    status: status ?? this.status,
    failure: identical(failure, _unchangedAsyncField)
        ? this.failure
        : failure as Failure?,
    hasData: hasData ?? (status == BaseStatus.success ? true : this.hasData),
  );

  @override
  List<Object?> get props => [baseModel, status, failure, hasData];
}
