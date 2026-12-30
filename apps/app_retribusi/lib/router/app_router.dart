import 'package:flutter/material.dart';
import '../features/auth/login_screen.dart';
import '../features/dashboard/screens/home_screen.dart';
import '../features/sewa_aset/screens/sewa_aset_screen.dart';
import '../features/sewa_aset/screens/aset_list_screen.dart';
import '../features/sewa_aset/screens/aset_detail_screen.dart';
import '../features/sewa_aset/screens/tarif_list_screen.dart';
import '../features/sewa_aset/screens/permohonan_list_screen.dart';
import '../features/sewa_aset/screens/permohonan_form_screen.dart';
import '../features/sewa_aset/screens/permohonan_detail_screen.dart' as sewa_aset_detail;
import '../features/sewa_aset/screens/perjanjian_list_screen.dart';
import '../features/sewa_aset/screens/perjanjian_detail_screen.dart';
import '../features/sewa_aset/screens/tagihan_aset_list_screen.dart';
import '../features/sewa_aset/screens/pembayaran_aset_list_screen.dart';
import '../features/sewa_aset/models/perjanjian_model.dart' as perjanjian_models;
import '../features/sewa_aset/models/permohonan_model.dart';
import '../features/tagihan/screens/tagihan_list_screen.dart';
import '../features/tagihan/screens/tagihan_detail_screen.dart';
import '../features/tagihan/screens/tagihan_item_detail_screen.dart';
import '../features/bayar/screens/bayar_screen.dart';
import '../features/bayar/screens/metode_pembayaran_screen.dart';
import '../features/bayar/screens/bayar_berhasil_screen.dart';
import '../features/bayar/screens/va_pembayaran_screen.dart';
import '../features/bayar/screens/qris_pembayaran_screen.dart';
import '../features/sewa_aset/screens/pembayaran_detail_screen.dart';
import '../features/sewa_aset/screens/komplain_list_screen.dart';
import '../features/sewa_aset/screens/komplain_detail_screen.dart';
import '../features/sewa_aset/screens/komplain_form_screen.dart';
import '../features/sewa_aset/models/complaint_model.dart';
import '../features/dashboard/models/tagihan_summary.dart';
import '../features/riwayat/screens/riwayat_screen.dart';
import '../features/profil/screens/profil_screen.dart';
import '../features/retribusi_pasar/screens/retribusi_pasar_screen.dart';
import '../features/retribusi_pasar/screens/kontrak_pasar_list_screen.dart';
import '../features/retribusi_pasar/screens/daftar_lapak_screen.dart';
import '../features/retribusi_pasar/screens/lapak_saya_screen.dart';
import '../features/retribusi_pasar/screens/lapak_kontrak_detail_screen.dart';
import '../features/retribusi_pasar/screens/permohonan_sewa_screen.dart';
import '../features/retribusi_pasar/screens/pengajuan_permohonan_screen.dart';
import '../features/retribusi_pasar/screens/permohonan_detail_screen.dart' as retribusi_pasar_detail;
import '../features/retribusi_pasar/screens/perjanjian_sewa_detail_screen.dart';
import '../features/retribusi_pasar/screens/penempatan_pelataran_screen.dart';
import '../features/retribusi_pasar/screens/pkl_registration_detail_screen.dart';
import '../features/retribusi_pasar/screens/pengajuan_penempatan_screen.dart';
import '../features/retribusi_pasar/models/pkl_registration_model.dart';
import '../features/retribusi_pasar/screens/tagihan_pasar_list_screen.dart';
import '../features/retribusi_pasar/screens/pembayaran_pasar_list_screen.dart';
import '../features/retribusi_pasar/screens/tagihan_pasar_detail_screen.dart';
import '../features/retribusi_pasar/screens/pembayaran_pasar_detail_screen.dart';
import '../features/retribusi_pasar/models/kontrak_pasar_model.dart';
import '../features/retribusi_pasar/models/pasar_bill_model.dart';
import '../features/retribusi_sampah/screens/retribusi_sampah_screen.dart';
import '../features/retribusi_sampah/screens/tarif_sampah_screen.dart';
import '../features/retribusi_sampah/screens/langganan_sampah_list_screen.dart';
import '../features/retribusi_sampah/screens/langganan_sampah_detail_screen.dart';
import '../features/retribusi_sampah/screens/langganan_sampah_form_screen.dart';
import '../features/retribusi_sampah/screens/tagihan_sampah_list_screen.dart';
import '../features/retribusi_sampah/screens/tagihan_sampah_detail_screen.dart';
import '../features/retribusi_sampah/screens/pembayaran_sampah_list_screen.dart';
import '../features/retribusi_sampah/screens/pembayaran_sampah_detail_screen.dart';
import '../features/retribusi_sampah/models/langganan_sampah_model.dart';
import '../features/retribusi_sampah/models/tagihan_sampah_model.dart';
import '../features/retribusi_sampah/screens/komplain_sampah_list_screen.dart';
import '../features/retribusi_sampah/screens/komplain_sampah_form_screen.dart';
import '../features/retribusi_sampah/screens/komplain_sampah_detail_screen.dart';
import '../scaffold/main_scaffold.dart';
import '../features/auth/screens/register_check_nik_screen.dart';
import '../features/auth/screens/register_user_form_screen.dart';
import '../features/auth/screens/register_taxpayer_form_screen.dart';
import '../features/auth/screens/register_success_screen.dart';
import '../features/notifikasi/screens/notifikasi_screen.dart';

class AppRouter {
  static const String root = '/';
  static const String login = '/login';
  static const String beranda = '/beranda';
  static const String sewaAset = '/sewa-aset';
  static const String retribusiPasar = '/retribusi-pasar';
  static const String retribusiPasarKontrak = '/retribusi-pasar/kontrak';
  static const String retribusiPasarLapakSaya = '/retribusi-pasar/lapak';
  static const String retribusiPasarLapakDetail = '/retribusi-pasar/lapak/detail';
  static const String retribusiPasarLapak = '/retribusi-pasar/pasar';
  static const String retribusiPasarPermohonan = '/retribusi-pasar/permohonan';
  static const String retribusiPasarPermohonanBaru = '/retribusi-pasar/permohonan/baru';
  static const String retribusiPasarPermohonanDetail = '/retribusi-pasar/permohonan/detail';
  static const String retribusiPasarPerjanjianDetail = '/retribusi-pasar/perjanjian/detail';
  static const String retribusiPasarPenempatan = '/retribusi-pasar/penempatan';
  static const String retribusiPasarPenempatanBaru = '/retribusi-pasar/penempatan/baru';
  static const String retribusiPasarPenempatanDetail = '/retribusi-pasar/penempatan/detail';
  static const String retribusiPasarTagihan = '/retribusi-pasar/tagihan';
  static const String retribusiPasarTagihanDetail = '/retribusi-pasar/tagihan/detail';
  static const String retribusiPasarPembayaran = '/retribusi-pasar/pembayaran';
  static const String retribusiPasarPembayaranDetail = '/retribusi-pasar/pembayaran/detail';
  static const String sewaAsetAset = '/sewa-aset/aset';
  static const String sewaAsetAsetDetail = '/sewa-aset/aset/detail';
  static const String sewaAsetTarif = '/sewa-aset/tarif';
  static const String sewaAsetPermohonan = '/sewa-aset/permohonan';
  static const String sewaAsetPermohonanBaru = '/sewa-aset/permohonan/baru';
  static const String sewaAsetPermohonanDetail = '/sewa-aset/permohonan/detail';
  static const String sewaAsetPerjanjian = '/sewa-aset/perjanjian';
  static const String sewaAsetPerjanjianDetail = '/sewa-aset/perjanjian/detail';
  static const String sewaAsetTagihan = '/sewa-aset/tagihan';
  static const String sewaAsetPembayaran = '/sewa-aset/pembayaran';
  static const String sewaAsetPembayaranDetail = '/sewa-aset/pembayaran/detail';
  static const String sewaAsetKomplain = '/sewa-aset/komplain';
  static const String sewaAsetKomplainDetail = '/sewa-aset/komplain/detail';
  static const String sewaAsetKomplainBaru = '/sewa-aset/komplain/baru';
  static const String tagihan = '/tagihan';
  static const String tagihanDetail = '/tagihan/detail';
  static const String tagihanItemDetail = '/tagihan/item-detail';
  static const String bayar = '/bayar';
  static const String bayarMetode = '/bayar/metode';
  static const String bayarVa = '/bayar/va';
  static const String bayarQris = '/bayar/qris';
  static const String bayarBerhasil = '/bayar/berhasil';
  static const String retribusiSampah = '/retribusi-sampah';
  static const String retribusiSampahTarif = '/retribusi-sampah/tarif';
  static const String retribusiSampahLangganan = '/retribusi-sampah/langganan';
  static const String retribusiSampahLanggananBaru = '/retribusi-sampah/langganan/baru';
  static const String retribusiSampahLanggananDetail = '/retribusi-sampah/langganan/detail';
  static const String retribusiSampahTagihan = '/retribusi-sampah/tagihan';
  static const String retribusiSampahTagihanDetail = '/retribusi-sampah/tagihan/detail';
  static const String retribusiSampahPembayaran = '/retribusi-sampah/pembayaran';
  static const String retribusiSampahPembayaranDetail = '/retribusi-sampah/pembayaran/detail';
  static const String retribusiSampahKomplain = '/retribusi-sampah/komplain';
  static const String retribusiSampahKomplainBaru = '/retribusi-sampah/komplain/baru';
  static const String retribusiSampahKomplainDetail = '/retribusi-sampah/komplain/detail';
  static const String riwayat = '/riwayat';
  static const String profil = '/profil';
  static const String registerCheckNik = '/register/check-nik';
  static const String registerUserForm = '/register/user-form';
  static const String registerTaxpayerForm = '/register/taxpayer-form';
  static const String registerSuccess = '/register/success';
  static const String notifikasi = '/notifikasi';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case root:
      case login:
        return _fade(const _LoginWrapper());

      case beranda:
        return _fade(
          const MainScaffold(currentIndex: 0, child: HomeScreen()),
        );

      case sewaAset:
        return MaterialPageRoute(
          builder: (_) => const SewaAsetScreen(),
          settings: settings,
        );

      case retribusiPasar:
        return MaterialPageRoute(
          builder: (_) => const RetribusiPasarScreen(),
          settings: settings,
        );

      case retribusiPasarKontrak:
        return MaterialPageRoute(
          builder: (_) => const KontrakPasarListScreen(),
          settings: settings,
        );

      case retribusiPasarLapakSaya:
        return MaterialPageRoute(
          builder: (_) => const LapakSayaScreen(),
          settings: settings,
        );

      case retribusiPasarLapakDetail:
        final kontrak = settings.arguments as KontrakPasarModel;
        return MaterialPageRoute(
          builder: (_) => LapakKontrakDetailScreen(kontrak: kontrak),
          settings: settings,
        );

      case retribusiPasarPermohonan:
        return MaterialPageRoute(
          builder: (_) => const PermohonanSewaScreen(),
          settings: settings,
        );

      case retribusiPasarPermohonanBaru:
        return MaterialPageRoute(
          builder: (_) => const PengajuanPermohonanScreen(),
          settings: settings,
        );

      case retribusiPasarPermohonanDetail:
        final kontrak = settings.arguments as KontrakPasarModel;
        return MaterialPageRoute(
          builder: (_) => retribusi_pasar_detail.PermohonanDetailScreen(kontrak: kontrak),
          settings: settings,
        );

      case retribusiPasarPerjanjianDetail:
        final kontrakPerjanjian = settings.arguments as KontrakPasarModel;
        return MaterialPageRoute(
          builder: (_) => PerjanjianSewaDetailScreen(kontrak: kontrakPerjanjian),
          settings: settings,
        );

      case retribusiPasarPenempatan:
        return MaterialPageRoute(
          builder: (_) => const PenempatanPelataranScreen(),
          settings: settings,
        );

      case retribusiPasarPenempatanBaru:
        return MaterialPageRoute(
          builder: (_) => const PengajuanPenempatanScreen(),
          settings: settings,
        );

      case retribusiPasarPenempatanDetail:
        final pkl = settings.arguments as PklRegistrationModel;
        return MaterialPageRoute(
          builder: (_) => PklRegistrationDetailScreen(pkl: pkl),
          settings: settings,
        );

      case retribusiPasarTagihan:
        return MaterialPageRoute(
          builder: (_) => const TagihanPasarListScreen(),
          settings: settings,
        );

      case retribusiPasarTagihanDetail:
        final bill = settings.arguments as PasarBillModel;
        return MaterialPageRoute(
          builder: (_) => TagihanPasarDetailScreen(bill: bill),
          settings: settings,
        );

      case retribusiPasarPembayaran:
        return MaterialPageRoute(
          builder: (_) => const PembayaranPasarListScreen(),
          settings: settings,
        );

      case retribusiPasarPembayaranDetail:
        final bill = settings.arguments as PasarBillModel;
        return MaterialPageRoute(
          builder: (_) => PembayaranPasarDetailScreen(bill: bill),
          settings: settings,
        );

      case retribusiPasarLapak:
        return MaterialPageRoute(
          builder: (_) => const DaftarLapakScreen(),
          settings: settings,
        );

      case sewaAsetAset:
        return MaterialPageRoute(
          builder: (_) => const AsetListScreen(),
          settings: settings,
        );

      case sewaAsetAsetDetail:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => AsetDetailScreen(
            assetId: args['id'] as int,
            assetName: args['name'] as String?,
          ),
          settings: settings,
        );

      case sewaAsetTarif:
        return MaterialPageRoute(
          builder: (_) => const TarifListScreen(),
          settings: settings,
        );

      case sewaAsetPermohonan:
        return MaterialPageRoute(
          builder: (_) => const PermohonanListScreen(),
          settings: settings,
        );

      case sewaAsetPermohonanBaru:
        return MaterialPageRoute(
          builder: (_) => const PermohonanFormScreen(),
          settings: settings,
        );

      case sewaAsetPermohonanDetail:
        final data = settings.arguments as PermohonanModel;
        return MaterialPageRoute(
          builder: (_) => sewa_aset_detail.PermohonanDetailScreen(permohonan: data),
          settings: settings,
        );

      case sewaAsetPerjanjian:
        return MaterialPageRoute(
          builder: (_) => const PerjanjianListScreen(),
          settings: settings,
        );

      case sewaAsetPerjanjianDetail:
        final data = settings.arguments as perjanjian_models.PerjanjianModel;
        return MaterialPageRoute(
          builder: (_) => PerjanjianDetailScreen(perjanjian: data),
          settings: settings,
        );

      case sewaAsetTagihan:
        return MaterialPageRoute(
          builder: (_) => const TagihanAsetListScreen(),
          settings: settings,
        );

      case sewaAsetPembayaran:
        return MaterialPageRoute(
          builder: (_) => const PembayaranAsetListScreen(),
          settings: settings,
        );

      case sewaAsetPembayaranDetail:
        final item = settings.arguments as TagihanItem;
        return MaterialPageRoute(
          builder: (_) => PembayaranDetailScreen(tagihan: item),
          settings: settings,
        );

      case sewaAsetKomplain:
        return MaterialPageRoute(
          builder: (_) => const KomplainListScreen(),
          settings: settings,
        );

      case sewaAsetKomplainBaru:
        return MaterialPageRoute(
          builder: (_) => const KomplainFormScreen(),
          settings: settings,
        );

      case sewaAsetKomplainDetail:
        final data = settings.arguments as ComplaintModel;
        return MaterialPageRoute(
          builder: (_) => KomplainDetailScreen(complaint: data),
          settings: settings,
        );

      case tagihan:
        return _fade(
          const MainScaffold(currentIndex: 1, child: TagihanListScreen()),
        );

      case tagihanDetail:
        final data = settings.arguments as TagihanData;
        return MaterialPageRoute(
          builder: (_) => TagihanDetailScreen(tagihan: data),
          settings: settings,
        );

      case tagihanItemDetail:
        final data = settings.arguments as TagihanItem;
        return MaterialPageRoute(
          builder: (_) => TagihanItemDetailScreen(tagihan: data),
          settings: settings,
        );

      case bayar:
        return _fade(
          const MainScaffold(currentIndex: 2, child: BayarScreen()),
        );

      case bayarMetode:
        final tagihan = settings.arguments as TagihanItem;
        return MaterialPageRoute(
          builder: (_) => MetodePembayaranScreen(tagihan: tagihan),
          settings: settings,
        );

      case bayarVa:
        final vaArgs = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => VaPembayaranScreen(
            tagihan: vaArgs['tagihan'] as TagihanItem,
            withAdminFee: vaArgs['withAdminFee'] as bool,
            metode: vaArgs['metode'] as String,
          ),
          settings: settings,
        );

      case bayarQris:
        final qrisTagihan = settings.arguments as TagihanItem;
        return MaterialPageRoute(
          builder: (_) => QrisPembayaranScreen(tagihan: qrisTagihan),
          settings: settings,
        );

      case bayarBerhasil:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => BayarBerhasilScreen(
            tagihan: args['tagihan'] as TagihanItem,
            metode: args['metode'] as String,
            nomorReferensiOverride: args['nomorReferensi'] as String?,
            totalBayar: args['totalBayar'] as int?,
          ),
          settings: settings,
        );

      case retribusiSampah:
        return MaterialPageRoute(
          builder: (_) => const RetribusiSampahScreen(),
          settings: settings,
        );

      case retribusiSampahTarif:
        return MaterialPageRoute(
          builder: (_) => const TarifSampahScreen(),
          settings: settings,
        );

      case retribusiSampahLangganan:
        return MaterialPageRoute(
          builder: (_) => const LanggananSampahListScreen(),
          settings: settings,
        );

      case retribusiSampahLanggananBaru:
        return MaterialPageRoute(
          builder: (_) => const LanggananSampahFormScreen(),
          settings: settings,
        );

      case retribusiSampahLanggananDetail:
        final data = settings.arguments as LanggananSampahModel;
        return MaterialPageRoute(
          builder: (_) => LanggananSampahDetailScreen(langganan: data),
          settings: settings,
        );

      case retribusiSampahTagihan:
        return MaterialPageRoute(
          builder: (_) => const TagihanSampahListScreen(),
          settings: settings,
        );

      case retribusiSampahTagihanDetail:
        final tagihanData = settings.arguments as TagihanSampahModel;
        return MaterialPageRoute(
          builder: (_) => TagihanSampahDetailScreen(tagihan: tagihanData),
          settings: settings,
        );

      case retribusiSampahPembayaran:
        return MaterialPageRoute(
          builder: (_) => const PembayaranSampahListScreen(),
          settings: settings,
        );

      case retribusiSampahPembayaranDetail:
        final pembayaranData = settings.arguments as TagihanSampahModel;
        return MaterialPageRoute(
          builder: (_) => PembayaranSampahDetailScreen(tagihan: pembayaranData),
          settings: settings,
        );

      case retribusiSampahKomplain:
        return MaterialPageRoute(
          builder: (_) => const KomplainSampahListScreen(),
          settings: settings,
        );

      case retribusiSampahKomplainBaru:
        return MaterialPageRoute(
          builder: (_) => const KomplainSampahFormScreen(),
          settings: settings,
        );

      case retribusiSampahKomplainDetail:
        final data = settings.arguments as ComplaintModel;
        return MaterialPageRoute(
          builder: (_) => KomplainSampahDetailScreen(complaint: data),
          settings: settings,
        );

      case riwayat:
        return _fade(
          const MainScaffold(currentIndex: 3, child: RiwayatScreen()),
        );

      case profil:
        return _fade(
          const MainScaffold(currentIndex: 4, child: ProfilScreen()),
        );

      case registerCheckNik:
        return MaterialPageRoute(
          builder: (_) => const RegisterCheckNikScreen(),
          settings: settings,
        );

      case registerUserForm:
        return MaterialPageRoute(
          builder: (_) => const RegisterUserFormScreen(),
          settings: settings,
        );

      case registerTaxpayerForm:
        return MaterialPageRoute(
          builder: (_) => const RegisterTaxpayerFormScreen(),
          settings: settings,
        );

      case registerSuccess:
        return MaterialPageRoute(
          builder: (_) => const RegisterSuccessScreen(),
          settings: settings,
        );

      case notifikasi:
        return MaterialPageRoute(
          builder: (_) => const NotifikasiScreen(),
          settings: settings,
        );

      default:
        return _fade(
          const MainScaffold(currentIndex: 0, child: HomeScreen()),
        );
    }
  }

  static PageRouteBuilder<dynamic> _fade(Widget child) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => child,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}

/// Wrapper yang handle redirect login → beranda
class _LoginWrapper extends StatelessWidget {
  const _LoginWrapper();

  @override
  Widget build(BuildContext context) {
    return LoginScreen(
      onLoginSuccess: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.beranda,
          (r) => false,
        );
      },
    );
  }
}
