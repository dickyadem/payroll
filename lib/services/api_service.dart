import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;
  String? _token;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
      validateStatus: (status) => status != null && status < 500,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['x-access-token'] = _token;
        }
        debugPrint('[API] ${options.method} ${options.uri}');
        if (options.data != null) {
          debugPrint('[API] Body: ${options.data}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint('[API] ${response.statusCode} ${response.requestOptions.uri}');
        if (response.statusCode != null && response.statusCode! >= 400) {
          debugPrint('[API] Error Response: ${response.data}');
        }
        return handler.next(response);
      },
      onError: (error, handler) {
        debugPrint('[API] ERROR ${error.response?.statusCode} ${error.requestOptions.uri}');
        debugPrint('[API] ${error.response?.data ?? error.message}');
        return handler.next(error);
      },
    ));
  }

  void setToken(String? token) => _token = token;
  String? get token => _token;

  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) {
    return _dio.get(path, queryParameters: queryParams);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) {
    return _dio.put(path, data: data);
  }

  Future<Response> delete(String path) {
    return _dio.delete(path);
  }

  Future<Response> downloadExcel(String path, {dynamic data}) {
    return _dio.post(
      path,
      data: data,
      options: Options(responseType: ResponseType.bytes),
    );
  }
}
