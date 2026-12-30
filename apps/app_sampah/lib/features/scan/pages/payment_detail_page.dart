/// PAYMENT DETAIL PAGE - Menampilkan detail tagihan dan pilihan pembayaran
///
/// Flows:
/// 1. Tampilkan detail pelanggan & tagihan
/// 2. Pilih metode pembayaran (Tunai/Transfer/QRIS)
/// 3. Input catatan (opsional)
/// 4. Konfirmasi pembayaran

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';
import '../models/billing_data.dart';

class PaymentDetailPage extends StatefulWidget {
  const PaymentDetailPage({
    super.key,
    required this.billing,
  });

  final BillingData billing;

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  late TextEditingController _notesController;
  late TextEditingController _referenceController;
  String? _selectedMethod;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    _referenceController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _confirmPayment() {
    if (_selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih metode pembayaran terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Get officer ID from somewhere (session/auth)
    const officerId = 'OFFICER-001'; // TODO: Get from auth cubit

    context.read<ScanCubit>().confirmPayment(
          billing: widget.billing,
          paymentMethod: _selectedMethod!,
          officerId: officerId,
          notes: _notesController.text,
          referenceNumber: _referenceController.text,
        );
  }

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 2,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          appBar: AppBar(
            title: const Text('Detail Pembayaran'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => context.pop(),
            ),
            elevation: 0,
            scrolledUnderElevation: 0.5,
          ),
          body: BlocListener<ScanCubit, ScanState>(
            listenWhen: (previous, current) =>
                current is PaymentSuccess || current is PaymentFailure,
            listener: (context, state) {
              if (state is PaymentSuccess) {
                // Show success dialog
                _showSuccessDialog(context, state);
              }

              if (state is PaymentFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: BlocBuilder<ScanCubit, ScanState>(
              builder: (context, state) {
                if (state is PaymentProcessing) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor:
                                AlwaysStoppedAnimation(AppColors.grabGreen),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Memproses pembayaran...',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── BILLING INFO ──────────────────────────────────────
                      _buildBillingCard(),
                      const SizedBox(height: 24),

                      // ─── PAYMENT METHODS ───────────────────────────────────
                      _buildPaymentMethodSection(),
                      const SizedBox(height: 24),

                      // ─── NOTES (OPTIONAL) ──────────────────────────────────
                      _buildNotesSection(),
                      const SizedBox(height: 24),

                      // ─── PAYMENT HISTORY ───────────────────────────────────
                      if (widget.billing.paymentHistory.isNotEmpty)
                        _buildPaymentHistorySection(),

                      const SizedBox(height: 32),

                      // ─── CONFIRM BUTTON ────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _confirmPayment,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.grabGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Konfirmasi Pembayaran',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

  Widget _buildBillingCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.grabDivider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Detail Tagihan',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(widget.billing.status.colorValue)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.billing.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(widget.billing.status.colorValue),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(height: 0.5),
            const SizedBox(height: 16),

            // Customer Info
            _buildDetailRow(
              label: 'Nama Pelanggan',
              value: widget.billing.customerName,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              label: 'Nomor Langganan',
              value: widget.billing.subscriptionNumber,
              icon: Icons.card_membership_outlined,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              label: 'Alamat',
              value: widget.billing.address,
              icon: Icons.location_on_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              label: 'Telepon',
              value: widget.billing.phoneNumber,
              icon: Icons.phone_outlined,
            ),

            const SizedBox(height: 16),
            const Divider(height: 0.5),
            const SizedBox(height: 16),

            // Amount Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Periode',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grabTextHint,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.billing.billingPeriod,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total Tagihan',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grabTextHint,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rp ${NumberFormat('#,###', 'id_ID').format(widget.billing.amount)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.grabGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (widget.billing.isOverdue) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: const Color(0xFFE82C2C).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_rounded,
                      color: Color(0xFFE82C2C),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tagihan sudah jatuh tempo sejak ${DateFormat('d MMM yyyy', 'id_ID').format(widget.billing.dueDate)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFE82C2C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );

  Widget _buildPaymentMethodSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih Metode Pembayaran',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodCard(
            label: 'Tunai',
            icon: Icons.local_atm_outlined,
            value: 'tunai',
          ),
          const SizedBox(height: 10),
          _buildPaymentMethodCard(
            label: 'Transfer Bank',
            icon: Icons.account_balance_outlined,
            value: 'transfer',
            showReference: true,
          ),
          const SizedBox(height: 10),
          _buildPaymentMethodCard(
            label: 'QRIS',
            icon: Icons.qr_code_2_outlined,
            value: 'qris',
            showReference: true,
          ),
        ],
      );

  Widget _buildPaymentMethodCard({
    required String label,
    required IconData icon,
    required String value,
    bool showReference = false,
  }) =>
      GestureDetector(
        onTap: () => setState(() => _selectedMethod = value),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _selectedMethod == value
                  ? AppColors.grabGreen
                  : AppColors.grabDivider,
              width: _selectedMethod == value ? 2 : 1,
            ),
            boxShadow: [
              if (_selectedMethod == value)
                BoxShadow(
                  color: AppColors.grabGreen.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(icon, color: AppColors.grabGreen, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (_selectedMethod == value)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.grabGreen,
                      size: 24,
                    )
                  else
                    const Icon(
                      Icons.radio_button_unchecked,
                      color: AppColors.grabTextHint,
                      size: 24,
                    ),
                ],
              ),
              if (showReference && _selectedMethod == value) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: value == 'transfer'
                      ? _referenceController
                      : _referenceController,
                  decoration: InputDecoration(
                    hintText: value == 'transfer'
                        ? 'No. Referensi Transfer'
                        : 'No. Referensi QRIS',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    isDense: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      );

  Widget _buildNotesSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan (Opsional)',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Tambahkan catatan untuk pembayaran ini...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      );

  Widget _buildPaymentHistorySection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat Pembayaran',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          ...widget.billing.paymentHistory.map(
            (payment) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.grabDivider),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${DateFormat('d MMM yyyy', 'id_ID').format(payment.date)} • ${payment.method}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'oleh ${payment.verifiedBy}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.grabTextHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rp ${NumberFormat('#,###', 'id_ID').format(payment.amount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.grabGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _buildDetailRow({
    required String label,
    required String value,
    required IconData icon,
    int maxLines = 1,
  }) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.grabTextHint),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.grabTextHint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.grabTextPrimary,
                  ),
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      );

  void _showSuccessDialog(BuildContext context, PaymentSuccess state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.grabGreen,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Pembayaran Berhasil',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                state.message,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grabTextHint,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'ID Pembayaran: ${state.paymentId}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.grabTextSecondary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.go(AppRoutes.home);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.grabGreen,
                  ),
                  child: const Text('Kembali ke Beranda'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
