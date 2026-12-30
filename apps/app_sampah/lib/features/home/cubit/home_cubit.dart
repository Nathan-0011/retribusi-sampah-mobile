import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../features/komplain/data/i_komplain_repository.dart';
import '../../../features/tagihan/data/i_tagihan_repository.dart';
import '../../../features/tagihan/data/tagihan_model.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this.tagihanRepository,
    required this.komplainRepository,
  }) : super(const HomeInitial());

  final ITagihanRepository tagihanRepository;
  final IKomplainRepository komplainRepository;

  String _lastUserName = '';

  /// Load dashboard data
  Future<void> loadDashboard(String userName) async {
    _lastUserName = userName;
    emit(const HomeLoading());

    try {
      // 1. Fetch Tagihan (untuk list terbaru)
      final tagihanRes =
          await tagihanRepository.getTagihanList(page: 1, perPage: 50);
      final tagihanList = tagihanRes.data;

      // Calculate Stats yang BENAR dari data real
      // Ambil total tagihan keseluruhan
      final totalTagihan = tagihanRes.total;

      // Ambil total tagihan yang BELUM BAYAR (UNPAID)
      final unpaidRes = await tagihanRepository.getTagihanList(
          page: 1, perPage: 1, status: 'UNPAID');
      final tagihanJatuhTempo = unpaidRes.total;

      // Ambil total tagihan yang SUDAH DIBAYAR (PAID)
      final paidRes = await tagihanRepository.getTagihanList(
          page: 1, perPage: 1, status: 'PAID');
      final totalSudahTerbayar = paidRes.total;

      // Hitung total uang pembayaran (hanya dari list yang ada di halaman ini untuk activity)
      // atau jika ingin akurat total uangnya butuh endpoint report tersendiri.
      // Di sini kita biarkan perhitungan uang dari list halaman 1 saja)
      double totalPembayaran = 0;
      for (var t in tagihanList) {
        if (t.status == TagihanStatus.paid) {
          totalPembayaran += t.jumlah;
        }
      }

      // 2. Fetch Komplain
      final komplainRes =
          await komplainRepository.getKomplainList(page: 1, pageSize: 10);
      final komplainList = komplainRes.data;

      // 3. Build Activities
      final activities = <ActivityItem>[];
      final formatter = NumberFormat.currency(
          locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

      // Tambahkan Tagihan terbaru ke aktivitas
      for (var t in tagihanList.take(2)) {
        if (t.status == TagihanStatus.paid) {
          activities.add(ActivityItem(
            title: 'Pembayaran Berhasil',
            subtitle: t.namaPelanggan,
            amount: formatter.format(t.jumlah),
            time: _formatDate(t.tanggalDibuat),
            icon: Icons.payments_rounded,
            color: const Color(0xFF00B14F),
            bgColor: const Color(0xFFE8F8EE),
          ));
        } else {
          activities.add(ActivityItem(
            title: 'Tagihan Baru',
            subtitle: t.namaPelanggan,
            amount: formatter.format(t.jumlah),
            time: _formatDate(t.tanggalDibuat),
            icon: Icons.receipt_long_rounded,
            color: const Color(0xFFE65100),
            bgColor: const Color(0xFFFFF3E0),
          ));
        }
      }

      // Tambahkan Komplain ke aktivitas
      for (var k in komplainList.take(1)) {
        activities.add(ActivityItem(
          title: 'Komplain Masuk',
          subtitle: k.namaPelapor,
          amount: '',
          time: _formatDateFromDateTime(k.tanggalKomplain),
          icon: Icons.report_problem_rounded,
          color: const Color(0xFFFBC02D),
          bgColor: const Color(0xFFFFF9C4),
        ));
      }

      emit(HomeLoaded(
        userName: userName,
        totalTagihan: totalTagihan,
        tagihanJatuhTempo: tagihanJatuhTempo,
        totalSudahTerbayar: totalSudahTerbayar,
        totalPembayaran: totalPembayaran,
        complaints: komplainList,
        activities: activities,
      ));
    } catch (e) {
      emit(HomeFailure(message: 'Gagal memuat dashboard: ${e.toString()}'));
    }
  }

  /// Refresh dashboard data
  Future<void> refresh() async {
    if (_lastUserName.isNotEmpty) {
      await loadDashboard(_lastUserName);
    }
  }

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('dd MMM').format(dt);
    } catch (_) {
      return 'Hari ini';
    }
  }

  String _formatDateFromDateTime(DateTime dt) =>
      DateFormat('dd MMM').format(dt);
}
