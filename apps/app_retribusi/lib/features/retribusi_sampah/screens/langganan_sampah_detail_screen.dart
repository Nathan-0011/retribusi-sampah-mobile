import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/langganan_sampah_model.dart';

/// Detail langganan sampah dengan status tracking.
/// Route: /retribusi-sampah/langganan/detail
/// Arguments: LanggananSampahModel
class LanggananSampahDetailScreen extends StatelessWidget {
  const LanggananSampahDetailScreen({super.key, required this.langganan});

  final LanggananSampahModel langganan;

  static const _accent = RetribusiColors.categorySampah;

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
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 16),
                    _buildInfoCard(),
                    const SizedBox(height: 16),
                    _buildTimelineCard(),
                    if (langganan.notes != null && langganan.notes!.isNotEmpty)
                      ...[const SizedBox(height: 16), _buildNotesCard()],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: _accent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFFF59E0B)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Langganan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    langganan.subscriptionNo,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Detail Langganan',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }

  // ── Header Card ────────────────────────────────────────────────────────────

  Widget _buildHeaderCard() {
    final status = langganan.status;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: status.color.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(status.icon, color: status.color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  langganan.subscriptionNo,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: status.color.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: status.color.withAlpha(60), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(status.icon, size: 12, color: status.color),
                      const SizedBox(width: 4),
                      Text(
                        status.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: status.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Info Card ──────────────────────────────────────────────────────────────

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Informasi Langganan'),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.location_on_rounded,
            label: 'Alamat Layanan',
            value: langganan.address,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.qr_code_2_rounded,
            label: 'Kode Zona',
            value: langganan.tariffCode,
          ),
          if (langganan.tariffZoneName != null) ...[
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.map_rounded,
              label: 'Nama Zona',
              value: langganan.tariffZoneName!,
            ),
          ],
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.payments_rounded,
            label: 'Tarif per Bulan',
            value: langganan.formattedTarif,
            valueColor: _accent,
            valueBold: true,
          ),
          if (langganan.unpaidBillsCount > 0) ...[
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.warning_amber_rounded,
              label: 'Tagihan Belum Lunas',
              value:
                  '${langganan.unpaidBillsCount} tagihan',
              valueColor: RetribusiColors.jatuhTempo,
            ),
          ],
          if (langganan.formattedCreatedAt != '-') ...[
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.calendar_today_rounded,
              label: 'Tanggal Daftar',
              value: langganan.formattedCreatedAt,
            ),
          ],
        ],
      ),
    );
  }

  // ── Status Timeline Card ───────────────────────────────────────────────────

  Widget _buildTimelineCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Status Pengajuan'),
          const SizedBox(height: 16),
          _LanggananTimeline(status: langganan.status),
        ],
      ),
    );
  }

  // ── Notes Card ─────────────────────────────────────────────────────────────

  Widget _buildNotesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Catatan'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _accent.withAlpha(10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _accent.withAlpha(30)),
            ),
            child: Text(
              langganan.notes!,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Timeline Widget
// ─────────────────────────────────────────────────────────────────────────────

class _LanggananTimeline extends StatelessWidget {
  const _LanggananTimeline({required this.status});

  final LanggananSampahStatus status;

  static const _steps = [
    _TimelineStep(
      title: 'Pengajuan Diterima',
      subtitle: 'Permohonan langganan berhasil diajukan',
      icon: Icons.send_rounded,
    ),
    _TimelineStep(
      title: 'Menunggu Verifikasi',
      subtitle: 'Petugas sedang memverifikasi pengajuan Anda',
      icon: Icons.manage_search_rounded,
    ),
    _TimelineStep(
      title: 'Disetujui',
      subtitle: 'Pengajuan telah disetujui oleh petugas',
      icon: Icons.task_alt_rounded,
    ),
    _TimelineStep(
      title: 'Langganan Aktif',
      subtitle: 'Layanan pengangkutan sampah sudah aktif',
      icon: Icons.check_circle_rounded,
    ),
  ];

  /// Kembalikan indeks step yang sesuai status saat ini.
  int get _currentStep => switch (status) {
        LanggananSampahStatus.submitted => 1,
        LanggananSampahStatus.active => 3,
        LanggananSampahStatus.suspended => 2,
        LanggananSampahStatus.closed => 3,
      };

  bool _isClosed(LanggananSampahStatus s) =>
      s == LanggananSampahStatus.closed;

  @override
  Widget build(BuildContext context) {
    final current = _currentStep;
    final closed = _isClosed(status);
    return Column(
      children: List.generate(_steps.length, (i) {
        final step = _steps[i];
        final isDone = i < current;
        final isCurrent = i == current;
        final isFuture = i > current;
        final isLast = i == _steps.length - 1;

        Color dotColor;
        Color lineColor;
        if (closed) {
          dotColor = i <= current
              ? RetribusiColors.jatuhTempo
              : RetribusiColors.textSecondary.withAlpha(60);
          lineColor = i < current
              ? RetribusiColors.jatuhTempo
              : RetribusiColors.divider;
        } else {
          dotColor = isDone
              ? RetribusiColors.lunas
              : isCurrent
                  ? RetribusiColors.categorySampah
                  : RetribusiColors.textSecondary.withAlpha(60);
          lineColor = isDone
              ? RetribusiColors.lunas
              : RetribusiColors.divider;
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dot + line
            SizedBox(
              width: 32,
              child: Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: dotColor.withAlpha(isFuture ? 20 : 30),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dotColor,
                        width: isCurrent ? 2.5 : 1.5,
                      ),
                    ),
                    child: Icon(
                      step.icon,
                      size: 15,
                      color: dotColor,
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 40,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: lineColor,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isCurrent
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isFuture
                            ? RetribusiColors.textSecondary.withAlpha(100)
                            : RetribusiColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isFuture
                            ? RetribusiColors.textSecondary.withAlpha(80)
                            : RetribusiColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _TimelineStep {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String title;
  final String subtitle;
  final IconData icon;
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: RetribusiColors.textPrimary,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: RetribusiColors.surface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon,
              size: 16, color: RetribusiColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: RetribusiColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      valueBold ? FontWeight.w800 : FontWeight.w600,
                  color: valueColor ?? RetribusiColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
