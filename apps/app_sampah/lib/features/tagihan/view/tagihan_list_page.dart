/// TAGIHAN LIST PAGE - Grab-inspired daftar tagihan
///
/// Design referensi: Grab - Taxi & Food Delivery
/// - AppBar dengan search bar terintegrasi dan tombol back ke Home
/// - Filter chips horizontal: Semua | Jatuh Tempo | Belum Lunas | Lunas
/// - Card list dengan status badge pill, avatar, dan swipe info
/// - FAB untuk tambah tagihan
/// - Bottom navigation bar

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/tagihan_cubit.dart';
import '../cubit/tagihan_state.dart';
import '../data/tagihan_model.dart';
import '../widgets/tagihan_card.dart';

class TagihanListPage extends StatefulWidget {
  const TagihanListPage({super.key});

  @override
  State<TagihanListPage> createState() => _TagihanListPageState();
}

class _TagihanListPageState extends State<TagihanListPage> {
  TagihanStatus? _selectedFilter;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Only fetch on first mount; pull-to-refresh handles subsequent reloads.
    // This prevents re-fetching (and hitting a stale/expired token) every time
    // the user navigates back from the detail page.
    final cubit = context.read<TagihanCubit>();
    if (cubit.state is TagihanInitial) {
      cubit.fetchTagihanList();
    }
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 1,
      child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        body: SafeArea(
          child: Column(
            children: [
              // ── Green Search Container (Selaras dengan Zona Tarif) ──
              Container(
                color: AppColors.grabGreen,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grabTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau alamat pelanggan...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.grabTextHint),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grabTextHint, size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    isDense: true,
                  ),
                ),
              ),

              // ── Filter Chips ──
              _FilterChips(
                selected: _selectedFilter,
                onSelected: (status) => setState(() => _selectedFilter = status),
              ),

              // ── List ──
              Expanded(
                child: BlocBuilder<TagihanCubit, TagihanState>(
                  builder: (context, state) {
                    if (state is TagihanLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.grabGreen),
                      );
                    }

                    if (state is TagihanFailure) {
                      return _buildError(state.message);
                    }

                    if (state is TagihanEmpty) {
                      return _buildEmpty();
                    }

                    if (state is TagihanLoaded) {
                      final filtered = _applyFilter(state.tagihanList);
                      if (filtered.isEmpty) return _buildEmpty();

                      return RefreshIndicator(
                        color: AppColors.grabGreen,
                        onRefresh: context.read<TagihanCubit>().refreshTagihan,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) => TagihanCard(
                            tagihan: filtered[index],
                            onBayarPressed: () {
                              context.go('/tagihan/${filtered[index].id}');
                            },
                            onDetailPressed: () {
                              context.go('/tagihan/${filtered[index].id}');
                            },
                          ),
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          backgroundColor: AppColors.grabGreen,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text(
            'Tambah',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700),
          ),
          elevation: 4,
        ),
      ),
    );
  }

  List<Tagihan> _applyFilter(List<Tagihan> data) {
    var result = data;
    if (_selectedFilter != null) {
      result = result.where((t) => t.status == _selectedFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) =>
              t.namaPelanggan.toLowerCase().contains(_searchQuery) ||
              t.alamat.toLowerCase().contains(_searchQuery))
          .toList();
    }
    return result;
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 52, color: AppColors.grabTextHint),
          const SizedBox(height: 12),
          Text(message,
              style:
                  const TextStyle(color: AppColors.grabTextSecondary)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: context.read<TagihanCubit>().refreshTagihan,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text(AppStrings.retryButton),
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.grabGreen),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.grabGreenLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.receipt_long_rounded,
                size: 40, color: AppColors.grabGreen),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada tagihan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Semua tagihan sudah terselesaikan',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.grabTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── App Bar ────────────────────────────────────────────────────────────────────

class _TagihanAppBar extends StatelessWidget {
  const _TagihanAppBar({required this.searchController});
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                AppStrings.taihanTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.grabTextPrimary,
                ),
              ),
              child: const Icon(Icons.receipt_long_rounded, size: 40, color: AppColors.grabGreen),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada tagihan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.grabTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter Chips ───────────────────────────────────────────────────────────────

class _FilterData {
  const _FilterData({required this.label, this.status});
  final String label;
  final TagihanStatus? status;
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});
  final TagihanStatus? selected;
  final ValueChanged<TagihanStatus?> onSelected;

  static const _filters = [
    _FilterData(label: 'Semua', status: null),
    _FilterData(label: 'Belum Lunas', status: TagihanStatus.unpaid),
    _FilterData(label: 'Lunas', status: TagihanStatus.paid),
    _FilterData(label: 'Void', status: TagihanStatus.voided),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          const Divider(height: 1, color: AppColors.grabDivider),
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = selected == filter.status;
                return GestureDetector(
                  onTap: () => onSelected(filter.status),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.grabGreen
                          : AppColors.grabSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.grabGreen
                            : AppColors.grabDivider,
                      ),
                    ),
                    child: Text(
                      filter.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected ? Colors.white : AppColors.grabTextSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.grabDivider),
        ],
      ),
    );
  }
}

// ─── Tagihan Card ─────────────────────────────────────────────────────────────

class _TagihanCard extends StatelessWidget {
  const _TagihanCard({required this.tagihan});
  final Tagihan tagihan;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###', 'id_ID');
    final dateFormatter = DateFormat('d MMM yyyy', 'id_ID');
    final statusColor = _statusColor(tagihan.status);
    final statusBg = statusColor.withValues(alpha: 0.12);

    return GestureDetector(
      onTap: () => context.go(
        '${AppRoutes.pembayaran}?tagihanId=${tagihan.id}&amount=${tagihan.jumlah}',
      ),
      child: Container(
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
        child: Row(
          children: [
            SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = selected == filter.status;
                  return GestureDetector(
                    onTap: () => onSelected(filter.status),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.grabGreen : AppColors.grabSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.grabGreen : AppColors.grabDivider,
                        ),
                      ),
                      child: Text(
                        filter.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.grabTextSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1, color: AppColors.grabDivider),
          ],
        ),
      );
}
