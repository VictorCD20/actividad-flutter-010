import 'package:dio/dio.dart';

class DioClient {
  DioClient()
    : _dio =
          Dio(
              BaseOptions(
                baseUrl: 'https://jsonplaceholder.typicode.com',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                headers: {'Content-Type': 'application/json'},
              ),
            )
            ..interceptors.add(
              LogInterceptor(
                requestBody: true,
                responseBody: true,
                requestHeader: false,
              ),
            );

  final Dio _dio;

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) async {
    try {
      return await _dio.get<T>(path, queryParameters: query);
    } on DioException catch (e) {
      throw Exception(_message(e));
    }
  }

  Future<Response<T>> post<T>(String path, {Object? data}) async {
    try {
      return await _dio.post<T>(path, data: data);
    } on DioException catch (e) {
      throw Exception(_message(e));
    }
  }

  Future<Response<T>> delete<T>(String path) async {
    try {
      return await _dio.delete<T>(path);
    } on DioException catch (e) {
      throw Exception(_message(e));
    }
  }

  Future<Response<T>> patch<T>(String path, {Object? data}) async {
    try {
      return await _dio.patch<T>(path, data: data);
    } on DioException catch (e) {
      throw Exception(_message(e));
    }
  }

  String _message(DioException e) {
    final code = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Tiempo de espera agotado. Intenta de nuevo.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Sin conexión a internet.';
    }
    if (code != null) return 'Error HTTP $code';
    return e.message ?? 'Error de red inesperado';
  }
}
