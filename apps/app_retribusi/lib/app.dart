import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'router/app_router.dart';

/// Global navigator key — used for out-of-context navigation (e.g. 401 redirect).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class AppRetribusi extends StatelessWidget {
  const AppRetribusi({super.key});

  @override
  Widget build(BuildContext context) {
    _ensureUnauthorizedHandler();
    return MaterialApp(
      title: 'Retribusi Taput',
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: RetribusiTheme.light(),
      initialRoute: AppRouter.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) {
        // Force status bar to light icons when inside the app
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
        return child ?? const SizedBox.shrink();
      },
    );
  }

  /// Attach a 401 auto-redirect interceptor to the shared Dio singleton
  /// so any expired-token response brings the user back to login.
  void _ensureUnauthorizedHandler() {
    final dio = ApiClient.instance(tokenStorage: TokenStorage());
    if (!dio.interceptors.any((i) => i is _UnauthorizedInterceptor)) {
      dio.interceptors.add(_UnauthorizedInterceptor());
    }
  }
}

/// Intercepts every 401 response from the gateway:
///   1. Clears the in-memory token cache.
///   2. Navigates to the login screen (removes the entire back-stack).
class _UnauthorizedInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      final nav = appNavigatorKey.currentState;
      // Only redirect when we are NOT already on the login screen.
      // canPop() is false only when the login screen is the sole route.
      if (nav != null && nav.canPop()) {
        // Clear the expired / missing token from memory synchronously.
        // ignore: unawaited_futures
        TokenStorage().delete();
        nav.pushNamedAndRemoveUntil(AppRouter.login, (_) => false);
      }
    }
    handler.next(err);
  }
}
