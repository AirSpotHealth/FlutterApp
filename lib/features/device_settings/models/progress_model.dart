sealed class AsyncProgressValue<T> {
  const AsyncProgressValue();

  bool get isNone => this is AsyncNone<T>;
  bool get isInProgress => this is AsyncInProgress<T>;
  bool get isSuccess => this is AsyncSuccess<T>;
  bool get isFailure => this is AsyncFailure<T>;

  T? get valueOrNull => switch (this) {
        AsyncSuccess<T>(:final data) => data,
        _ => null,
      };

  R when<R>({
    required R Function() none,
    required R Function(double progress, String? message) inProgress,
    required R Function(T data) success,
    required R Function(Object error) failure,
  }) =>
      switch (this) {
        AsyncNone<T>() => none(),
        AsyncInProgress<T>(:final progress, :final message) =>
          inProgress(progress, message),
        AsyncSuccess<T>(:final data) => success(data),
        AsyncFailure<T>(:final error) => failure(error),
      };
}

final class AsyncNone<T> extends AsyncProgressValue<T> {
  const AsyncNone();
}

final class AsyncInProgress<T> extends AsyncProgressValue<T> {
  const AsyncInProgress(this.progress, {this.message});
  final double progress;
  final String? message;
}

final class AsyncSuccess<T> extends AsyncProgressValue<T> {
  const AsyncSuccess(this.data);
  final T data;
}

final class AsyncFailure<T> extends AsyncProgressValue<T> {
  const AsyncFailure(this.error);
  final Object error;
}
