/// APP ROUTES - Route Path Constants
/// 
/// File ini menyimpan semua route paths yang digunakan di aplikasi
/// Memudahkan navigation dan route management

class AppRoutes {
  // Splash & Auth
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';

  // Main App (After Auth)
  static const String home = '/home';
  static const String tagihan = '/tagihan';
  static const String tagihanDetail = '/tagihan/:id';
  static const String pembayaran = '/pembayaran';
  static const String riwayat = '/riwayat';
  static const String profil = '/profil';
  static const String zonaTarif = '/zona-tarif';

  // Langganan Feature
  static const String langganan = '/langganan';
  static const String langgananDetail = '/langganan/:id';
  static const String langgananTambah = '/langganan/tambah';
  static const String wajibRetribusiTambah = '/wajib-retribusi/tambah';

  // Scan & Payment
  static const String scan = '/scan';
  static const String scanDetail = '/scan/detail';

  // Payment Method Pages
  static const String pembayaranCash = '/pembayaran/cash';
  static const String pembayaranQris = '/pembayaran/qris';
  static const String pembayaranVa = '/pembayaran/va';
  static const String strukPembayaran = '/pembayaran/struk';

  // Komplain Feature
  static const String komplain = '/komplain';
  static const String komplainDetail = '/komplain/:id';

  // Error & 404
  static const String error = '/error';
  static const String notFound = '/404';
}
