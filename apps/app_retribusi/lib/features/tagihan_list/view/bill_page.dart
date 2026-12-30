import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_ui/core_ui.dart';
import '../cubit/bill_cubit.dart';

class BillPage extends StatelessWidget {
  const BillPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tagihan'),
      ),
      body: BlocBuilder<BillCubit, BillState>(
        builder: (context, state) {
          if (state is BillLoading) {
            return const AppLoading(message: 'Loading tagihan...');
          } else if (state is BillLoaded) {
            return ListView.builder(
              itemCount: state.bills.length,
              itemBuilder: (context, index) {
                final bill = state.bills[index];
                return Card(
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    title: Text(
                      bill['type'] ?? 'Tagihan',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    subtitle: Text(
                      'Jatuh tempo: ${bill['dueDate'] ?? 'N/A'}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Rp ${bill['amount'] ?? 0}',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Text(
                          bill['status'] ?? 'pending',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        '/pembayaran',
                        arguments: {'billId': bill['id']},
                      );
                    },
                  ),
                );
              },
            );
          } else if (state is BillFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${state.message}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Coba Lagi',
                    onPressed: () {
                      context.read<BillCubit>().fetchBills();
                    },
                  ),
                ],
              ),
            );
          }
          return Center(
            child: AppButton(
              label: 'Load Tagihan',
              onPressed: () {
                context.read<BillCubit>().fetchBills();
              },
            ),
          );
        },
      ),
    );
  }
}
