class NetworkException implements Exception {
  NetworkException(this.message);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class NotFoundException extends NetworkException {
  NotFoundException(super.message);

  @override
  String toString() => 'NotFoundException: $message';
}
