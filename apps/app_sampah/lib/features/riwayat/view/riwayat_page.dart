/// RIWAYAT PAGE - Riwayat Aktivitas & Pembayaran Masyarakat
///
/// Menampilkan:
/// - Tab 1: Riwayat Pembayaran (Siapa yang bayar, lokasi, nominal)
/// - Tab 2: Riwayat Komplain (Status penanganan keluhan)

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_shell.dart';
import '../../tagihan/tagihan.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 3,
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: AppColors.grabSurface,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.grabTextPrimary,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 1,
              shadowColor: AppColors.grabDivider,
              title: const Text(
                'Riwayat Aktivitas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.grabTextPrimary,
                ),
              ),
              bottom: const TabBar(
                indicatorColor: AppColors.grabGreen,
                labelColor: AppColors.grabGreen,
                unselectedLabelColor: AppColors.grabTextHint,
                labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: [
                  Tab(icon: Icon(Icons.payments_rounded, size: 20), text: 'Pembayaran'),
                  Tab(icon: Icon(Icons.warning_rounded, size: 20), text: 'Komplain'),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                _RiwayatPembayaranList(),
                _RiwayatKomplainList(),
              ],
            ),
          ),
        ),
      );
}

// ─── Riwayat Pembayaran ────────────────────────────────────────────────────────

class _RiwayatPembayaranList extends StatefulWidget {
  const _RiwayatPembayaranList();

  @override
  State<_RiwayatPembayaranList> createState() => _RiwayatPembayaranListState();
}

class _RiwayatPembayaranListState extends State<_RiwayatPembayaranList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TagihanCubit>().loadPaidTagihan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###', 'id_ID');

    return BlocBuilder<TagihanCubit, TagihanState>(
      builder: (context, state) {
        if (state is TagihanLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.grabGreen),
          );
        }

        if (state is TagihanFailure) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 54, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  state.message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grabTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<TagihanCubit>().loadPaidTagihan(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.grabGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final paidList = (state is TagihanLoaded)
            ? state.tagihanList.where((t) => t.status == TagihanStatus.paid).toList()
            : <Tagihan>[];

        if (paidList.isEmpty && state is TagihanLoaded) {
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
                  child: const Icon(Icons.history_rounded, size: 40, color: AppColors.grabGreen),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Belum Ada Riwayat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grabTextPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Riwayat pembayaran akan muncul di sini',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.grabTextSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.grabGreen,
          onRefresh: context.read<TagihanCubit>().loadPaidTagihan,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: paidList.length,
            itemBuilder: (context, index) {
              final tagihan = paidList[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.grabDivider),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Payer Avatar
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          tagihan.namaPelanggan.isNotEmpty ? tagihan.namaPelanggan[0] : '?',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.grabTextHint,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tagihan.namaPelanggan,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.grabTextPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tagihan.alamat,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grabTextSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Periode: ${tagihan.period}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.grabTextHint,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Amount & Lunas Badge
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Rp ${formatter.format(tagihan.jumlah)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppColors.grabGreen,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Lunas',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ─── Riwayat Komplain ─────────────────────────────────────────────────────────

class _RiwayatKomplainList extends StatelessWidget {
  const _RiwayatKomplainList();

  final _sampleComplaints = const [
    (
      title: 'Sampah Berserakan',
      location: 'Pasar Tradisional Tarutung',
      status: 'Selesai',
      statusColor: Color(0xFF00B14F),
      date: '2026-04-24 14:00',
    ),
    (
      title: 'Tong Sampah Penuh',
      location: 'Jl. Diponegoro No. 10',
      status: 'Diproses',
      statusColor: Color(0xFFFF8C00),
      date: '2026-04-21 09:30',
    ),
  ];

  @override
  Widget build(BuildContext context) => ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _sampleComplaints.length,
      itemBuilder: (context, index) {
        final item = _sampleComplaints[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grabDivider),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.warning_rounded, color: item.statusColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.grabTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grabTextHint,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: item.statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('d MMM', 'id_ID').format(DateTime.parse(item.date)),
                    style: const TextStyle(fontSize: 11, color: AppColors.grabTextHint),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
}
