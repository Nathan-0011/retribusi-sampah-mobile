import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import 'tagihan_list_screen.dart';

/// Halaman detail satu tagihan — rincian lengkap + tombol bayar besar
class TagihanDetailScreen extends StatelessWidget {
  const TagihanDetailScreen({super.key, required this.tagihan});

  final TagihanData tagihan;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = switch (tagihan.status) {
      TagihanStatus.lunas => ('LUNAS', RetribusiColors.lunas),
      TagihanStatus.belumLunas => ('BELUM LUNAS', RetribusiColors.belumLunas),
      TagihanStatus.jatuhTempo => ('JATUH TEMPO', RetribusiColors.jatuhTempo),
    };

    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: CustomScrollView(
        slivers: [
          // ── App bar ───────────────────────────────────────────────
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
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tagihan.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No. ${tagihan.id}',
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
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // ── Nominal hero card ─────────────────────────────
                  GradientCard(
                    gradient: statusColor == RetribusiColors.jatuhTempo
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
                                tagihan.nominal,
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

                  // ── Info card ─────────────────────────────────────
                  SurfaceCard(
                    margin: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi Tagihan',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow(label: 'No. Tagihan', value: tagihan.id),
                        const Divider(),
                        _InfoRow(label: 'Kategori', value: tagihan.kategori),
                        const Divider(),
                        _InfoRow(label: 'Objek Retribusi', value: tagihan.subtitle),
                        const Divider(),
                        _InfoRow(label: 'Periode', value: tagihan.periode),
                        if (tagihan.dueDate != null) ...[
                          const Divider(),
                          _InfoRow(
                            label: 'Jatuh Tempo',
                            value: tagihan.dueDate!,
                            valueColor: tagihan.status == TagihanStatus.jatuhTempo
                                ? RetribusiColors.jatuhTempo
                                : null,
                          ),
                        ],
                        const Divider(),
                        _InfoRow(label: 'Status', value: statusLabel,
                            valueColor: statusColor),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Rincian biaya ─────────────────────────────────
                  SurfaceCard(
                    margin: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rincian Biaya',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow(label: 'Pokok Retribusi', value: tagihan.nominal),
                        const Divider(),
                        _InfoRow(label: 'Denda (0%)', value: 'Rp 0'),
                        const Divider(),
                        _InfoRow(
                          label: 'Total Bayar',
                          value: tagihan.nominal,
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
      // ── Bottom CTA ─────────────────────────────────────────────────
      bottomNavigationBar: tagihan.status != TagihanStatus.lunas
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
                      onTap: () {},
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
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                  color: valueColor ?? RetribusiColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}
