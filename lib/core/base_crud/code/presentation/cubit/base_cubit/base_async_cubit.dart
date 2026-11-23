import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../error/failure.dart';
import '../../../../../shared/base_state.dart';
import '../../../data/models/base_model.dart';
export '../../../../../shared/base_state.dart' show BaseStatus;
export '../../../../../error/failure.dart' show Failure;
export '../../../data/models/base_model.dart' show BaseModel, ReadSource;
part 'async_state.dart';

/// Shared AsyncState transitions and safe emission after disposal.
abstract class BaseAsyncCubit<T> extends Cubit<AsyncState<T>> {
  BaseAsyncCubit(T initialData)
    : super(
        AsyncState.initial(
          baseModel: BaseModel<T>(msg: '', data: initialData),
        ),
      );

  T get data => state.baseModel.data;
  bool get isLoading => state.isLoading;

  void setLoading() => emit(state.loading());

  void setSuccess(BaseModel<T> response) {
    emit(state.success(baseModel: response));
  }

  void setError({required Failure failure}) {
    emit(
      state.copyWith(
        baseModel: state.baseModel.copyWith(msg: failure.message),
        status: BaseStatus.error,
        failure: failure,
        hasData: state.hasData && !failure.revokesCachedContent,
      ),
    );
  }

  void reset({required T data}) {
    emit(
      AsyncState<T>.initial(
        baseModel: BaseModel<T>(msg: '', data: data),
      ),
    );
  }

  void updateData(T data) =>
      emit(state.copyWith(baseModel: state.baseModel.copyWith(data: data)));

  void updateErrorMessage(String? message) => emit(
    state.copyWith(baseModel: state.baseModel.copyWith(msg: message ?? '')),
  );

  @override
  void emit(AsyncState<T> state) {
    if (!isClosed) super.emit(state);
  }
}
