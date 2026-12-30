import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/injection/injection.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/tagihan_detail_cubit.dart';
import '../data/i_tagihan_repository.dart';
import '../data/tagihan_model.dart';

class TagihanDetailPage extends StatelessWidget {
  const TagihanDetailPage({
    super.key,
    required this.tagihanId,
  });

  final String tagihanId;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (context) => TagihanDetailCubit(
          repository: getIt<ITagihanRepository>(),
        )..fetchTagihanDetail(int.parse(tagihanId)),
        child: const _TagihanDetailView(),
      );
}

class _TagihanDetailView extends StatefulWidget {
  const _TagihanDetailView();

  @override
  State<_TagihanDetailView> createState() => _TagihanDetailViewState();
}

class _TagihanDetailViewState extends State<_TagihanDetailView> {

  String _formatCurrency(double amount) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(amount);

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 1,
        child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        appBar: AppBar(
          title: const Text(
            'Detail Tagihan',
            style: TextStyle(
              color: AppColors.grabTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: AppColors.grabTextPrimary),
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(AppRoutes.tagihan),
          ),
        ),
        body: BlocBuilder<TagihanDetailCubit, TagihanDetailState>(
          builder: (context, state) {
            if (state is TagihanDetailLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.grabGreen),
              );
            }

            if (state is TagihanDetailFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 48, color: AppColors.grabTextHint),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style:
                          const TextStyle(color: AppColors.grabTextSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        final id = context.read<TagihanDetailCubit>().state
                                is TagihanDetailLoaded
                            ? (context.read<TagihanDetailCubit>().state
                                    as TagihanDetailLoaded)
                                .tagihan
                                .id
                            : null;
                        if (id != null) {
                          context
                              .read<TagihanDetailCubit>()
                              .fetchTagihanDetail(id);
                        }
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Coba Lagi'),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.grabGreen),
                    )
                  ],
                ),
              );
            }

            if (state is TagihanDetailLoaded) {
              final tagihan = state.tagihan;
              final taxpayerName = state.taxpayerName;
              final taxpayerNik = state.taxpayerNik;
              final isLunas = tagihan.status == TagihanStatus.paid;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Status Banner ──
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: isLunas
                            ? const Color(0xFFEDF5E8)
                            : const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isLunas
                              ? const Color(0xFFC8E6C9)
                              : const Color(0xFFFFE0B2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isLunas
                                ? Icons.check_circle_rounded
                                : Icons.schedule_rounded,
                            color: isLunas
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFF57C00),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Status Pembayaran',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isLunas
                                        ? const Color(0xFF2E7D32)
                                        : const Color(0xFFF57C00),
                                  ),
                                ),
                                Text(
                                  isLunas ? 'LUNAS' : 'BELUM LUNAS',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isLunas
                                        ? const Color(0xFF2E7D32)
                                        : const Color(0xFFF57C00),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Rincian Tagihan ──
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.grabDivider),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informasi Wajib Retribusi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.grabTextPrimary,
                            ),
                          ),
                          const Divider(
                              height: 24, color: AppColors.grabDivider),
                          _buildRow(
                            'Nama Wajib Retribusi',
                            taxpayerName ?? tagihan.namaPelanggan,
                          ),
                          if (taxpayerNik != null) ...[  
                            const SizedBox(height: 12),
                            _buildRow('NIK', taxpayerNik),
                          ],
                          const SizedBox(height: 12),
                          _buildRow('Alamat', tagihan.alamat),
                          const SizedBox(height: 12),
                          _buildRow('Nomor Tagihan', tagihan.billNo),
                          const SizedBox(height: 12),
                          _buildRow('Periode', tagihan.period),
                          const SizedBox(height: 12),
                          _buildRow('Tanggal Dibuat', tagihan.tanggalDibuat),
                          const Divider(
                              height: 32, color: AppColors.grabDivider),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Tagihan',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grabTextPrimary,
                                ),
                              ),
                              Text(
                                _formatCurrency(tagihan.jumlah),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.grabGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ── Metode Pembayaran ──
                    if (!isLunas && tagihan.status != TagihanStatus.voided) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.grabDivider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Metode Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.grabTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Pilih metode untuk langsung memproses pembayaran',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.grabTextSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildMethodTile(
                              icon: Icons.payments_rounded,
                              label: 'Tunai (Cash)',
                              subtitle: 'Konfirmasi penerimaan pembayaran tunai',
                              color: const Color(0xFF2E7D32),
                              onTap: () => context.go(
                                AppRoutes.pembayaranCash,
                                extra: TagihanPaymentArgs(
                                  tagihanId: tagihan.id,
                                  billNo: tagihan.billNo,
                                  period: tagihan.period,
                                  jumlah: tagihan.jumlah,
                                  taxpayerName: taxpayerName ?? tagihan.namaPelanggan,
                                  taxpayerNik: taxpayerNik ?? tagihan.taxpayerNik,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),);

  Widget _buildMethodTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.grabDivider, width: 1),
          color: Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grabTextPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.grabTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.grabTextHint, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.grabTextSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.grabTextPrimary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      );
}
