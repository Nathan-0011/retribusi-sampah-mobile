import 'dart:math';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/zona_tarif_cubit.dart';
import '../cubit/zona_tarif_state.dart';
import '../data/zona_tarif_model.dart';
import '../widgets/zona_tarif_card.dart';
import '../widgets/zona_tarif_search.dart';
import '../widgets/zona_tarif_summary.dart';

class ZonaTarifPage extends StatefulWidget {
  const ZonaTarifPage({super.key});

  @override
  State<ZonaTarifPage> createState() => _ZonaTarifPageState();
}

class _ZonaTarifPageState extends State<ZonaTarifPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<ZonaTarifCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grabSurface,
      appBar: AppBar(
        backgroundColor: AppColors.grabGreen,
        foregroundColor: Colors.white,
        title: const Text(
          'Zona Tarif Sampah',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        elevation: 0,
        centerTitle: false,
      ),
      body: BlocBuilder<ZonaTarifCubit, ZonaTarifState>(
        builder: (context, state) {
          if (state is ZonaTarifLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.grabGreen),
            );
          }

          if (state is ZonaTarifFailure) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context.read<ZonaTarifCubit>().load(),
            );
          }

          if (state is ZonaTarifLoaded) {
            if (state.zonaList.isEmpty) {
              return const _EmptyView();
            }
            return _ZonaList(zonaList: state.zonaList);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

  List<ZonaTarif> _getFilteredList(List<ZonaTarif> allItems) => allItems.where((item) {
      var matchCategory = true;
      if (_selectedCategory != 'Semua') {
        final code = item.code.toUpperCase();
        if (_selectedCategory == 'Rumah Tangga') {
          matchCategory = code.startsWith('RT');
        } else if (_selectedCategory == 'Usaha') {
          matchCategory = code.startsWith('U');
        } else if (_selectedCategory == 'Institusi') {
          matchCategory = code.startsWith('I') || code.startsWith('K');
        }
      }

      final matchSearch = item.namaZona.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.code.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchCategory && matchSearch;
    }).toList();

  @override
  Widget build(BuildContext context) => AppShell(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: AppColors.grabGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
            onPressed: () => context.go(AppRoutes.home),
          ),
          titleSpacing: 0,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zona Tarif Sampah',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
              ),
              Text(
                'Kategori & besaran retribusi pelayanan',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white),
              ),
            ],
          ),
        ),
        body: BlocBuilder<ZonaTarifCubit, ZonaTarifState>(
          builder: (context, state) {
            if (state is ZonaTarifLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.grabGreen),
              );
            }

            if (state is ZonaTarifFailure) {
              return _buildErrorState(state.message);
            }

            if (state is ZonaTarifLoaded) {
              final filteredItems = _getFilteredList(state.zonaList);
              
              final totalZona = state.zonaList.length;
              final minTarif = state.zonaList.isEmpty 
                  ? 0.0 
                  : state.zonaList.map((e) => e.tarifPerBulan).reduce(min);
              final maxTarif = state.zonaList.isEmpty 
                  ? 0.0 
                  : state.zonaList.map((e) => e.tarifPerBulan).reduce(max);

              return RefreshIndicator(
                onRefresh: () async => context.read<ZonaTarifCubit>().load(),
                color: AppColors.grabGreen,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Container(
                        color: AppColors.grabGreen,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: ZonaTarifSearch(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _searchQuery = val),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                        child: ZonaTarifSummary(
                          totalZona: totalZona,
                          minTarif: minTarif,
                          maxTarif: maxTarif,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Row(
                          children: ['Semua', 'Rumah Tangga', 'Usaha', 'Institusi'].map((cat) {
                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: isSelected,
                                onSelected: (val) => setState(() => _selectedCategory = cat),
                                backgroundColor: Colors.white,
                                selectedColor: AppColors.grabGreen,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? Colors.white : AppColors.grabTextSecondary,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: isSelected ? AppColors.grabGreen : AppColors.grabDivider,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    if (filteredItems.isEmpty)
                      const SliverFillRemaining(
                        child: _EmptyState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = filteredItems[index];
                              return ZonaTarifCard(
                                zona: item,
                                onTap: () => _showDetailModal(context, item),
                              );
                            },
                            childCount: filteredItems.length,
                          ),
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );

  void _showDetailModal(BuildContext context, ZonaTarif zona) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: zonaList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final zona = zonaList[index];
        return _ZonaTarifCard(zona: zona, formatter: formatter);
      },
    );
  }
}

// ─── Card ────────────────────────────────────────────────────────────────────

class _ZonaTarifCard extends StatelessWidget {
  const _ZonaTarifCard({required this.zona, required this.formatter});

  final ZonaTarif zona;
  final NumberFormat formatter;

  Color get _bgColor => Color.lerp(zona.color, Colors.white, 0.85) ?? const Color(0xFFE8F8EE);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabDivider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.grabDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Detail Zona Tarif',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.grabTextPrimary),
            ),
            const SizedBox(height: 24),
            _buildDetailField('Kode Zona', zona.code, isBold: true),
            _buildDetailField('Nama Zona', zona.namaZona),
            _buildDetailField('Tarif Retribusi', formatter.format(zona.tarifPerBulan), isPrice: true),
            _buildDetailField('Status Layanan', zona.isActive ? 'Aktif' : 'Nonaktif', isStatus: true, isActive: zona.isActive),
            _buildDetailField('Keterangan', zona.keterangan.isEmpty ? '-' : zona.keterangan),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.grabGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

  Widget _buildDetailField(String label, String value, {bool isBold = false, bool isPrice = false, bool isStatus = false, bool isActive = true}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grabTextHint, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: isStatus
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        value,
                        style: TextStyle(
                          color: isActive ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: (isBold || isPrice) ? FontWeight.w800 : FontWeight.w600,
                      color: isPrice ? AppColors.grabGreen : AppColors.grabTextPrimary,
                    ),
                  ),
          ),
        ],
      ),
    );

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppColors.grabTextSecondary)),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => context.read<ZonaTarifCubit>().load(), child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.grabTextHint),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grabTextSecondary),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: AppColors.grabGreen),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
