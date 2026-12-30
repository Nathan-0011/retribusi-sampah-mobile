/// PEMBAYARAN QRIS PAGE
///
/// Menampilkan data tagihan lengkap (NIK + Nama Wajib Retribusi) beserta
/// kode QR QRIS untuk pembayaran melalui e-wallet atau mobile banking.

import 'dart:math';

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../../tagihan/tagihan.dart';

class PembayaranQrisPage extends StatefulWidget {
  const PembayaranQrisPage({super.key, required this.args});

  final TagihanPaymentArgs args;

  @override
  State<PembayaranQrisPage> createState() => _PembayaranQrisPageState();
}

class _PembayaranQrisPageState extends State<PembayaranQrisPage> {
  late final String _qrisData;
  late final String _nomorReferensi;

  final _formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  static const _qrisColor = Color(0xFF00897B);

  @override
  void initState() {
    super.initState();
    _nomorReferensi = 'QRIS-${widget.args.tagihanId}';
    // Generate QRIS string mengikuti format NMID QRIS Indonesia
    final billIdPadded =
        widget.args.tagihanId.toString().padRight(10, '0').substring(0, 10);
    _qrisData =
        '00020101021226570014ID.CO.BANKSUMUT.WWW0118936008170$billIdPadded'
        '0208BKADTAPUT5204499953033605802ID5925PEMDA KAB TAPANULI UTARA'
        '6015TARUTUNG TAPUT6304ABCD';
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
            backgroundColor: _qrisColor,
            elevation: 0,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.tagihan),
            ),
            title: const Text(
              'Bayar dengan QRIS',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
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
                  color: _qrisColor,
                ),
                const SizedBox(height: 16),

                // ── Merchant Info ─────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 14),
                  decoration: BoxDecoration(
                    color: _qrisColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: _qrisColor.withValues(alpha: 0.25), width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE63946),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Center(
                          child: Text(
                            'QRIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PEMDA KAB. TAPANULI UTARA',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.grabTextPrimary,
                              ),
                            ),
                            Text(
                              'BKAD — Retribusi Kebersihan & Sampah',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.grabTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── QR Code Card ──────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // QRIS badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE63946),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'QRIS',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Satu untuk semua',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grabTextSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      QrImageView(
                        data: _qrisData,
                        version: QrVersions.auto,
                        size: 220,
                        backgroundColor: Colors.white,
                        errorCorrectionLevel: QrErrorCorrectLevel.M,
                      ),
                      const SizedBox(height: 16),

                      // Amount
                      const Text(
                        'Nominal Pembayaran',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency.format(widget.args.jumlah),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: _qrisColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.args.billNo} — ${widget.args.period}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grabTextSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Scan dengan aplikasi e-wallet atau mobile banking apapun',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.grabTextHint,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Instruksi ─────────────────────────────────────────────
                PayInstruksiCard(
                  color: _qrisColor,
                  steps: const [
                    'Buka aplikasi e-wallet atau mobile banking Anda.',
                    'Pilih menu "Scan QR" atau "QRIS".',
                    'Scan kode QR di atas.',
                    'Pastikan nama merchant: PEMDA KAB. TAPANULI UTARA.',
                    'Masukkan nominal pembayaran jika diminta.',
                    'Konfirmasi dan selesaikan pembayaran.',
                  ],
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          bottomNavigationBar: PayBottomBar(
            label: 'Sudah Membayar via QRIS',
            color: _qrisColor,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Pembayaran'),
        content: Text(
          'Apakah wajib retribusi ${widget.args.taxpayerName} sudah menyelesaikan '
          'pembayaran melalui QRIS?',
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
                    'Pembayaran QRIS untuk ${widget.args.taxpayerName} '
                    'ditandai selesai. No. Ref: $_nomorReferensi',
                  ),
                  backgroundColor: _qrisColor,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context.go(AppRoutes.tagihan);
            },
            style:
                FilledButton.styleFrom(backgroundColor: _qrisColor),
            child: const Text('Sudah Bayar'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED HELPER WIDGETS (used by QRIS, VA, Transfer pages)
// ─────────────────────────────────────────────────────────────────────────────

class PayTaxpayerInfoBanner extends StatelessWidget {
  const PayTaxpayerInfoBanner({
    super.key,
    required this.taxpayerName,
    required this.taxpayerNik,
    required this.color,
  });

  final String taxpayerName;
  final String? taxpayerNik;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.person_rounded, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  taxpayerName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grabTextPrimary,
                  ),
                ),
                if (taxpayerNik != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'NIK: $taxpayerNik',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.grabTextSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PayInstruksiCard extends StatelessWidget {
  const PayInstruksiCard({super.key, required this.steps, required this.color});

  final List<String> steps;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cara Pembayaran',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${e.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e.value,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grabTextSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class PayBottomBar extends StatelessWidget {
  const PayBottomBar({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
