import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'auth_interceptor.dart';
import 'error_interceptor.dart';
import 'logging_interceptor.dart';

class NetworkService {
  NetworkService._internal() {
    _dio = _buildDio();
    _attachInterceptors();
  }

  static final NetworkService _singleton = NetworkService._internal();

  /// The single, shared [NetworkService] instance.
  static NetworkService get instance => _singleton;

  late final Dio _dio;

  /// The underlying [Dio] instance. Inject this into service classes.
  Dio get dio => _dio;

  // ──────────────────────────────────────────────
  // Configuration
  // ──────────────────────────────────────────────

  /// Replace with your actual production base URL.
  ///
  /// For local development you may use:
  /// - Android emulator: `http://10.0.2.2:3000/api/v1`
  /// - iOS simulator:    `http://127.0.0.1:3000/api/v1`
  static const String _baseUrl = 'https://api.fuoco.app/api/v1';

  static BaseOptions _buildBaseOptions() => BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      );

  Dio _buildDio() => Dio(_buildBaseOptions());

  // ──────────────────────────────────────────────
  // Interceptors
  // ──────────────────────────────────────────────

  void _attachInterceptors() {
    _dio.interceptors.addAll([
      AuthInterceptor(),
      ErrorInterceptor(),
      if (kDebugMode) LoggingInterceptor(),
    ]);
  }
}
