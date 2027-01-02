import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_shell.dart';
import 'cubit/home_cubit.dart';
import 'cubit/home_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadDashboard('Petugas');
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading || state is HomeInitial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.grabGreen),
              );
            }
            if (state is HomeFailure) {
              return _ErrorView(message: state.message);
            }
            if (state is! HomeLoaded) return const SizedBox.shrink();

            return RefreshIndicator(
              color: AppColors.grabGreen,
              onRefresh: context.read<HomeCubit>().refresh,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _WelcomeHeader(userName: state.userName),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Tagihan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.grabTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _SummaryCard(
                              label: 'Total',
                              value: state.totalTagihan,
                              icon: Icons.receipt_long_rounded,
                            ),
                            const SizedBox(width: 8),
                            _SummaryCard(
                              label: 'Belum bayar',
                              value: state.tagihanJatuhTempo,
                              icon: Icons.schedule_rounded,
                            ),
                            const SizedBox(width: 8),
                            _SummaryCard(
                              label: 'Lunas',
                              value: state.totalSudahTerbayar,
                              icon: Icons.check_circle_outline_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Layanan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.grabTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _ActionTile(
                              label: 'Tagihan',
                              icon: Icons.receipt_long_rounded,
                              route: AppRoutes.tagihan,
                            ),
                            _ActionTile(
                              label: 'Pembayaran',
                              icon: Icons.payments_rounded,
                              route: AppRoutes.pembayaran,
                            ),
                            _ActionTile(
                              label: 'Scan QR',
                              icon: Icons.qr_code_scanner_rounded,
                              route: AppRoutes.scan,
                            ),
                            _ActionTile(
                              label: 'Zona Tarif',
                              icon: Icons.map_outlined,
                              route: AppRoutes.zonaTarif,
                            ),
                            _ActionTile(
                              label: 'Komplain',
                              icon: Icons.report_problem_outlined,
                              route: AppRoutes.komplain,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Aktivitas Terbaru',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.grabTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (state.activities.isEmpty)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('Belum ada aktivitas terbaru'),
                            ),
                          )
                        else
                          ...state.activities.map(
                            (activity) => Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: activity.bgColor,
                                  child: Icon(
                                    activity.icon,
                                    color: activity.color,
                                  ),
                                ),
                                title: Text(activity.title),
                                subtitle: Text(
                                  '${activity.subtitle} • ${activity.time}',
                                ),
                                trailing: activity.amount.isEmpty
                                    ? null
                                    : Text(
                                        activity.amount,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.of(context).padding.top + 24,
          20,
          28,
        ),
        decoration: const BoxDecoration(
          color: AppColors.grabGreen,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selamat bertugas,',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              userName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              children: [
                Icon(icon, color: AppColors.grabGreen),
                const SizedBox(height: 8),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 100,
        child: InkWell(
          onTap: () => context.go(route),
          borderRadius: BorderRadius.circular(12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Column(
                children: [
                  Icon(icon, color: AppColors.grabGreen),
                  const SizedBox(height: 8),
                  Text(label, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    context.read<HomeCubit>().loadDashboard('Petugas'),
                icon: const Icon(Icons.refresh),
                label: const Text(AppStrings.retryButton),
              ),
            ],
          ),
        ),
      );
}
