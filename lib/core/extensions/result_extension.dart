import 'package:multiple_result/multiple_result.dart';
import '../error/failure.dart';

/// Pagify consumes values and thrown failures; CRUD consumes Result.
/// Preserve the original failure at that boundary instead of wrapping it in
/// per-feature Pagify exceptions and losing status/recovery metadata.
extension FailureResultValue<T> on Result<T, Failure> {
  T unwrap() => when((value) => value, (failure) => throw failure);
}
