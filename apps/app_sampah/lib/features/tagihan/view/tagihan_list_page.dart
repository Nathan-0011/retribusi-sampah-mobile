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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final cubit = context.read<TagihanCubit>();
    if (cubit.state is TagihanInitial) cubit.fetchTagihanList();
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
  Widget build(BuildContext context) => AppShell(
        currentIndex: 1,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau alamat pelanggan...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                _FilterChips(
                  selected: _selectedFilter,
                  onSelected: (status) =>
                      setState(() => _selectedFilter = status),
                ),
                Expanded(
                  child: BlocBuilder<TagihanCubit, TagihanState>(
                    builder: (context, state) {
                      if (state is TagihanLoading || state is TagihanInitial) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.grabGreen,
                          ),
                        );
                      }
                      if (state is TagihanFailure) {
                        return _MessageView(
                          message: state.message,
                          onRetry: context.read<TagihanCubit>().refreshTagihan,
                        );
                      }
                      if (state is TagihanEmpty) {
                        return const _MessageView(
                          message: 'Tidak ada tagihan saat ini.',
                        );
                      }
                      if (state is! TagihanLoaded) {
                        return const SizedBox.shrink();
                      }

                      final items = _filteredItems(state.tagihanList);
                      if (items.isEmpty) {
                        return const _MessageView(
                          message: 'Tagihan tidak ditemukan.',
                        );
                      }
                      return RefreshIndicator(
                        color: AppColors.grabGreen,
                        onRefresh: context.read<TagihanCubit>().refreshTagihan,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final tagihan = items[index];
                            return TagihanCard(
                              tagihan: tagihan,
                              onBayarPressed: () => context.go(
                                '${AppRoutes.tagihan}/${tagihan.id}',
                              ),
                              onDetailPressed: () => context.go(
                                '${AppRoutes.tagihan}/${tagihan.id}',
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  List<Tagihan> _filteredItems(List<Tagihan> tagihan) {
    return tagihan.where((item) {
      final matchesStatus =
          _selectedFilter == null || item.status == _selectedFilter;
      final matchesQuery = item.namaPelanggan.toLowerCase().contains(
                _searchQuery,
              ) ||
          item.alamat.toLowerCase().contains(_searchQuery);
      return matchesStatus && matchesQuery;
    }).toList();
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final TagihanStatus? selected;
  final ValueChanged<TagihanStatus?> onSelected;

  static const _filters = <({String label, TagihanStatus? status})>[
    (label: 'Semua', status: null),
    (label: 'Belum lunas', status: TagihanStatus.unpaid),
    (label: 'Lunas', status: TagihanStatus.paid),
    (label: 'Void', status: TagihanStatus.voided),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 52,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          children: _filters.map((filter) {
            final isSelected = selected == filter.status;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filter.label),
                selected: isSelected,
                onSelected: (_) => onSelected(filter.status),
              ),
            );
          }).toList(),
        ),
      );
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.grabGreen,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text(AppStrings.retryButton),
                ),
              ],
            ],
          ),
        ),
      );
}
