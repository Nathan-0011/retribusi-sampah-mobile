/// LANGGANAN LIST PAGE - Data real dari backend via LanggananCubit

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/injection/injection.dart';
import '../cubit/langganan_cubit.dart';
import '../cubit/langganan_state.dart';
import '../data/langganan_model.dart';
import '../data/langganan_repository.dart';
class LanggananListPage extends StatelessWidget {
  const LanggananListPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => LanggananCubit(
          repository: LanggananRepository(dio: getIt()),
        )..fetchLanggananList(),
        child: const _LanggananListView(),
      );
}

class _LanggananListView extends StatefulWidget {
  const _LanggananListView();

  @override
  State<_LanggananListView> createState() => _LanggananListViewState();
}

class _LanggananListViewState extends State<_LanggananListView> {
  LanggananStatus? _selectedStatus;

  final _statusFilters = <({String label, LanggananStatus? value})>[
    (label: 'Semua', value: null),
    (label: 'Aktif', value: LanggananStatus.active),
    (label: 'Menunggu', value: LanggananStatus.submitted),
    (label: 'Ditangguhkan', value: LanggananStatus.suspended),
    (label: 'Ditutup', value: LanggananStatus.closed),
  ];

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: -1,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => context.go(AppRoutes.home),
            ),
            title: const Text(
              'Langganan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.grabTextPrimary,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => context.read<LanggananCubit>().refresh(),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.grabDivider),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final result = await context.push(AppRoutes.langgananTambah);
              if (result == true && context.mounted) {
                context.read<LanggananCubit>().refresh();
              }
            },
            backgroundColor: AppColors.grabGreen,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tambah',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: RefreshIndicator(
            color: AppColors.grabGreen,
            onRefresh: () => context.read<LanggananCubit>().refresh(),
            child: BlocBuilder<LanggananCubit, LanggananState>(              builder: (context, state) {
                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Filter chips
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _statusFilters.map((f) {
                                  final isActive = _selectedStatus == f.value;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(f.label),
                                      selected: isActive,
                                      onSelected: (_) {
                                        setState(() => _selectedStatus = f.value);
                                        context.read<LanggananCubit>().filterByStatus(f.value);
                                      },
                                      selectedColor: AppColors.grabGreen.withOpacity(0.15),
                                      checkmarkColor: AppColors.grabGreen,
                                      labelStyle: TextStyle(
                                        color: isActive ? AppColors.grabGreen : AppColors.grabTextSecondary,
                                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                        fontSize: 13,
                                      ),
                                      side: BorderSide(
                                        color: isActive ? AppColors.grabGreen : AppColors.grabDivider,
                                      ),
                                      backgroundColor: Colors.white,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (state is LanggananLoaded) ...[
                              _SummaryCard(total: state.total, items: state.items),
                              const SizedBox(height: 20),
                              Text(
                                'Daftar Langganan (${state.total})',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.grabTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ),
                    ),

                    if (state is LanggananLoading)
                      const SliverFillRemaining(
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.grabGreen),
                        ),
                      ),

                    if (state is LanggananFailure)
                      SliverFillRemaining(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.error_outline_rounded, size: 64, color: Colors.red),
                                const SizedBox(height: 16),
                                Text(
                                  state.message,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.grabTextSecondary),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () => context.read<LanggananCubit>().fetchLanggananList(),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Coba Lagi'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.grabGreen,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    if (state is LanggananEmpty)
                      const SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox_rounded, size: 64, color: AppColors.grabTextHint),
                              SizedBox(height: 16),
                              Text(
                                'Tidak ada langganan',
                                style: TextStyle(color: AppColors.grabTextSecondary, fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),

                    if (state is LanggananLoaded)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = state.items[index];
                              return _LanggananCard(
                                item: item,
                                onTap: () => context.pushNamed(
                                  'langganan-detail',
                                  pathParameters: {'id': item.id.toString()},
                                  extra: item,
                                ),
                              );
                            },
                            childCount: state.items.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total, required this.items});

  final int total;
  final List<LanggananModel> items;

  @override
  Widget build(BuildContext context) {
    final activeCount = items.where((i) => i.status == LanggananStatus.active).length;
    final inactiveCount = items.where((i) =>
        i.status == LanggananStatus.suspended || i.status == LanggananStatus.closed).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.grabGreen, Color(0xFF00913F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _SummaryItem(label: 'Total', value: total.toString()),
          Container(width: 1, height: 32, color: Colors.white24),
          _SummaryItem(label: 'Aktif', value: activeCount.toString()),
          Container(width: 1, height: 32, color: Colors.white24),
          _SummaryItem(label: 'Tidak Aktif', value: inactiveCount.toString()),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
      );
}

class _LanggananCard extends StatelessWidget {
  const _LanggananCard({required this.item, required this.onTap});

  final LanggananModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = item.status;
    final statusColor = Color(status.colorValue);
    final currencyFmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.grabDivider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // No. Langganan + status
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.subscriptionNo,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.grabTextPrimary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    status.label,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // NIK + Nama Wajib Retribusi
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppColors.grabTextHint),
                const SizedBox(width: 4),
                Expanded(
                  child: item.taxpayerName != null
                      ? Text(
                          item.taxpayerName!,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.grabTextPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Container(
                          height: 13,
                          width: 120,
                          decoration: BoxDecoration(
                            color: AppColors.grabDivider,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.badge_outlined, size: 16, color: AppColors.grabTextHint),
                const SizedBox(width: 4),
                item.taxpayerNik != null
                    ? Text(
                        'NIK: ${item.taxpayerNik}',
                        style: const TextStyle(fontSize: 12, color: AppColors.grabTextSecondary),
                      )
                    : Container(
                        height: 11,
                        width: 160,
                        decoration: BoxDecoration(
                          color: AppColors.grabDivider,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 8),

            // Alamat
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: AppColors.grabTextHint),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.address,
                    style: const TextStyle(fontSize: 13, color: AppColors.grabTextSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Tarif zone + amount
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.grabSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.tariffCode,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.grabTextSecondary),
                  ),
                ),
                const Spacer(),
                Text(
                  '${currencyFmt.format(item.tariffAmount)}/bln',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.grabTextPrimary),
                ),
              ],
            ),

            // Unpaid bills warning
            if (item.unpaidBillsCount > 0) ...[
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${item.unpaidBillsCount} tagihan belum dibayar • ${currencyFmt.format(item.unpaidAmount)}',
                      style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
