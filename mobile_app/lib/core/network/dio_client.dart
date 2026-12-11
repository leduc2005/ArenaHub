import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../error/exceptions.dart';
import '../storage/hive_service.dart';

class DioClient {
  DioClient(this._hive, {Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: '$serverUrl/api/v1',
                connectTimeout: serverUrl.startsWith('https://')
                    ? const Duration(seconds: 35)
                    : const Duration(seconds: 8),
                receiveTimeout: serverUrl.startsWith('https://')
                    ? const Duration(seconds: 45)
                    : const Duration(seconds: 12),
                contentType: Headers.jsonContentType,
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _hive.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final HiveService _hive;
  final Dio _dio;

  Future<JsonMap> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return asJsonMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<JsonMap> post(
    String path, {
    JsonMap? data,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return asJsonMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<JsonMap> put(
    String path, {
    JsonMap? data,
  }) async {
    try {
      final response = await _dio.put<dynamic>(path, data: data);
      return asJsonMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Exception _mapError(DioException error) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final message = (body is Map && body['message'] is String)
        ? body['message'] as String
        : 'Không thể kết nối với ArenaHub. Hãy thử lại.';

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const OfflineException();
    }
    if (status == 401) return AuthException(message);
    if (status == 400 || status == 409) return ValidationException(message);
    return ServerException(message, statusCode: status);
  }
}
