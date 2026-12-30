/// Membaca konfigurasi dari --dart-define-from-file
/// Contoh: flutter run --dart-define-from-file=.env.staging
class AppConfig {
  AppConfig._();

  /// URL untuk jenis target:
  /// - EMULATOR: http://10.0.2.2:18088 (loopback ke host machine)
  /// - DEVICE: http://172.30.41.147:18088 (IP laptop fisik via kabel)
  /// - WEB: http://localhost:18088 (development lokal)
  static const String _targetType = String.fromEnvironment(
    'API_TARGET',
    defaultValue: 'emulator', // emulator | device | web
  );

  static String get _selectedBaseUrl {
    switch (_targetType.toLowerCase()) {
      case 'device':
        return 'http://172.27.81.11:8001'; // IP machine via WiFi
      case 'web':
        return 'http://localhost:8001'; // Development lokal
      case 'emulator':
      default:
        // Emulator: 10.0.2.2 adalah special alias ke host machine
        return 'http://10.0.2.2:8001';
    }
  }

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8001', // Emulator ke host machine
  );

  static String get finalBaseUrl =>
      baseUrl.isNotEmpty ? baseUrl : _selectedBaseUrl;

  static const String tenantId = String.fromEnvironment(
    'API_TENANT_ID',
    defaultValue: 'pemda-taput',
  );

  static const String appCode = String.fromEnvironment(
    'API_APP_CODE',
    defaultValue: 'MOBILE_SAMPAH',
  );

  static const String mobileAuthBaseUrl = String.fromEnvironment(
    'API_MOBILE_AUTH_BASE_URL',
    defaultValue: '', // kosong → fallback ke finalBaseUrl (gunakan API_BASE_URL)
  );

  static String get finalMobileAuthBaseUrl =>
      mobileAuthBaseUrl.isNotEmpty ? mobileAuthBaseUrl : finalBaseUrl;

  static const int timeoutMs = int.fromEnvironment(
    'API_GATEWAY_TIMEOUT',
    defaultValue: 30000, // Naikkan timeout ke 30 detik
  );

  static const String env = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'local',
  );

  static bool get isProduction => env == 'production';
  static bool get isStaging => env == 'staging';
  static bool get isLocal => env == 'local';
}
