import 'package:dio/dio.dart';
import '../local_storage/local_storage.dart';

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip attaching a token for public auth endpoints.
    const publicPaths = ['/auth/login', '/auth/register'];
    final isPublic = publicPaths.any((p) => options.path.endsWith(p));

    if (!isPublic) {
      final token = await LocalStorage.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }
}
