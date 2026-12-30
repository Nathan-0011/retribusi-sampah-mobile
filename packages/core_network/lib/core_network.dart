/// Core Network Package — pajak-retribusi-mobile
///
/// Menyediakan:
/// - [ApiClient]         singleton Dio dengan base URL dari env
/// - [ApiException]      wrapper error dari backend (status, message, errors)
/// - [CorrelationInterceptor] inject X-Correlation-ID ke setiap outgoing request
library core_network;

export 'src/app_config.dart';
export 'src/api_client.dart';
export 'src/api_exception.dart';
export 'src/interceptors/correlation_interceptor.dart';
export 'src/dio_client.dart';