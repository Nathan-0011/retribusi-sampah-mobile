/// FILE: main.dart
/// DESKRIPSI: Entry point utama aplikasi App Sampah
///
/// Architecture:
/// - State Management: Cubit (BLoC pattern)
/// - Routing: go_router
/// - Dependency Injection: GetIt service locator
/// - Design System: core_ui shared package
///
/// Features:
/// - auth (login, register)
/// - home (dashboard)
/// - tagihan (invoice list)
/// - pembayaran (payment)
/// - profil (user profile)

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/constants/app_strings.dart';
import 'core/injection/injection.dart';
import 'core/routes/app_router.dart';
import 'features/auth/auth.dart';
import 'features/home/home.dart';
import 'features/komplain/komplain.dart';
import 'features/pembayaran/pembayaran.dart';
import 'features/profil/profil.dart';
import 'features/scan/scan.dart';
import 'features/tagihan/tagihan.dart';
import 'features/zona_tarif/zona_tarif.dart';

/// ========================================
/// MAIN ENTRY POINT
/// ========================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  setupInjection();

  runApp(const AppSampah());
}

/// ========================================
/// ROOT WIDGET - AppSampah
/// ========================================
///
/// Setup provider tree untuk state management
/// - AuthCubit: handle login/logout
/// - HomeCubit: handle dashboard data
/// - TagihanCubit: handle tagihan list
/// - PembayaranCubit: handle payment
/// - ProfilCubit: handle user profile
class AppSampah extends StatelessWidget {
  const AppSampah({super.key});

  @override
  Widget build(BuildContext context) {
    // Create router instance
    final router = createAppRouter(context);

    return MultiBlocProvider(
      providers: [
        // Auth Cubit - Satu instance untuk seluruh app lifecycle
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(
            mobileAuthRepository: getIt<MobileAuthRepository>(),
          ),
        ),

        // Feature Cubits
        BlocProvider<HomeCubit>(
          create: (context) => HomeCubit(
            tagihanRepository: getIt<ITagihanRepository>(),
            komplainRepository: getIt<IKomplainRepository>(),
          ),
        ),
        BlocProvider<TagihanCubit>(
          create: (context) => TagihanCubit(
            repository: getIt<ITagihanRepository>(),
          ),
        ),
        BlocProvider<PembayaranCubit>(
          create: (context) => PembayaranCubit(
            pembayaranRepository: getIt<IPembayaranRepository>(),
            buktiRepository: getIt<IBuktiPembayaranRepository>(),
          ),
        ),
        BlocProvider<ProfilCubit>(
          create: (context) => ProfilCubit(),
        ),
        BlocProvider<ZonaTarifCubit>(
          create: (context) => ZonaTarifCubit(
            repository: getIt(),
          ),
        ),
        BlocProvider<KomplainCubit>(
          create: (context) => getIt<KomplainCubit>(),
        ),
        BlocProvider<ScanCubit>(
          create: (context) => ScanCubit(
            scanService: MockScanService(),
            paymentService: MockPaymentService(),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(seedColor: AppColors.sampah),
        darkTheme: AppTheme.dark(seedColor: AppColors.sampah),
        themeMode: ThemeMode.light,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('id', 'ID'),
          Locale('en', 'US'),
        ],

        /// Router configuration
        routerConfig: router,

        /// Global app error handling
        builder: (context, child) {
          return child ?? const SizedBox.shrink();
        },
      ),
    );
  }
}
