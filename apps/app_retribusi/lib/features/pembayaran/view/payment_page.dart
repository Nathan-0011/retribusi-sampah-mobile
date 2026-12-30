import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_ui/core_ui.dart';
import '../cubit/payment_cubit.dart';

class PaymentPage extends StatefulWidget {
  final String billId;

  const PaymentPage({super.key, required this.billId});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late TextEditingController amountController;
  String? selectedMethod;

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
      ),
      body: BlocListener<PaymentCubit, PaymentState>(
        listener: (context, state) {
          if (state is PaymentSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Pembayaran berhasil!')),
            );
            Navigator.of(context).pop();
          } else if (state is PaymentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.message}')),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bill ID: ${widget.billId}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Jumlah Pembayaran (Rp)',
                controller: amountController,
              ),
              const SizedBox(height: 16),
              Text(
                'Metode Pembayaran',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              BlocBuilder<PaymentCubit, PaymentState>(
                builder: (context, state) {
                  if (state is PaymentMethodsLoaded) {
                    return DropdownButton<String>(
                      isExpanded: true,
                      hint: const Text('Pilih metode'),
                      value: selectedMethod,
                      items: state.methods
                          .map((method) => DropdownMenuItem(
                                value: method['id'] as String,
                                child: Text(method['name'] ?? 'Unknown'),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedMethod = value);
                      },
                    );
                  }
                  return const Text('Loading metode pembayaran...');
                },
              ),
              const SizedBox(height: 32),
              BlocBuilder<PaymentCubit, PaymentState>(
                builder: (context, state) {
                  return AppButton(
                    label: state is PaymentLoading ? 'Processing...' : 'Bayar',
                    onPressed: state is PaymentLoading
                        ? null
                        : () {
                            if (selectedMethod == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Pilih metode pembayaran'),
                                ),
                              );
                              return;
                            }
                            context.read<PaymentCubit>().submitPayment(
                                  billId: widget.billId,
                                  amount: double.parse(
                                    amountController.text.isEmpty
                                        ? '0'
                                        : amountController.text,
                                  ),
                                  paymentMethod: selectedMethod!,
                                );
                          },
                    isLoading: state is PaymentLoading,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
