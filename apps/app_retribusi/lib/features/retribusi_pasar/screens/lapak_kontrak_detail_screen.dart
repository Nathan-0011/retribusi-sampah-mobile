import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../models/kontrak_pasar_model.dart';

/// Halaman detail kontrak / SIP untuk satu lapak.
/// Menerima [KontrakPasarModel] sebagai argument route.
class LapakKontrakDetailScreen extends StatelessWidget {
  const LapakKontrakDetailScreen({super.key, required this.kontrak});

  final KontrakPasarModel kontrak;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = switch (kontrak.status.toLowerCase()) {
      'approved' => RetribusiColors.lunas,
      'submitted' => RetribusiColors.jatuhTempo,
      'rejected' || 'cancelled' => Colors.grey,
      _ => RetribusiColors.belumLunas,
    };

    final IconData stallIcon = kontrak.isKiosOrBalairung
        ? Icons.store_rounded
        : Icons.storefront_rounded;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            // ── AppBar ──────────────────────────────────────────────────
            SliverAppBar(
              pinned: true,
              expandedHeight: 160,
              backgroundColor: RetribusiColors.primary,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFE5001A), Color(0xFF8B0000)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(stallIcon,
                                color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kontrak.stallCode,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  kontrak.marketName,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(
                            label: kontrak.statusLabel.toUpperCase(),
                            color: statusColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                title: Text(
                  kontrak.stallCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                titlePadding:
                    const EdgeInsets.symmetric(horizontal: 56, vertical: 12),
              ),
            ),

            // ── Body ────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Informasi Lapak
                  _Section(
                    title: 'Informasi Lapak',
                    icon: Icons.store_rounded,
                    children: [
                      _Row(label: 'Kode Lapak', value: kontrak.stallCode),
                      if (kontrak.stallName != null)
                        _Row(label: 'Nama Lapak', value: kontrak.stallName!),
                      _Row(label: 'Pasar', value: kontrak.marketName),
                      _Row(
                        label: 'Tipe Lapak',
                        value: kontrak.stallTypeLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // SIP / Kontrak
                  _Section(
                    title: 'SIP / Kontrak',
                    icon: Icons.assignment_rounded,
                    children: [
                      if (kontrak.sipNumber != null)
                        _Row(label: 'No. SIP', value: kontrak.sipNumber!),
                      if (kontrak.noSurat != null)
                        _Row(label: 'No. Surat', value: kontrak.noSurat!),
                      if (kontrak.noSuratPerjanjian != null)
                        _Row(
                          label: 'No. Surat Perjanjian',
                          value: kontrak.noSuratPerjanjian!,
                        ),
                      if (kontrak.durationLabel != null)
                        _Row(label: 'Durasi', value: kontrak.durationLabel!),
                      if (kontrak.purpose != null)
                        _Row(label: 'Tujuan', value: kontrak.purpose!),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Masa Berlaku
                  _Section(
                    title: 'Masa Berlaku',
                    icon: Icons.calendar_month_rounded,
                    children: [
                      if (kontrak.sipValidFrom != null)
                        _Row(
                          label: 'Berlaku Mulai',
                          value: kontrak.sipValidFromLabel,
                        ),
                      if (kontrak.sipValidUntil != null)
                        _Row(
                          label: 'Berlaku Sampai',
                          value: kontrak.sipValidUntilLabel,
                          valueColor: kontrak.isExpired
                              ? RetribusiColors.jatuhTempo
                              : null,
                        ),
                      if (kontrak.isExpired)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: _ExpiredBanner(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Riwayat Status
                  _Section(
                    title: 'Riwayat Status',
                    icon: Icons.history_rounded,
                    children: [
                      _Row(
                        label: 'Status',
                        value: kontrak.statusLabel,
                        valueColor: statusColor,
                        bold: true,
                      ),
                      if (kontrak.approvedAt != null)
                        _Row(
                          label: 'Disetujui',
                          value: kontrak.approvedAtLabel,
                        ),
                      if (kontrak.submittedAt != null)
                        _Row(
                          label: 'Diajukan',
                          value: kontrak.submittedAtLabel,
                        ),
                      if (kontrak.cancelledAt != null)
                        _Row(
                          label: 'Dibatalkan',
                          value: kontrak.cancelledAtLabel,
                          valueColor: Colors.grey,
                        ),
                      _Row(
                        label: 'Dibuat',
                        value: kontrak.createdAtLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(icon, size: 16, color: RetribusiColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(
              fontSize: 13,
              color: RetribusiColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: valueColor ?? RetribusiColors.textPrimary,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpiredBanner extends StatelessWidget {
  const _ExpiredBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: RetribusiColors.jatuhTempo.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: RetribusiColors.jatuhTempo.withAlpha(80),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              color: RetribusiColors.jatuhTempo, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'SIP / Kontrak ini telah kadaluarsa. Segera perbarui kontrak Anda.',
              style: TextStyle(
                fontSize: 12,
                color: RetribusiColors.jatuhTempo,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
