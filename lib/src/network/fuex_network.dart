import 'package:dio/dio.dart';
import '../di/fuex_di.dart';

/// Pre-configured Network Service wrapping [Dio], designed to be
/// injected via `Fuex.put(FuexNetwork(baseUrl: ...), permanent: true)`.
class FuexNetwork implements FuexDisposable {
  late final Dio _dio;

  /// The underlying Dio client.
  Dio get client => _dio;

  FuexNetwork({
    required String baseUrl,
    Map<String, dynamic>? defaultHeaders,
    List<Interceptor>? interceptors,
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 15),
  }) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      headers: defaultHeaders,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
    ));

    // Standard Logging interceptor
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));

    // Custom user interceptors
    if (interceptors != null) {
      _dio.interceptors.addAll(interceptors);
    }
  }

  Future<Response<T>> get<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options}) =>
      _dio.get<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> post<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options}) =>
      _dio.post<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> put<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options}) =>
      _dio.put<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> delete<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options}) =>
      _dio.delete<T>(path, data: data, queryParameters: queryParameters, options: options);

  @override
  void onDispose() {
    _dio.close();
  }
}
