import 'package:dio/dio.dart';

import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  Dio get dio => _dio;

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(minutes: 10),
        headers: {'Accept': 'application/json'},
      ),
    );
    return dio;
  }

  String resolveUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return '${AppConfig.apiBaseUrl}$normalized';
  }

  Future<T> getJson<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return parser(response.data ?? {});
    } on DioException catch (error) {
      throw _wrapError(error);
    }
  }

  Future<T> postMultipart<T>({
    required String path,
    required FormData formData,
    ProgressCallback? onSendProgress,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
      );
      return parser(response.data ?? {});
    } on DioException catch (error) {
      throw _wrapError(error);
    }
  }

  ApiException _wrapError(DioException error) {
    final response = error.response;
    final data = response?.data;
    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is String) {
        return ApiException(detail, statusCode: response?.statusCode);
      }
      if (detail is Map<String, dynamic>) {
        final message = detail['message'] as String? ?? '请求失败';
        return ApiException(message, statusCode: response?.statusCode);
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ApiException('连接超时，请检查 NAS 地址与网络');
    }
    if (error.type == DioExceptionType.connectionError) {
      return ApiException('无法连接服务器：${AppConfig.apiBaseUrl}');
    }
    return ApiException(
      error.message ?? '网络请求失败',
      statusCode: response?.statusCode,
    );
  }
}

final apiClient = ApiClient();
