class Result<T> {
  final T? data;
  final Object? error;
  const Result._(this.data, this.error);
  static Result<T> ok<T>(T data) => Result._(data, null);
  static Result<T> err<T>(Object error) => Result._(null, error);

  bool get isOk => error == null;
}
