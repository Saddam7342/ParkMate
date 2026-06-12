import 'app_exception.dart';

/// A success-or-failure container returned by repository (and most
/// service) calls, forcing callers to handle the error path.
///
/// ```dart
/// final result = await repo.loadCurrent();
/// result.when(
///   ok: (spot) => render(spot),
///   err: (e) => showError(e.message),
/// );
/// ```
sealed class Result<T> {
  const Result();

  /// Wraps a successful value.
  const factory Result.ok(T value) = Ok<T>;

  /// Wraps a failure.
  const factory Result.err(AppException error) = Err<T>;

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  /// The value if successful, otherwise null.
  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  /// The error if failed, otherwise null.
  AppException? get errorOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final error) => error,
      };

  /// Folds both branches into a single value.
  R when<R>({
    required R Function(T value) ok,
    required R Function(AppException error) err,
  }) {
    return switch (this) {
      Ok<T>(:final value) => ok(value),
      Err<T>(:final error) => err(error),
    };
  }

  /// Transforms the success value, preserving any error.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Ok<T>(:final value) => Ok<R>(transform(value)),
        Err<T>(:final error) => Err<R>(error),
      };
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.error);
  final AppException error;
}

/// Runs [action], mapping any thrown error to an [Err]. [AppException]s
/// pass through untouched; everything else is wrapped via [onError]
/// (default [UnexpectedException]).
Future<Result<T>> guard<T>(
  Future<T> Function() action, {
  AppException Function(Object error, StackTrace stack)? onError,
}) async {
  try {
    return Ok(await action());
  } on AppException catch (e) {
    return Err(e);
  } catch (e, s) {
    return Err(onError?.call(e, s) ?? UnexpectedException(e.toString(), e));
  }
}

/// Synchronous sibling of [guard] for non-async work.
Result<T> guardSync<T>(
  T Function() action, {
  AppException Function(Object error, StackTrace stack)? onError,
}) {
  try {
    return Ok(action());
  } on AppException catch (e) {
    return Err(e);
  } catch (e, s) {
    return Err(onError?.call(e, s) ?? UnexpectedException(e.toString(), e));
  }
}
