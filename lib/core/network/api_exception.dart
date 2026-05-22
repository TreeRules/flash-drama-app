class ApiException implements Exception {
  const ApiException(this.message, {this.code, this.raw});

  final String message;
  final int? code;
  final dynamic raw;

  @override
  String toString() => 'ApiException(code: $code, message: $message)';
}
