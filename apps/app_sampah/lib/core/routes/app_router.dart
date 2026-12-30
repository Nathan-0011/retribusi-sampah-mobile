/// APP ROUTER - go_router configuration & navigation setup
///
/// File ini define semua routes dan navigation logic aplikasi
/// Menggunakan go_router package untuk modern declarative navigation

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth.dart';
import '../../features/home/home.dart';
import '../../features/komplain/komplain.dart';
import '../../features/langganan/langganan.dart';
import '../../features/pembayaran/pembayaran.dart';
import '../../features/profil/profil.dart';
import '../../features/riwayat/riwayat.dart';
import '../../features/scan/scan.dart';
import '../../features/tagihan/tagihan.dart';
import '../../features/zona_tarif/zona_tarif.dart';
import '../constants/app_routes.dart';

/// Configure router untuk aplikasi
///
/// Routes:
/// - /login -> LoginPage
/// - /home -> HomePage (protected)
/// - /tagihan -> TagihanListPage (protected)
/// - /pembayaran -> PembayaranPage (protected)
/// - /profil -> ProfilPage (protected)
GoRouter createAppRouter(BuildContext context) {
  return GoRouter(
    // Redirect logic berdasarkan auth state
    redirect: (context, state) async {
      final authState = context.read<AuthCubit>().state;

        if (authState is AuthSuccess) {
          // User sudah login, prevent route ke login
          if (state.matchedLocation == AppRoutes.login) {
            return AppRoutes.home;
          }
          return null;
        }

        // User belum login, redirect ke login untuk protected routes
        if (state.matchedLocation != AppRoutes.login) {
          return AppRoutes.login;
        }

        return null;
      },

      // Routes definition
      routes: [
        // LOGIN ROUTE
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          builder: (context, state) => const LoginPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const LoginPage(),
            fullscreenDialog: false,
          ),
        ),

        // HOME ROUTE (main navigation dengan bottom tab)
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          builder: (context, state) => const HomePage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const HomePage(),
          ),
        ),

        // TAGIHAN ROUTE
        GoRoute(
          path: AppRoutes.tagihan,
          name: 'tagihan',
          builder: (context, state) => const TagihanListPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const TagihanListPage(),
          ),
        ),

        // TAGIHAN DETAIL ROUTE
        GoRoute(
          path: AppRoutes.tagihanDetail,
          name: 'tagihan-detail',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return TagihanDetailPage(tagihanId: id);
          },
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return MaterialPage(
              key: state.pageKey,
              child: TagihanDetailPage(tagihanId: id),
            );
          },
        ),

        // PEMBAYARAN ROUTE
        GoRoute(
          path: AppRoutes.pembayaran,
          name: 'pembayaran',
          builder: (context, state) {
            // Extract params dari state jika ada
            final tagihanId = state.uri.queryParameters['tagihanId'];
            final amount =
                double.tryParse(state.uri.queryParameters['amount'] ?? '');
            final paymentMethod = state.uri.queryParameters['paymentMethod'];

            return PembayaranPage(
              tagihanId: tagihanId,
              initialAmount: amount,
              paymentMethod: paymentMethod,
            );
          },
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: PembayaranPage(
              tagihanId: state.uri.queryParameters['tagihanId'],
              initialAmount:
                  double.tryParse(state.uri.queryParameters['amount'] ?? ''),
              paymentMethod: state.uri.queryParameters['paymentMethod'],
            ),
          ),
        ),

        // PEMBAYARAN CASH ROUTE
        GoRoute(
          path: AppRoutes.pembayaranCash,
          name: 'pembayaran-cash',
          builder: (context, state) {
            final args = state.extra as TagihanPaymentArgs?;
            if (args == null) {
              return const Scaffold(
                body: Center(child: Text('Data tagihan tidak ditemukan')),
              );
            }
            return PembayaranCashPage(args: args);
          },
          pageBuilder: (context, state) {
            final args = state.extra as TagihanPaymentArgs?;
            if (args == null) {
              return const MaterialPage(
                child: Scaffold(
                  body: Center(child: Text('Data tagihan tidak ditemukan')),
                ),
              );
            }
            return MaterialPage(
              key: state.pageKey,
              child: PembayaranCashPage(args: args),
            );
          },
        ),

        // PEMBAYARAN QRIS ROUTE
        GoRoute(
          path: AppRoutes.pembayaranQris,
          name: 'pembayaran-qris',
          builder: (context, state) {
            final args = state.extra as TagihanPaymentArgs?;
            if (args == null) {
              return const Scaffold(
                body: Center(child: Text('Data tagihan tidak ditemukan')),
              );
            }
            return PembayaranQrisPage(args: args);
          },
          pageBuilder: (context, state) {
            final args = state.extra as TagihanPaymentArgs?;
            if (args == null) {
              return const MaterialPage(
                child: Scaffold(
                  body: Center(child: Text('Data tagihan tidak ditemukan')),
                ),
              );
            }
            return MaterialPage(
              key: state.pageKey,
              child: PembayaranQrisPage(args: args),
            );
          },
        ),

        // PEMBAYARAN VA / TRANSFER ROUTE
        GoRoute(
          path: AppRoutes.pembayaranVa,
          name: 'pembayaran-va',
          builder: (context, state) {
            final args = state.extra as TagihanPaymentArgs?;
            if (args == null) {
              return const Scaffold(
                body: Center(child: Text('Data tagihan tidak ditemukan')),
              );
            }
            return PembayaranVaPage(args: args);
          },
          pageBuilder: (context, state) {
            final args = state.extra as TagihanPaymentArgs?;
            if (args == null) {
              return const MaterialPage(
                child: Scaffold(
                  body: Center(child: Text('Data tagihan tidak ditemukan')),
                ),
              );
            }
            return MaterialPage(
              key: state.pageKey,
              child: PembayaranVaPage(args: args),
            );
          },
        ),

        // RIWAYAT ROUTE
        GoRoute(
          path: AppRoutes.riwayat,
          name: 'riwayat',
          builder: (context, state) => const RiwayatPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const RiwayatPage(),
          ),
        ),

        // STRUK PEMBAYARAN ROUTE
        GoRoute(
          path: AppRoutes.strukPembayaran,
          name: 'struk-pembayaran',
          builder: (context, state) {
            final args = state.extra as StrukPembayaranArgs?;
            if (args == null) {
              return const Scaffold(body: Center(child: Text('Data struk tidak ditemukan')));
            }
            return StrukPembayaranPage(args: args);
          },
          pageBuilder: (context, state) {
            final args = state.extra as StrukPembayaranArgs?;
            if (args == null) {
              return const MaterialPage(
                child: Scaffold(body: Center(child: Text('Data struk tidak ditemukan'))),
              );
            }
            return MaterialPage(key: state.pageKey, child: StrukPembayaranPage(args: args));
          },
        ),

        // PROFIL ROUTE
        GoRoute(
          path: AppRoutes.profil,
          name: 'profil',
          builder: (context, state) => const ProfilPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const ProfilPage(),
          ),
        ),

        // ZONA TARIF ROUTE
        GoRoute(
          path: AppRoutes.zonaTarif,
          name: 'zona-tarif',
          builder: (context, state) => const ZonaTarifPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const ZonaTarifPage(),
          ),
        ),

        // KOMPLAIN LIST ROUTE
        GoRoute(
          path: AppRoutes.komplain,
          name: 'komplain',
          builder: (context, state) => const KomplainListPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const KomplainListPage(),
          ),
        ),

        // KOMPLAIN DETAIL ROUTE
        GoRoute(
          path: AppRoutes.komplainDetail,
          name: 'komplain-detail',
          builder: (context, state) {
            final komplainId = state.pathParameters['id'] ?? '';
            return KomplainDetailPage(komplainId: komplainId);
          },
          pageBuilder: (context, state) {
            final komplainId = state.pathParameters['id'] ?? '';
            return MaterialPage(
              key: state.pageKey,
              child: KomplainDetailPage(komplainId: komplainId),
            );
          },
        ),

        // SCAN CAMERA ROUTE
        GoRoute(
          path: AppRoutes.scan,
          name: 'scan',
          builder: (context, state) => const ScanCameraPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const ScanCameraPage(),
          ),
        ),

        // PAYMENT DETAIL ROUTE (after scan)
        GoRoute(
          path: AppRoutes.scanDetail,
          name: 'scan-detail',
          builder: (context, state) {
            final billing = state.extra as BillingData?;
            if (billing == null) {
              return const Scaffold(
                body: Center(child: Text('Data tidak ditemukan')),
              );
            }
            return PaymentDetailPage(billing: billing);
          },
          pageBuilder: (context, state) {
            final billing = state.extra as BillingData?;
            if (billing == null) {
              return const MaterialPage(
                child: Scaffold(
                  body: Center(child: Text('Data tidak ditemukan')),
                ),
              );
            }
            return MaterialPage(
              key: state.pageKey,
              child: PaymentDetailPage(billing: billing),
            );
          },
        ),

        // LANGGANAN LIST ROUTE
        GoRoute(
          path: AppRoutes.langganan,
          name: 'langganan',
          builder: (context, state) => const LanggananListPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const LanggananListPage(),
          ),
        ),

        // LANGGANAN TAMBAH ROUTE
        GoRoute(
          path: AppRoutes.langgananTambah,
          name: 'langganan-tambah',
          builder: (context, state) => const LanggananTambahPage(),
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const LanggananTambahPage(),
          ),
        ),

        // WAJIB RETRIBUSI TAMBAH ROUTE
        GoRoute(
          path: AppRoutes.wajibRetribusiTambah,
          name: 'wajib-retribusi-tambah',
          builder: (context, state) {
            final prefilledNik = state.extra as String?;
            return WajibRetribusiTambahPage(prefilledNik: prefilledNik);
          },
          pageBuilder: (context, state) {
            final prefilledNik = state.extra as String?;
            return MaterialPage(
              key: state.pageKey,
              child: WajibRetribusiTambahPage(prefilledNik: prefilledNik),
            );
          },
        ),

        // LANGGANAN DETAIL ROUTE
        GoRoute(
          path: AppRoutes.langgananDetail,
          name: 'langganan-detail',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final extra = state.extra as LanggananModel?;
            return LanggananDetailPage(langgananId: id, langganan: extra);
          },
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final extra = state.extra as LanggananModel?;
            return MaterialPage(
              key: state.pageKey,
              child: LanggananDetailPage(langgananId: id, langganan: extra),
            );
          },
        ),
      ],

      // Initial location
      initialLocation: AppRoutes.home,

      // Error builder untuk 404
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              const Text('Halaman tidak ditemukan'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Kembali ke Home'),
              ),
            ],
          ),
        ),
      ),

      // PROFIL ROUTE
      GoRoute(
        path: AppRoutes.profil,
        name: 'profil',
        builder: (context, state) => const ProfilPage(),
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ProfilPage(),
        ),
      ),

      // ZONA TARIF ROUTE
      GoRoute(
        path: AppRoutes.zonaTarif,
        name: 'zona-tarif',
        builder: (context, state) => const ZonaTarifPage(),
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ZonaTarifPage(),
        ),
      ),
    ],

    // Initial location
    initialLocation: AppRoutes.home,

    // Error builder untuk 404
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            const Text('Halaman tidak ditemukan'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Kembali ke Home'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Extension untuk easy navigation
extension GoRouterExt on GoRouter {
  void goLogin() => go(AppRoutes.login);
  void goHome() => go(AppRoutes.home);
  void goTagihan() => go(AppRoutes.tagihan);
  void goPembayaran({String? tagihanId, double? amount}) {
    String query = '';
    if (tagihanId != null || amount != null) {
      final params = <String, dynamic>{};
      if (tagihanId != null) params['tagihanId'] = tagihanId;
      if (amount != null) params['amount'] = amount;
      query = Uri(queryParameters: params).query;
    }
    go('${AppRoutes.pembayaran}?$query');
  }

  void goProfil() => go(AppRoutes.profil);
}
