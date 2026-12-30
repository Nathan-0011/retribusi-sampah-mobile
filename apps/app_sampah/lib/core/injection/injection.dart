/// DEPENDENCY INJECTION - Service Locator Setup

import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:get_it/get_it.dart';

import 'package:dio/dio.dart';
import '../../features/auth/data/mobile_auth_repository.dart';
import '../../features/auth/data/mock_mobile_auth_repository.dart';
import '../../features/zona_tarif/data/i_zona_tarif_repository.dart';
import '../../features/zona_tarif/data/zona_tarif_repository.dart';
import '../../features/zona_tarif/data/mock_zona_tarif_repository.dart';
import '../../features/tagihan/data/i_tagihan_repository.dart';
import '../../features/tagihan/data/tagihan_repository.dart';
import '../../features/tagihan/data/mock_tagihan_repository.dart';
import '../../features/pembayaran/data/i_pembayaran_repository.dart';
import '../../features/pembayaran/data/pembayaran_repository.dart';
import '../../features/pembayaran/data/mock_pembayaran_repository.dart';
import '../../features/pembayaran/data/i_bukti_pembayaran_repository.dart';
import '../../features/pembayaran/data/bukti_pembayaran_repository.dart';
import '../../features/pembayaran/data/mock_bukti_pembayaran_repository.dart';
import '../../features/komplain/data/i_komplain_repository.dart';
import '../../features/komplain/data/komplain_repository.dart';
import '../../features/komplain/cubit/komplain_cubit.dart';

final getIt = GetIt.instance;

/// Set to true untuk development tanpa backend
/// Set ke false ketika backend sudah running
const bool useMockAuth = false; // ✅ Real API enabled

/// Set to true untuk menggunakan DUMMY DATA zona tarif
/// Set ke false ketika backend sudah fix endpoint zona tarif
const bool useMockZonaTarif = false; // ✅ Real API enabled

/// Set to true untuk menggunakan DUMMY DATA tagihan
/// Set ke false ketika backend sudah fix endpoint tagihan
const bool useMockTagihan = false; // ✅ Real API enabled

/// Set to true untuk menggunakan DUMMY DATA pembayaran validation
/// Set ke false ketika backend sudah fix endpoint pembayaran
const bool useMockPembayaran = false; // ✅ Real API enabled: validate-payment

/// Set to true untuk menggunakan DUMMY DATA upload bukti
/// Set ke false ketika backend sudah fix endpoint upload bukti
const bool useMockBuktiBayar = false; // ✅ Real API enabled: upload-bukti

/// Set to true untuk menggunakan DUMMY DATA komplain
/// Set ke false ketika backend sudah fix endpoint komplain
const bool useMockKomplain = false; // ✅ Real API enabled: complaints list

void setupInjection() {
  // ── Token Storage ────────────────────────────────────────
  getIt.registerSingleton<TokenStorage>(TokenStorage());

  // ── Dio (ApiClient dengan base URL dari --dart-define) ───
  getIt.registerSingleton(
    ApiClient.instance(tokenStorage: getIt<TokenStorage>()),
  );

  // ── Auth Repository ──────────────────────────────────────
  getIt.registerSingleton<AuthRepository>(
    AuthRepository(
      dio: getIt(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );

  // ── Mobile Auth Repository (endpoint khusus mobile) ──────
  // Pakai MockMobileAuthRepository untuk development
  if (useMockAuth) {
    getIt.registerSingleton<MobileAuthRepository>(
      MockMobileAuthRepository(tokenStorage: getIt<TokenStorage>()),
    );
  } else {
    getIt.registerSingleton<MobileAuthRepository>(
      MobileAuthRepository(tokenStorage: getIt<TokenStorage>()),
    );
  }

  // ── Zona Tarif Repository ────────────────────────────────
  // 🟡 MENGGUNAKAN DUMMY DATA SEMENTARA (backend belum fix endpoint)
  if (useMockZonaTarif) {
    print('🟡 [Injection] Using MOCK Zona Tarif (dummy data)');
    getIt.registerSingleton<IZonaTarifRepository>(
      MockZonaTarifRepository(),
    );
  } else {
    print('🟢 [Injection] Using REAL Zona Tarif API');
    getIt.registerSingleton<IZonaTarifRepository>(
      ZonaTarifRepository(dio: getIt()),
    );
  }

  // ── Tagihan Repository ────────────────────────────────────
  // 🟡 MENGGUNAKAN DUMMY DATA SEMENTARA (backend belum fix endpoint)
  if (useMockTagihan) {
    print('🟡 [Injection] Using MOCK Tagihan (dummy data)');
    getIt.registerLazySingleton<ITagihanRepository>(
      () => MockTagihanRepository(),
    );
  } else {
    print('🟢 [Injection] Using REAL Tagihan API');
    getIt.registerLazySingleton<ITagihanRepository>(
      () => TagihanRepository(getIt<Dio>()),
    );
  }

  // ── Pembayaran Repository ────────────────────────────────
  // 🟡 MENGGUNAKAN DUMMY DATA SEMENTARA (backend belum fix endpoint)
  if (useMockPembayaran) {
    print('🟡 [Injection] Using MOCK Pembayaran (instant validation)');
    getIt.registerLazySingleton<IPembayaranRepository>(
      () => MockPembayaranRepository(),
    );
  } else {
    print('🟢 [Injection] Using REAL Pembayaran API');
    getIt.registerLazySingleton<IPembayaranRepository>(
      () => PembayaranRepository(apiClient: getIt<Dio>()),
    );
  }

  // ── Bukti Pembayaran Repository ──────────────────────────
  // 🟡 MENGGUNAKAN DUMMY DATA SEMENTARA (backend belum fix endpoint)
  if (useMockBuktiBayar) {
    print('🟡 [Injection] Using MOCK Bukti Pembayaran (instant upload)');
    getIt.registerLazySingleton<IBuktiPembayaranRepository>(
      () => MockBuktiPembayaranRepository(),
    );
  } else {
    print('🟢 [Injection] Using REAL Bukti Pembayaran API');
    getIt.registerLazySingleton<IBuktiPembayaranRepository>(
      () => BuktiPembayaranRepository(apiClient: getIt<Dio>()),
    );
  }

  // ── Komplain Repository ──────────────────────────────────
  // API endpoint: /garbage-collection/api/v1/mobile/complaints
  print(
      '🟢 [Injection] Registering REAL Komplain API (auto-fallback to mock if 404)');
  getIt.registerLazySingleton<IKomplainRepository>(
    () => KomplainRepository(dio: getIt()),
  );

  // ── Komplain Cubit ──────────────────────────────────────
  print('🟢 [Injection] Registering Komplain Cubit (connected to API)');
  getIt.registerSingleton<KomplainCubit>(
    KomplainCubit(repository: getIt<IKomplainRepository>()),
  );
}
