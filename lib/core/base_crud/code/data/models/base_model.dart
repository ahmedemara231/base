import 'package:equatable/equatable.dart';

enum ReadSource {
  remote,
  cache;

  bool get isRemote => this == ReadSource.remote;
  bool get isCache => this == ReadSource.cache;
}

const Object _unchangedModelField = Object();

/// API feedback and payload, with provenance assigned only by local readers.
class BaseModel<T> extends Equatable {
  final String msg;
  final T data;
  final ReadSource? readSource;

  const BaseModel({required this.msg, required this.data, this.readSource});

  BaseModel<R> map<R>(R Function(T) convert) =>
      BaseModel<R>(msg: msg, data: convert(data), readSource: readSource);

  /// Omitted nullable fields are preserved; explicit null clears them.
  BaseModel<T> copyWith({
    String? msg,
    Object? data = _unchangedModelField,
    Object? readSource = _unchangedModelField,
  }) => BaseModel<T>(
    msg: msg ?? this.msg,
    data: identical(data, _unchangedModelField) ? this.data : data as T,
    readSource: identical(readSource, _unchangedModelField)
        ? this.readSource
        : readSource as ReadSource?,
  );

  factory BaseModel.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic json)? jsonToModel,
  }) => BaseModel<T>(
    msg: json['message'] ?? json['msg'] ?? '',
    data: jsonToModel != null ? jsonToModel(json['data']) : json['data'] as T,
  );

  @override
  List<Object?> get props => [msg, data, readSource];
}
