/// PEMBAYARAN CASH PAGE
///
/// Halaman konfirmasi bahwa petugas sudah menerima pembayaran dalam bentuk
/// tunai (cash) dari wajib retribusi.
/// Menampilkan detail tagihan lengkap (NIK + Nama) dan tombol konfirmasi.

import 'dart:async';

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../../home/cubit/home_cubit.dart';
import '../../tagihan/tagihan.dart';
import '../cubit/pembayaran_cubit.dart';
import '../cubit/pembayaran_state.dart';
import 'struk_pembayaran_page.dart';

class PembayaranCashPage extends StatelessWidget {
  const PembayaranCashPage({super.key, required this.args});

  final TagihanPaymentArgs args;

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 1,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          appBar: AppBar(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.tagihan),
            ),
            title: const Text(
              'Konfirmasi Pembayaran Tunai',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
          ),
          body: _CashConfirmBody(args: args),
        ),
      );
}

class _CashConfirmBody extends StatefulWidget {
  const _CashConfirmBody({required this.args});
  final TagihanPaymentArgs args;

  @override
  State<_CashConfirmBody> createState() => _CashConfirmBodyState();
}

class _CashConfirmBodyState extends State<_CashConfirmBody> {
  final _formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  @override
  Widget build(BuildContext context) {
    return BlocListener<PembayaranCubit, PembayaranState>(
      listener: (context, state) {
        if (state is PembayaranSuccess) {
          // Refresh daftar tagihan agar status berubah ke LUNAS
          context.read<TagihanCubit>().refreshTagihan();
          // Refresh dashboard agar angka "Sudah Terbayar" ikut berubah secara real-time
          context.read<HomeCubit>().refresh();
          _showSuccessDialog(context, state.referenceNumber);
        }
        if (state is PembayaranFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red[700],
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: BlocBuilder<PembayaranCubit, PembayaranState>(
        builder: (context, state) {
          final isLoading = state is PembayaranProcessing;
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Cash Icon Banner ────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.payments_rounded,
                                size: 36,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Pembayaran Tunai',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Konfirmasi bahwa petugas telah menerima\npembayaran tunai dari wajib retribusi',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Data Wajib Retribusi ─────────────────────────────
                      _InfoCard(
                        title: 'Data Wajib Retribusi',
                        rows: [
                          _InfoRow(
                            label: 'Nama',
                            value: widget.args.taxpayerName,
                          ),
                          if (widget.args.taxpayerNik != null)
                            _InfoRow(
                              label: 'NIK',
                              value: widget.args.taxpayerNik!,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Rincian Tagihan ─────────────────────────────────
                      _InfoCard(
                        title: 'Rincian Tagihan',
                        rows: [
                          _InfoRow(
                            label: 'No. Tagihan',
                            value: widget.args.billNo,
                          ),
                          _InfoRow(
                            label: 'Periode',
                            value: widget.args.period,
                          ),
                        ],
                        footer: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total yang Diterima',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.grabTextPrimary,
                              ),
                            ),
                            Text(
                              _formatCurrency.format(widget.args.jumlah),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Pernyataan Konfirmasi ────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FFF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFA5D6A7), width: 1),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 18, color: Color(0xFF2E7D32)),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Dengan mengkonfirmasi, Anda menyatakan bahwa uang tunai sejumlah di atas '
                                'telah diterima dari wajib retribusi dan siap disetorkan sesuai prosedur.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF1B5E20),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // ── Sticky Confirm Button ────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: FilledButton.icon(
                    onPressed: isLoading
                        ? null
                        : () => _handleConfirm(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      disabledBackgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_rounded, size: 20),
                    label: Text(
                      isLoading
                          ? 'Memproses...'
                          : 'Konfirmasi Penerimaan Tunai',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleConfirm(BuildContext context) {
    context.read<PembayaranCubit>().processPembayaran(
          tagihanId: widget.args.tagihanId.toString(),
          amount: widget.args.jumlah,
          paymentMethod: 'cash',
        );
  }

  void _showSuccessDialog(BuildContext context, String referenceNumber) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  size: 44, color: Color(0xFF2E7D32)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pembayaran Dikonfirmasi!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.grabTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Pembayaran tunai atas nama ${widget.args.taxpayerName} '
              'berhasil dikonfirmasi.',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.grabTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.grabSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.receipt_outlined,
                      size: 14, color: AppColors.grabTextHint),
                  const SizedBox(width: 6),
                  Text(
                    'Ref: $referenceNumber',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.grabTextSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go(AppRoutes.tagihan);
            },
            child: const Text('Selesai'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              context.push(
                AppRoutes.strukPembayaran,
                extra: StrukPembayaranArgs(
                  tagihanArgs: widget.args,
                  referenceNumber: referenceNumber,
                  paymentMethod: 'cash',
                  paidAt: DateTime.now(),
                ),
              );
            },
            icon: const Icon(Icons.receipt_long_rounded, size: 16),
            label: const Text('Lihat Struk'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HELPER WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.rows,
    this.footer,
  });

  final String title;
  final List<_InfoRow> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextSecondary,
            ),
          ),
          const Divider(height: 20, color: AppColors.grabDivider),
          ...rows.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        r.label,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        r.value,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextPrimary,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              )),
          if (footer != null) ...[
            const Divider(height: 20, color: AppColors.grabDivider),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
}
