import 'package:appflowy_result/appflowy_result.dart';

typedef FlowyAsyncResult<S, F extends Object> = Future<FlowyResult<S, F>>;

extension FlowyAsyncResultExtension<S, F extends Object>
    on FlowyAsyncResult<S, F> {
  Future<S> getOrElse(S Function(F f) onFailure) {
    return then((result) => result.getOrElse(onFailure));
  }

  Future<S?> toNullable() {
    return then((result) => result.toNullable());
  }

  Future<S> getOrThrow() {
    return then((result) => result.getOrThrow());
  }

  Future<W> fold<W>(
    W Function(S s) onSuccess,
    W Function(F f) onFailure,
  ) {
    return then<W>((result) => result.fold(onSuccess, onFailure));
  }

  Future<bool> isError() {
    return then((result) => result.isFailure);
  }

  Future<bool> isSuccess() {
    return then((result) => result.isSuccess);
  }

  FlowyAsyncResult<S, F> onFailure(void Function(F failure) onFailure) {
    return then((result) => result..onFailure(onFailure));
  }
}

/// Extensions for converting a plain [Future] into a [FlowyAsyncResult].
extension FlowyResultFutureExtension<S> on Future<S> {
  /// Wraps a future that may throw into a [FlowyAsyncResult].
  ///
  /// Completes with [FlowyResult.success] when the future completes normally,
  /// or [FlowyResult.failure] with the error produced by [onError] when it
  /// throws. This mirrors [FlowyResult.guard] for asynchronous computations.
  ///
  /// ```dart
  /// final result = await fetchProfile().guard(
  ///   onError: (error, _) => error.toString(),
  /// );
  /// ```
  Future<FlowyResult<S, F>> guard<F extends Object>({
    required F Function(Object error, StackTrace stackTrace) onError,
  }) async {
    try {
      return FlowyResult.success(await this);
    } catch (error, stackTrace) {
      return FlowyResult.failure(onError(error, stackTrace));
    }
  }
}
