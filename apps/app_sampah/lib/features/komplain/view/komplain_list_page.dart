/// KOMPLAIN LIST PAGE - Daftar komplain untuk petugas dengan header hijau premium
///
/// Menampilkan list komplain dengan:
/// - AppBar hijau solid terintegrasi tombol back ke Home (Selaras)
/// - Search bar terintegrasi di bawah app bar dengan warna background hijau
/// - Filter: Semua, Baru, Diproses, Selesai
/// - Card komplain dengan status color

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/komplain_cubit.dart';
import '../cubit/komplain_state.dart';
import '../data/komplain_model.dart';
import '../widgets/komplain_card.dart';

class KomplainListPage extends StatefulWidget {
  const KomplainListPage({super.key});

  @override
  State<KomplainListPage> createState() => _KomplainListPageState();
}

class _KomplainListPageState extends State<KomplainListPage> {
  final _searchController = TextEditingController();
  KomplainStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    context.read<KomplainCubit>().fetchKomplainList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 3,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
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
                  'Komplain Masuk',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
                ),
                Text(
                  'Pantau dan proses keluhan warga',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              // ── Green Search Container (Selaras dengan Zona Tarif & Tagihan) ──
              Container(
                color: AppColors.grabGreen,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    context.read<KomplainCubit>().searchKomplain(value);
                  },
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grabTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, alamat, atau nomor...',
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
              _buildFilterChips(context),

              // ── List Komplain ──
              Expanded(
                child: BlocBuilder<KomplainCubit, KomplainState>(
                  builder: (context, state) {
                    if (state is KomplainListLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.grabGreen),
                      );
                    }

                    if (state is KomplainListFailure) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(state.message),
                          ],
                        ),
                      );
                    }

                    if (state is KomplainListEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 64, color: AppColors.grabTextHint),
                            SizedBox(height: 16),
                            Text(
                              'Tidak ada komplain',
                              style: TextStyle(fontSize: 16, color: AppColors.grabTextHint),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is KomplainListLoaded) {
                      return RefreshIndicator(
                        color: AppColors.grabGreen,
                        onRefresh: () async {
                          context.read<KomplainCubit>().fetchKomplainList();
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                          itemCount: state.komplainList.length + 1,
                          itemBuilder: (context, index) {
                            if (index == state.komplainList.length) {
                              // Pagination button at the bottom
                              if (state.currentPage * 10 < state.total) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        context.read<KomplainCubit>().loadNextPage();
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.grabGreen,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text(
                                        'Muat Lebih Banyak',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            }

                            final komplain = state.komplainList[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () => context
                                    .push('/komplain/${komplain.id}')
                                    .then((_) {
                                  if (context.mounted) {
                                    context
                                        .read<KomplainCubit>()
                                        .fetchKomplainList();
                                  }
                                }),
                                child: KomplainCard(komplain: komplain),
                              ),
                            );
                          },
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
      );

  Widget _buildFilterChips(BuildContext context) => Container(
        color: Colors.white,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                scrollDirection: Axis.horizontal,
                children: [
                  _buildFilterChip(
                    label: 'Semua',
                    isSelected: _selectedStatus == null,
                    onTap: () {
                      setState(() => _selectedStatus = null);
                      context.read<KomplainCubit>().filterByStatus(null);
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Perlu Dikerjakan',
                    isSelected: _selectedStatus == KomplainStatus.baru,
                    onTap: () {
                      setState(() => _selectedStatus = KomplainStatus.baru);
                      context.read<KomplainCubit>().filterByStatus(KomplainStatus.baru);
                    },
                    color: const Color(0xFF2196F3),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Sedang Dikerjakan',
                    isSelected: _selectedStatus == KomplainStatus.diproses,
                    onTap: () {
                      setState(() => _selectedStatus = KomplainStatus.diproses);
                      context.read<KomplainCubit>().filterByStatus(KomplainStatus.diproses);
                    },
                    color: const Color(0xFFFFA500),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Selesai',
                    isSelected: _selectedStatus == KomplainStatus.selesai,
                    onTap: () {
                      setState(() => _selectedStatus = KomplainStatus.selesai);
                      context.read<KomplainCubit>().filterByStatus(KomplainStatus.selesai);
                    },
                    color: AppColors.grabGreen,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.grabDivider),
          ],
        ),
      );

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? (color ?? AppColors.grabGreen) : AppColors.grabSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? (color ?? AppColors.grabGreen) : AppColors.grabDivider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.grabTextSecondary,
            ),
          ),
        ),
      );
}
