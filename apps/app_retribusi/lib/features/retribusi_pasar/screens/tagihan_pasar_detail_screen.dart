import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/pasar_bill_model.dart';
import '../../../router/app_router.dart';

/// Detail tagihan retribusi pasar.
/// Route: /retribusi-pasar/tagihan/detail
/// Arguments: PasarBillModel
class TagihanPasarDetailScreen extends StatelessWidget {
  const TagihanPasarDetailScreen({super.key, required this.bill});

  final PasarBillModel bill;

  static const _accent = RetribusiColors.categoryPasar;
  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFCC0020), Color(0xFFE5001A), Color(0xFFFF4444)],
  );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ── Nominal hero ────────────────────────────────────
                    GradientCard(
                      gradient: bill.isOverdue
                          ? LinearGradient(
                              colors: [
                                bill.statusColor,
                                bill.statusColor.withAlpha(180),
                              ],
                            )
                          : _gradient,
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
                                  bill.formattedAmount,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${bill.stallTypeLabel} · ${bill.marketName}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(
                            label: bill.statusLabel,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Informasi Tagihan ────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CardHeader(
                            title: 'Informasi Tagihan',
                            icon: Icons.receipt_long_rounded,
                            accent: _accent,
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            label: 'No. Tagihan',
                            value: bill.billId,
                          ),
                          const Divider(),
                          _InfoRow(label: 'No. SIP', value: bill.sipNumber),
                          const Divider(),
                          _InfoRow(
                            label: 'Periode',
                            value: bill.periodFormatted,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Jatuh Tempo',
                            value: bill.dueDateLabel,
                            valueColor: bill.isOverdue
                                ? const Color(0xFFDC2626)
                                : null,
                            isBold: bill.isOverdue,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Status',
                            value: bill.statusLabel,
                            valueColor: bill.statusColor,
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Informasi Lapak ──────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CardHeader(
                            title: 'Informasi Lapak',
                            icon: Icons.storefront_rounded,
                            accent: _accent,
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            label: 'Nama Lapak',
                            value: bill.stallName,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Jenis Lapak',
                            value: bill.stallTypeLabel,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Kelompok',
                            value: bill.groupLabel,
                          ),
                          const Divider(),
                          _InfoRow(label: 'Pasar', value: bill.marketName),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Rincian Biaya ────────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CardHeader(
                            title: 'Rincian Biaya',
                            icon: Icons.calculate_rounded,
                            accent: _accent,
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            label: 'Pokok Retribusi',
                            value: bill.formattedAmount,
                          ),
                          const Divider(),
                          if (bill.isPartial) ...[
                            _InfoRow(
                              label: 'Terbayar',
                              value: bill.formattedAmountPaid,
                            ),
                            const Divider(),
                            _InfoRow(
                              label: 'Sisa',
                              value: bill.formattedRemaining,
                              isBold: true,
                              valueColor: _accent,
                            ),
                          ] else ...[
                            const _InfoRow(label: 'Denda', value: 'Rp 0'),
                            const Divider(),
                            _InfoRow(
                              label: 'Total Bayar',
                              value: bill.formattedAmount,
                              isBold: true,
                              valueColor: _accent,
                            ),
                          ],
                        ],
                      ),
                    ),

                    // ── Informasi Pembayaran (jika sudah lunas) ──────────
                    if (bill.isPaid) ...[
                      const SizedBox(height: 16),
                      SurfaceCard(
                        margin: EdgeInsets.zero,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _CardHeader(
                              title: 'Informasi Pembayaran',
                              icon: Icons.payments_rounded,
                              accent: Color(0xFF059669),
                            ),
                            const SizedBox(height: 16),
                            const _InfoRow(
                              label: 'Status',
                              value: 'LUNAS',
                              valueColor: Color(0xFF059669),
                              isBold: true,
                            ),
                            const Divider(),
                            _InfoRow(
                              label: 'Tgl Bayar',
                              value: _formatDate(bill.paidAt),
                            ),
                            const Divider(),
                            _InfoRow(
                              label: 'Metode',
                              value: bill.paymentMethod ?? '-',
                            ),
                            const Divider(),
                            _InfoRow(
                              label: 'Jumlah Bayar',
                              value: bill.formattedAmount,
                              isBold: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),

        // ── Bottom CTA ───────────────────────────────────────────────────
        bottomNavigationBar: bill.isPaid
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFCC0020), Color(0xFFE5001A)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE5001A).withAlpha(80),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRouter.bayar,
                          arguments: bill.toTagihanItem(),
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
              ),
      ),
    );
  }

  // ── App Bar ──────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 180,
      backgroundColor: _accent,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: _gradient),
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
                      bill.groupLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    bill.stallName,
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
                    bill.billId,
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
        style:
            TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }

  static String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared Widgets
// ─────────────────────────────────────────────────────────────────────────────

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.title,
    required this.icon,
    required this.accent,
  });

  final String title;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: accent, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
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
