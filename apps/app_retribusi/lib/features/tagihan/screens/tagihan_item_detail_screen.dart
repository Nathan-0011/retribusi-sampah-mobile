import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../../../router/app_router.dart';

/// Halaman detail tagihan dari backend (TagihanItem).
/// Muncul ketika user mengetuk tagihan di Dashboard atau dashboard Sewa Aset.
/// Tombol "Bayar Sekarang" navigasi ke /bayar/metode.
class TagihanItemDetailScreen extends StatelessWidget {
  const TagihanItemDetailScreen({super.key, required this.tagihan});

  final TagihanItem tagihan;

  @override
  Widget build(BuildContext context) {
    final isPaid = tagihan.isPaid;
    final isOverdue = tagihan.isOverdue;

    final statusLabel = isPaid
        ? 'LUNAS'
        : isOverdue
            ? 'JATUH TEMPO'
            : 'BELUM LUNAS';
    final statusColor = isPaid
        ? RetribusiColors.lunas
        : isOverdue
            ? RetribusiColors.jatuhTempo
            : RetribusiColors.belumLunas;

    final categoryLabel = switch (tagihan.category) {
      'PASAR' => 'Retribusi Pasar',
      'ASET' => 'Sewa Aset',
      'SAMPAH' => 'Retribusi Sampah',
      _ => 'Lainnya',
    };

    // Format due date panjang: "15 April 2026"
    final d = tagihan.dueDate;
    final bulan = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ][d.month];
    final dueDateFull = '${d.day} $bulan ${d.year}';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            // ── App Bar ────────────────────────────────────────────────────
            SliverAppBar(
              pinned: true,
              expandedHeight: 180,
              backgroundColor: RetribusiColors.primary,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: RetribusiColors.heroGradient,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(20, kToolbarHeight + 12, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              categoryLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tagihan.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tagihan.description,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              title: const Text(
                'Detail Tagihan',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ── Nominal hero card ───────────────────────────────
                    GradientCard(
                      gradient: isOverdue
                          ? LinearGradient(
                              colors: [
                                RetribusiColors.jatuhTempo,
                                RetribusiColors.jatuhTempo.withAlpha(180),
                              ],
                            )
                          : RetribusiColors.heroGradient,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Tagihan',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tagihan.formattedAmount,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(label: statusLabel, color: Colors.white),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Info tagihan ────────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Informasi Tagihan',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(label: 'No. Tagihan', value: '#${tagihan.id}'),
                          const Divider(),
                          _InfoRow(label: 'Kategori', value: categoryLabel),
                          const Divider(),
                          _InfoRow(
                              label: 'Keterangan', value: tagihan.description),
                          const Divider(),
                          _InfoRow(
                            label: 'Jatuh Tempo',
                            value: dueDateFull,
                            valueColor: isOverdue
                                ? RetribusiColors.jatuhTempo
                                : null,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Status',
                            value: statusLabel,
                            valueColor: statusColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Rincian biaya ───────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rincian Biaya',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                              label: 'Pokok Retribusi',
                              value: tagihan.formattedAmount),
                          const Divider(),
                          const _InfoRow(label: 'Denda', value: 'Rp 0'),
                          const Divider(),
                          _InfoRow(
                            label: 'Total Bayar',
                            value: tagihan.formattedAmount,
                            isBold: true,
                            valueColor: RetribusiColors.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),

        // ── Bottom CTA ──────────────────────────────────────────────────
        bottomNavigationBar: !isPaid
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: RetribusiColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: RetribusiColors.primary.withAlpha(80),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRouter.bayarMetode,
                          arguments: tagihan,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.payment_rounded,
                                color: Colors.white, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Bayar Sekarang',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? RetribusiColors.textPrimary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
