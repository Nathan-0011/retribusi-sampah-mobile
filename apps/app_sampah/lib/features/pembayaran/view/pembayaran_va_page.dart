/// PEMBAYARAN VA PAGE
///
/// Menampilkan data tagihan lengkap (NIK + Nama Wajib Retribusi) beserta
/// nomor Virtual Account untuk pembayaran melalui ATM / Mobile Banking.
/// Juga digunakan untuk metode Transfer Antar Bank (withAdminFee: true).

import 'dart:math';

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../../tagihan/tagihan.dart';
import 'pembayaran_qris_page.dart'
    show PayTaxpayerInfoBanner, PayInstruksiCard, PayBottomBar;

class PembayaranVaPage extends StatefulWidget {
  const PembayaranVaPage({super.key, required this.args});

  final TagihanPaymentArgs args;

  @override
  State<PembayaranVaPage> createState() => _PembayaranVaPageState();
}

class _PembayaranVaPageState extends State<PembayaranVaPage> {
  late final String _nomorVa;

  static const int _adminFee = 2000;

  bool get _isTransfer => widget.args.withAdminFee;

  double get _totalBayar =>
      widget.args.jumlah + (_isTransfer ? _adminFee : 0);

  final _formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  static const _vaColor = Color(0xFF0D47A1);
  static const _transferColor = Color(0xFF1565C0);

  Color get _color => _isTransfer ? _transferColor : _vaColor;

  @override
  void initState() {
    super.initState();
    _nomorVa = _generateVa(widget.args.tagihanId);
  }

  /// Generate 16-digit VA: prefix Bank Sumut 1145 + 12 digit dari bill id
  static String _generateVa(int billId) {
    final rand = Random(billId.abs());
    final suffix = List.generate(12, (_) => rand.nextInt(10)).join();
    return '1145$suffix';
  }

  void _copyVa(BuildContext context) {
    Clipboard.setData(ClipboardData(text: _nomorVa));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nomor VA berhasil disalin'),
        duration: Duration(seconds: 2),
        backgroundColor: _vaColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 1,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          appBar: AppBar(
            backgroundColor: _color,
            elevation: 0,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.tagihan),
            ),
            title: Text(
              _isTransfer ? 'Transfer Antar Bank' : 'Virtual Account',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Wajib Retribusi Info ──────────────────────────────────
                PayTaxpayerInfoBanner(
                  taxpayerName: widget.args.taxpayerName,
                  taxpayerNik: widget.args.taxpayerNik,
                  color: _color,
                ),
                const SizedBox(height: 16),

                // ── Bank Header ───────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_color, _color.withValues(alpha: 0.8)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bank Sumut',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            _isTransfer
                                ? 'Transfer Antar Bank — kode 1145'
                                : 'PT Bank Pembangunan Daerah Sumatera Utara',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── VA Number Card ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.grabDivider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isTransfer
                            ? 'Nomor Rekening Tujuan'
                            : 'Nomor Virtual Account',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _nomorVa,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: _color,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('Salin'),
                            onPressed: () => _copyVa(context),
                            style:
                                TextButton.styleFrom(foregroundColor: _color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 13,
                              color: AppColors.grabTextHint),
                          const SizedBox(width: 4),
                          const Text(
                            'Atas nama: PEMDA KAB. TAPANULI UTARA',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.grabTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Rincian Pembayaran ────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.grabDivider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rincian Pembayaran',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                      const Divider(height: 20),
                      _DetailRow(
                          label: 'Nomor Tagihan',
                          value: widget.args.billNo),
                      const SizedBox(height: 8),
                      _DetailRow(
                          label: 'Periode', value: widget.args.period),
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'Jumlah Tagihan',
                        value: _formatCurrency.format(widget.args.jumlah),
                      ),
                      if (_isTransfer) ...[
                        const SizedBox(height: 8),
                        _DetailRow(
                          label: 'Biaya Transfer',
                          value: _formatCurrency.format(_adminFee),
                        ),
                      ],
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total yang Harus Dibayar',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: AppColors.grabTextPrimary,
                            ),
                          ),
                          Text(
                            _formatCurrency.format(_totalBayar),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: _color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Instruksi ─────────────────────────────────────────────
                PayInstruksiCard(
                  color: _color,
                  steps: _isTransfer
                      ? [
                          'Login ke mobile banking / internet banking bank Anda.',
                          'Pilih menu Transfer Antar Bank.',
                          'Masukkan kode bank Bank Sumut (1145) diikuti nomor rekening di atas.',
                          'Masukkan nominal sesuai "Total yang Harus Dibayar" (termasuk biaya transfer).',
                          'Periksa nama penerima: PEMDA KAB. TAPANULI UTARA.',
                          'Konfirmasi dan selesaikan transfer.',
                        ]
                      : [
                          'Melalui ATM: Pilih Pembayaran → Virtual Account → masukkan nomor VA.',
                          'Melalui Teller: Kunjungi kantor Bank Sumut terdekat dengan nomor VA.',
                          'Melalui Mobile Banking Bank Sumut: Pilih Bayar → Virtual Account.',
                          'Masukkan nominal sesuai "Total yang Harus Dibayar".',
                          'Simpan bukti pembayaran sebagai referensi.',
                        ],
                ),
                const SizedBox(height: 12),

                // ── Masa berlaku ──────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFFFFD700), width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 18, color: Color(0xFF856404)),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Nomor VA ini berlaku selama 24 jam. Bayar sebelum masa berlaku habis.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF856404),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          bottomNavigationBar: PayBottomBar(
            label: _isTransfer
                ? 'Saya Sudah Transfer'
                : 'Saya Sudah Membayar',
            color: _color,
            onPressed: () => _onSudahBayar(context),
          ),
        ),
      ),
    );
  }

  void _onSudahBayar(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(_isTransfer
            ? 'Konfirmasi Transfer'
            : 'Konfirmasi Pembayaran VA'),
        content: Text(
          'Apakah wajib retribusi ${widget.args.taxpayerName} sudah menyelesaikan '
          'pembayaran via ${_isTransfer ? 'Transfer Antar Bank' : 'Virtual Account'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Belum'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Pembayaran ${_isTransfer ? 'transfer' : 'VA'} '
                    'untuk ${widget.args.taxpayerName} '
                    'ditandai selesai. No. VA: $_nomorVa',
                  ),
                  backgroundColor: _color,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context.go(AppRoutes.tagihan);
            },
            style: FilledButton.styleFrom(backgroundColor: _color),
            child: const Text('Sudah Bayar'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.grabTextSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.grabTextPrimary,
            ),
          ),
        ],
      );
}
