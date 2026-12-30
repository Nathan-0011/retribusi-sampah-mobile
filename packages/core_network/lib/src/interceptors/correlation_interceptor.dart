import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Inject X-Correlation-ID ke setiap outgoing request.
/// Wajib ada — setiap service Laravel mewajibkan header ini.
class CorrelationInterceptor extends Interceptor {
  final _uuid = const Uuid();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Correlation-ID'] = _uuid.v4();
    handler.next(options);
  }
}
