import 'package:dio/dio.dart';
import '../../core/env.dart';
import '../../core/errors.dart';
import '../../core/logger.dart';

class ApiClient {
  final Dio _dio;

  ApiClient._(this._dio);

  factory ApiClient() {
    final dio = Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Authorization': 'Bearer ${Env.bearerToken}',
      },
    ));

    // Простая логика ретрая для сетевых ошибок
    dio.interceptors.add(InterceptorsWrapper(
      onError: (e, h) async {
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.receiveTimeout) {
          logWarn('Retrying after network error...');
          try {
            final response = await dio.fetch(e.requestOptions);
            return h.resolve(response);
          } catch (_) {}
        }
        return h.next(e);
      },
    ));

    return ApiClient._(dio);
  }

  Future<Response> postForm(String path, Map<String, dynamic> fields) async {
    try {
      final formData = FormData.fromMap(fields);
      final response = await _dio.post(path, data: formData);
      if (response.statusCode != 200) {
        throw ApiException('Bad status: ${response.statusCode}', statusCode: response.statusCode);
      }
      return response;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      throw NetworkException(e.message ?? 'Network error', statusCode: code);
    }
  }
}
