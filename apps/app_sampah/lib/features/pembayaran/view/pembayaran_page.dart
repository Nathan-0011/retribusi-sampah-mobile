/// PEMBAYARAN PAGE - Elegant Cash Payment Validation for Petugas
///
/// Design:
/// - Detail tagihan di bagian atas (key info)
/// - Jumlah pembayaran otomatis pre-filled
/// - Metode pembayaran HANYA Tunai (cash)
/// - Validasi pembayaran dengan tombol "Sudah Membayar"
/// - Bottom navbar tetap visible untuk navigasi

import 'dart:async';

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/pembayaran_cubit.dart';
import '../cubit/pembayaran_state.dart';
import '../../tagihan/tagihan.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({
    super.key,
    this.tagihanId,
    this.initialAmount,
    this.paymentMethod,
  });

  final String? tagihanId;
  final double? initialAmount;
  final String? paymentMethod;

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.initialAmount?.toStringAsFixed(0) ?? '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grabSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.grabTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: AppColors.grabDivider,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          AppStrings.pembayaranTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.grabTextPrimary,
          ),
        ),
      ),
      body: BlocBuilder<PembayaranCubit, PembayaranState>(
        builder: (context, state) {
          if (state is PembayaranSuccess) {
            return _SuccessScreen(transactionId: state.referenceNumber);
          }
          if (state is PembayaranFailure) {
            return _FailureScreen(
              message: state.message,
              onRetry: context.read<PembayaranCubit>().reset,
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Tagihan Summary Card ─────────────────
                      _TagihanSummaryCard(tagihanId: widget.tagihanId),
                      const SizedBox(height: 20),

                      // ── Jumlah Pembayaran ────────────────────
                      _SectionCard(
                        title: AppStrings.amountPaid,
                        child: _AmountInput(
                          controller: _amountController,
                          amount: widget.initialAmount,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Metode Pembayaran ────────────────────
                      _SectionCard(
                        title: AppStrings.methodPayment,
                        child: _PaymentMethodSelector(
                          selected: _selectedMethod,
                          onChanged: (method) =>
                              setState(() => _selectedMethod = method),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Catatan ──────────────────────────────
                      _SectionCard(
                        title: AppStrings.paymentNote,
                        child: TextField(
                          controller: _notesController,
                          maxLines: 3,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.grabTextPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Tambahkan catatan (opsional)...',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: AppColors.grabTextHint,
                            ),
                            filled: true,
                            fillColor: AppColors.grabSurface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: AppColors.grabDivider),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: AppColors.grabDivider),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: AppColors.grabGreen, width: 2),
                            ),
                            contentPadding: const EdgeInsets.all(14),
                          ),
                        ),
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),

              // ── Sticky Confirm Button ────────────────────────
              _ConfirmButton(
                isLoading: state is PembayaranLoading,
                onConfirm: () => _handleConfirm(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleConfirm(BuildContext context, PembayaranState state) {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jumlah pembayaran tidak valid'),
          backgroundColor: Color(0xFFE82C2C),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Process payment dengan metode yang dipilih
    context.read<PembayaranCubit>().processPembayaran(
          tagihanId: widget.tagihanId ?? '',
          amount: amount,
          paymentMethod: widget.paymentMethod ?? 'cash',
          notes: null,
        );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DETAIL TAGIHAN CARD (Elegant, Primary Info)
// ═══════════════════════════════════════════════════════════════════════════

class _DetailTagihanCard extends StatelessWidget {
  const _DetailTagihanCard({
    required this.tagihanId,
    required this.amount,
  });

  final String? tagihanId;
  final double? amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.grabGreenLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabGreen, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Status
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.grabGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Retribusi Sampah',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.grabTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tagihanId != null
                          ? 'ID: $tagihanId'
                          : 'Pembayaran Manual',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grabTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'BELUM BAYAR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF59E0B),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Divider
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),

          // Info Row: Lokasi + Tanggal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kabupaten Tapanuli Utara',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.grabTextSecondary.withValues(alpha: 0.8),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 12,
                    color: AppColors.grabGreen,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.now()),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.grabTextSecondary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Amount Display (Highlighted)
          if (amount != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Tagihan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grabTextSecondary,
                    ),
                  ),
                  Text(
                    'Rp ${formatter.format(amount!)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.grabGreen,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AMOUNT SECTION (Auto Pre-filled, Read-only)
// ═══════════════════════════════════════════════════════════════════════════

class _AmountSection extends StatelessWidget {
  const _AmountSection({
    required this.amount,
    required this.controller,
  });

  final double? amount;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jumlah Pembayaran',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextSecondary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ─── Amount Input ───────────────────────────────────────────────────────────────

class _AmountInput extends StatelessWidget {
  const _AmountInput({required this.controller, required this.amount});
  final TextEditingController controller;
  final double? amount;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###', 'id_ID');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (amount != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.grabSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grabDivider),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grabTextPrimary,
                  ),
                ),
                Text(
                  amount != null ? formatter.format(amount!) : '0',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.grabGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jumlah otomatis dari tagihan',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.grabTextHint,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TUNAI VALIDATION SECTION (Only Cash Payment Method)
// ═══════════════════════════════════════════════════════════════════════════

class _MetodePembayaranSection extends StatelessWidget {
  const _MetodePembayaranSection({required this.paymentMethod});

  final String? paymentMethod;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String label, String note) = switch (paymentMethod) {
      'qris' => (
          Icons.qr_code_scanner_rounded,
          'QRIS',
          'Scan QR dari aplikasi dompet digital',
        ),
      'va' => (
          Icons.account_balance_rounded,
          'Virtual Account',
          'Transfer via ATM / mobile banking',
        ),
      _ => (
          Icons.payments_rounded,
          'Tunai (Cash)',
          'Pembayaran langsung ke petugas',
        ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Metode Pembayaran',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.grabGreenLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grabGreen, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.grabGreen, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grabTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        note,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.grabTextSecondary
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.grabGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check,
                      color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// CONFIRM CASH BUTTON (Sticky Footer)
// ═══════════════════════════════════════════════════════════════════════════

class _ConfirmCashButton extends StatelessWidget {
  const _ConfirmCashButton({
    required this.isLoading,
    required this.onConfirm,
  });

  final bool isLoading;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: isLoading ? null : onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.grabGreen,
                disabledBackgroundColor:
                    AppColors.grabGreen.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'SUDAH DIBAYAR',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// MONITORING PEMBAYARAN MASYARAKAT VIEW – REAL DATA dari API Tagihan
// ═══════════════════════════════════════════════════════════════════════════

class _PembayaranMonitoringView extends StatefulWidget {
  const _PembayaranMonitoringView();

  @override
  State<_PembayaranMonitoringView> createState() =>
      _PembayaranMonitoringViewState();
}

class _PembayaranMonitoringViewState
    extends State<_PembayaranMonitoringView> {
  String _searchQuery = '';
  // Metode pembayaran: API belum mengembalikan kolom ini, jadi kita hanya punya 'Semua'
  // Chip filter tetap ditampilkan untuk UI yang konsisten
  String _selectedMethod = 'Semua';

  @override
  void initState() {
    super.initState();
    // Muat data tagihan yang sudah lunas dari API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TagihanCubit>().loadPaidTagihan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###', 'id_ID');

    return AppShell(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.grabTextPrimary,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: AppColors.grabDivider,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => context.go(AppRoutes.home),
          ),
          title: const Text(
            'Pembayaran',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.grabTextPrimary,
            ),
          ),
          centerTitle: false,
        ),
        body: BlocBuilder<TagihanCubit, TagihanState>(
          builder: (context, state) {
            // ── Loading ──
            if (state is TagihanLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.grabGreen),
              );
            }

            // ── Error ──
            if (state is TagihanFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 54, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.grabTextSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<TagihanCubit>().loadPaidTagihan(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.grabGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              );
            }

            // ── Loaded / Empty ──
            final paidList = (state is TagihanLoaded)
                ? state.tagihanList.where((t) => t.status == TagihanStatus.paid).toList()
                : <Tagihan>[];

            // Filter search
            final filtered = paidList.where((t) {
              if (_searchQuery.isEmpty) return true;
              final q = _searchQuery.toLowerCase();
              return t.namaPelanggan.toLowerCase().contains(q) ||
                  t.billNo.toLowerCase().contains(q) ||
                  t.alamat.toLowerCase().contains(q);
            }).toList();

            final totalCollected =
                filtered.fold<double>(0, (sum, t) => sum + t.jumlah);

            return Column(
              children: [
                // ── Summary Banner ──
                Container(
                  color: AppColors.grabGreen,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      const Icon(Icons.payments_rounded,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Terkumpul',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Rp ${NumberFormat('#,###', 'id_ID').format(totalCollected)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${filtered.length} Lunas',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),



                // ── List Pembayaran ──
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.payments_outlined,
                                  size: 54,
                                  color: AppColors.grabTextHint
                                      .withOpacity(0.5)),
                              const SizedBox(height: 12),
                              const Text(
                                'Belum ada pembayaran lunas',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grabTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.grabGreen,
                          onRefresh: () async =>
                              context.read<TagihanCubit>().loadPaidTagihan(),
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final tagihan = filtered[index];

                              return InkWell(
                                onTap: () =>
                                    _showTagihanDetail(context, tagihan),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: AppColors.grabDivider),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // Icon Lunas
                                      Container(
                                        width: 46,
                                        height: 46,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFE8F5E9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.grabGreen,
                                            size: 24),
                                      ),
                                      const SizedBox(width: 14),

                                      // Info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              tagihan.namaPelanggan,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    AppColors.grabTextPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              tagihan.billNo,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    AppColors.grabTextSecondary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              tagihan.period,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: AppColors
                                                    .grabTextSecondary
                                                    .withOpacity(0.8),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Nominal & Badge
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Rp ${formatter.format(tagihan.jumlah)}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.grabGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE8F5E9),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'LUNAS',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900,
                                                color: Color(0xFF2E7D32),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showTagihanDetail(BuildContext context, Tagihan tagihan) {
    final formatter = NumberFormat('#,###', 'id_ID');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.grabDivider,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.grabGreen,
                size: 38,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Detail Pembayaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.grabTextPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pembayaran Berhasil & Lunas',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grabSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.grabDivider),
              ),
              child: Column(
                children: [
                  _buildDetailRow('No. Tagihan', tagihan.billNo),
                  const Divider(height: 20, color: AppColors.grabDivider),
                  _buildDetailRow('Nama', tagihan.namaPelanggan,
                      isBoldValue: true),
                  const Divider(height: 20, color: AppColors.grabDivider),
                  _buildDetailRow('Alamat', tagihan.alamat),
                  const Divider(height: 20, color: AppColors.grabDivider),
                  _buildDetailRow('Periode', tagihan.period),
                  const Divider(height: 20, color: AppColors.grabDivider),
                  _buildDetailRow('Tanggal Bayar', tagihan.tanggalDibuat),
                  const Divider(height: 20, color: AppColors.grabDivider),
                  _buildDetailRow(
                    'Total Bayar',
                    'Rp ${formatter.format(tagihan.jumlah)}',
                    isAmount: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side:
                      BorderSide(color: AppColors.grabGreen.withOpacity(0.5)),
                  foregroundColor: AppColors.grabGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tutup',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isBoldValue = false,
    bool isAmount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.grabTextSecondary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: isAmount
              ? Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.grabGreen,
                  ),
                  textAlign: TextAlign.right,
                )
              : Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        isBoldValue ? FontWeight.w700 : FontWeight.w600,
                    color: AppColors.grabTextPrimary,
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ],
    );
  }
}

// ─── Payment Method Selector ────────────────────────────────────────────────────

class _MethodData {
  const _MethodData(
      {required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final IconData icon;
}

class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector(
      {required this.selected, required this.onChanged});
  final String selected;
  final ValueChanged<String> onChanged;

  static const _methods = [
    _MethodData(value: 'cash', label: 'Tunai', icon: Icons.payments_rounded),
    _MethodData(
        value: 'transfer',
        label: 'Transfer',
        icon: Icons.account_balance_rounded),
    _MethodData(
        value: 'qris', label: 'QRIS', icon: Icons.qr_code_scanner_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _methods.map((method) {
        final isSelected = selected == method.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: method.value != _methods.last.value ? 8 : 0,
            ),
            child: GestureDetector(
              onTap: () => onChanged(method.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.grabGreenLight
                      : AppColors.grabSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.grabGreen
                        : AppColors.grabDivider,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      method.icon,
                      size: 22,
                      color: isSelected
                          ? AppColors.grabGreen
                          : AppColors.grabTextHint,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      method.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.grabGreen
                            : AppColors.grabTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Confirm Button ─────────────────────────────────────────────────────────────

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.isLoading, required this.onConfirm});
  final bool isLoading;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: isLoading ? null : onConfirm,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.grabGreen,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
              : const Text(
                  'KONFIRMASI PEMBAYARAN',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }
}

// ─── Success Screen ─────────────────────────────────────────────────────────────

class _SuccessScreen extends StatelessWidget {
  const _SuccessScreen({required this.transactionId});
  final String transactionId;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.grabGreenLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  size: 56, color: AppColors.grabGreen),
            ),
            const SizedBox(height: 24),
            const Text(
              'Pembayaran Berhasil!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.grabTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ID Transaksi: $transactionId',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.grabTextSecondary,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.grabGreen,
                minimumSize: const Size(200, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Kembali',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Failure Screen ─────────────────────────────────────────────────────────────

class _FailureScreen extends StatelessWidget {
  const _FailureScreen({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEEEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cancel_rounded,
                  size: 56, color: Color(0xFFE82C2C)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Pembayaran Gagal',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.grabTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.grabTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.grabGreen,
                minimumSize: const Size(200, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Coba Lagi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
