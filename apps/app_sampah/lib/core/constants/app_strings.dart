/// APP STRINGS - Lokalisasi & Konstanta Teks Aplikasi
/// 
/// File ini menyimpan semua string yang digunakan di aplikasi
/// Memudahkan maintenance dan i18n di masa depan

class AppStrings {
  // ========== APP GENERAL ==========
  static const String appTitle = 'TAPATUPA (Retribusi Sampah)';
  static const String appSubtitle = 'Aplikasi Petugas Retribusi Sampah';

  // ========== AUTH SCREEN ==========
  static const String loginTitle = 'Masuk';
  static const String loginSubtitle = 'Petugas Retribusi Sampah';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Kata Sandi';
  static const String loginButton = 'Masuk';
  static const String forgotPassword = 'Lupa Kata Sandi?';
  static const String noAccount = 'Belum punya akun?';
  static const String registerHere = 'Daftar di sini';
  
  static const String loginError = 'Email atau kata sandi salah';
  static const String loginSuccess = 'Berhasil masuk';
  static const String logoutSuccess = 'Berhasil keluar';

  // ========== HOME SCREEN ==========
  static const String homeTitle = 'Dashboard';
  static const String welcomeMessage = 'Selamat datang,';
  static const String todayTagihan = 'Tagihan Hari Ini';
  static const String totalTagihan = 'Total Tagihan';
  static const String totalPembayaran = 'Total Pembayaran';

  // ========== TAGIHAN SCREEN ==========
  static const String taihanTitle = 'Daftar Tagihan';
  static const String noTagihan = 'Tidak ada tagihan';
  static const String tagihanJatuhTempo = 'Jatuh Tempo';
  static const String tagihanLunas = 'Lunas';
  static const String taihanBelumLunas = 'Belum Lunas';
  static const String filterBy = 'Filter';
  static const String sortBy = 'Urutkan';

  // ========== PEMBAYARAN SCREEN ==========
  static const String pembayaranTitle = 'Pembayaran';
  static const String methodPayment = 'Metode Pembayaran';
  static const String amountPaid = 'Jumlah Pembayaran';
  static const String confirmPayment = 'Konfirmasi Pembayaran';
  static const String paymentSuccess = 'Pembayaran berhasil';
  static const String paymentFailed = 'Pembayaran gagal';
  static const String paymentNote = 'Catatan';

  // ========== PROFIL SCREEN ==========
  static const String profilTitle = 'Profil';
  static const String editProfil = 'Edit Profil';
  static const String logoutButton = 'Keluar';
  static const String nameLabel = 'Nama Lengkap';
  static const String phoneLabel = 'Nomor Telepon';
  static const String addressLabel = 'Alamat';

  // ========== ERROR & VALIDATION ==========
  static const String errorLoadingData = 'Gagal memuat data';
  static const String errorNetwork = 'Kesalahan koneksi jaringan';
  static const String errorServer = 'Kesalahan server';
  static const String fieldRequired = 'Field ini wajib diisi';
  static const String invalidEmail = 'Email tidak valid';
  static const String passwordTooShort = 'Kata sandi minimal 6 karakter';

  // ========== BUTTONS & ACTIONS ==========
  static const String submitButton = 'Kirim';
  static const String cancelButton = 'Batal';
  static const String saveButton = 'Simpan';
  static const String deleteButton = 'Hapus';
  static const String editButton = 'Edit';
  static const String nextButton = 'Lanjut';
  static const String backButton = 'Kembali';
  static const String retryButton = 'Coba Lagi';
  static const String okButton = 'OK';

  // ========== EMPTY STATE ==========
  static const String emptyDataTitle = 'Tidak ada data';
  static const String emptyDataMessage = 'Data tidak tersedia saat ini';
  static const String emptyStateAction = 'Muat Ulang';
}
