class ApiResult<T> {
  const ApiResult._({
    required this.isSuccess,
    this.data,
    this.message,
  });

  final bool isSuccess;
  final T? data;
  final String? message;

  factory ApiResult.success(T data) {
    return ApiResult._(isSuccess: true, data: data);
  }

  factory ApiResult.failure(String message) {
    return ApiResult._(isSuccess: false, message: message);
  }
}
