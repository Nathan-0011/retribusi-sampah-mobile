import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../cubit/pembayaran_cubit.dart';
import '../cubit/pembayaran_state.dart';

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
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.grabSurface,
        appBar: AppBar(
          title: const Text(AppStrings.pembayaranTitle),
          backgroundColor: Colors.white,
          foregroundColor: AppColors.grabTextPrimary,
        ),
        body: BlocBuilder<PembayaranCubit, PembayaranState>(
          builder: (context, state) {
            if (state is PembayaranSuccess) {
              return _PaymentResult(
                title: 'Pembayaran berhasil',
                detail: 'Nomor referensi: ${state.referenceNumber}',
                onContinue: () => context.go(AppRoutes.home),
              );
            }
            if (state is PembayaranFailure) {
              return _PaymentResult(
                title: 'Pembayaran gagal',
                detail: state.message,
                onContinue: context.read<PembayaranCubit>().reset,
              );
            }

            final isProcessing = state is PembayaranProcessing;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Konfirmasi pembayaran',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('ID tagihan: ${widget.tagihanId ?? '-'}'),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Jumlah pembayaran (Rp)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Metode: ${widget.paymentMethod ?? 'Tunai'}',
                          style: const TextStyle(
                            color: AppColors.grabTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed:
                                isProcessing ? null : () => _submit(context),
                            child: isProcessing
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Konfirmasi pembayaran'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );

  void _submit(BuildContext context) {
    final amount = double.tryParse(_amountController.text.trim());
    if (widget.tagihanId == null ||
        widget.tagihanId!.isEmpty ||
        amount == null ||
        amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID tagihan dan jumlah pembayaran harus valid.'),
        ),
      );
      return;
    }

    context.read<PembayaranCubit>().processPembayaran(
          tagihanId: widget.tagihanId!,
          amount: amount,
          paymentMethod: widget.paymentMethod ?? 'cash',
        );
  }
}

class _PaymentResult extends StatelessWidget {
  const _PaymentResult({
    required this.title,
    required this.detail,
    required this.onContinue,
  });

  final String title;
  final String detail;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                size: 56,
                color: AppColors.grabGreen,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(detail, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onContinue,
                child: const Text('Lanjut'),
              ),
            ],
          ),
        ),
      );
}
