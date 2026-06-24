import 'package:dio/dio.dart';
import 'api_exception.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Map the raw DioException to a domain-specific ApiException.
    final apiException = ApiExceptionMapper.fromDioException(err);

    // Reject with the mapped exception so service catch-blocks receive it.
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: apiException,
        type: err.type,
        response: err.response,
        message: apiException.message,
      ),
    );
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Treat 4xx responses (which pass validateStatus) as errors.
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      final apiException = ApiExceptionMapper.fromDioException(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: apiException,
          type: DioExceptionType.badResponse,
          message: apiException.message,
        ),
      );
    } else {
      handler.next(response);
    }
  }
}
