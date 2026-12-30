import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/pkl_registration_model.dart';

/// Detail Permohonan Penempatan Pelataran (PKL).
/// Route: /retribusi-pasar/penempatan/detail
/// Arguments: PklRegistrationModel
class PklRegistrationDetailScreen extends StatelessWidget {
  const PklRegistrationDetailScreen({super.key, required this.pkl});

  final PklRegistrationModel pkl;

  static const _accent = Color(0xFF7C3AED);
  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5B21B6), Color(0xFF7C3AED), Color(0xFF8B5CF6)],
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
                    _buildStatusHero(),
                    const SizedBox(height: 20),
                    _buildStepProgress(context),
                    const SizedBox(height: 20),
                    _buildInfoCard(context),
                    if (pkl.tariffLabel != null || pkl.tariffAmount != null) ...[
                      const SizedBox(height: 16),
                      _buildTariffCard(context),
                    ],
                    if (pkl.notes != null && pkl.notes!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildNotesCard(context),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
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
                    child: const Text(
                      'Penempatan Pelataran',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pkl.displayCode,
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
                    pkl.displayName,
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
        'Detail Permohonan',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }

  // ── Status Hero ──────────────────────────────────────────────────────────────

  Widget _buildStatusHero() {
    return GradientCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [pkl.statusColor, pkl.statusColor.withAlpha(180)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Permohonan',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  pkl.statusLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (pkl.taxpayerName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    pkl.taxpayerName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          StatusChip(label: '#${pkl.id}', color: Colors.white),
        ],
      ),
    );
  }

  // ── Step Progress ────────────────────────────────────────────────────────────

  Widget _buildStepProgress(BuildContext context) {
    final s = pkl.status.toLowerCase();
    final bool isTerminalBad =
        s == 'rejected' || s == 'cancelled' || s == 'ditolak' || s == 'dibatalkan';

    // How many steps are at-or-past "current"
    final int current = switch (s) {
      'pending' || 'submitted' || 'diajukan' => 0,
      'approved' || 'disetujui' => 1,
      'active' || 'aktif' => 2,
      'ended' || 'selesai' => 3,
      'rejected' || 'cancelled' || 'ditolak' || 'dibatalkan' => 1,
      _ => 0,
    };

    final steps = isTerminalBad
        ? [
            _StepData(
              label: 'Diajukan',
              subtitle: pkl.createdAtLabel,
              icon: Icons.send_rounded,
            ),
            _StepData(
              label: (s == 'rejected' || s == 'ditolak') ? 'Ditolak' : 'Dibatalkan',
              subtitle: pkl.updatedAt != null
                  ? _formatDateStr(pkl.updatedAt)
                  : '-',
              icon: Icons.cancel_rounded,
              isError: true,
            ),
          ]
        : [
            _StepData(
              label: 'Diajukan',
              subtitle: pkl.createdAtLabel,
              icon: Icons.send_rounded,
            ),
            _StepData(
              label: 'Disetujui',
              subtitle: pkl.approvedAtLabel,
              icon: Icons.verified_rounded,
            ),
            _StepData(
              label: 'Aktif',
              subtitle: pkl.startedAt != null
                  ? _formatDateStr(pkl.startedAt)
                  : '-',
              icon: Icons.storefront_rounded,
            ),
            _StepData(
              label: 'Selesai',
              subtitle: pkl.endedAt != null
                  ? _formatDateStr(pkl.endedAt)
                  : '-',
              icon: Icons.check_circle_rounded,
            ),
          ];

    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress Permohonan',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((entry) {
            final i = entry.key;
            final step = entry.value;
            final bool isLast = i == steps.length - 1;
            final bool isDone = i < current;
            final bool isCurrent = i == current;

            final Color stepColor = step.isError
                ? Colors.red
                : (isDone || isCurrent)
                    ? _accent
                    : const Color(0xFFD1D5DB);

            return _StepTile(
              label: step.label,
              subtitle: step.subtitle,
              icon: step.icon,
              color: stepColor,
              isDone: isDone,
              isCurrent: isCurrent,
              isError: step.isError,
              showLine: !isLast,
              lineActive: i < current,
            );
          }),
        ],
      ),
    );
  }

  // ── Info Cards ───────────────────────────────────────────────────────────────

  Widget _buildInfoCard(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Pendaftaran',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          _InfoRow(label: 'Pasar', value: pkl.displayName),
          const Divider(),
          if (pkl.pklCode != null) ...[
            _InfoRow(label: 'Kode PKL', value: pkl.pklCode!),
            const Divider(),
          ],
          if (pkl.zone != null && pkl.zone!.isNotEmpty) ...[
            _InfoRow(label: 'Zona', value: pkl.zone!),
            const Divider(),
          ],
          _InfoRow(
            label: 'Deskripsi Usaha',
            value: pkl.businessDescription ?? '-',
          ),
          const Divider(),
          _InfoRow(label: 'Nama', value: pkl.taxpayerName),
          const Divider(),
          _InfoRow(
            label: 'NIK',
            value: pkl.taxpayerNik.isEmpty ? '-' : pkl.taxpayerNik,
          ),
          const Divider(),
          _InfoRow(label: 'Tgl Daftar', value: pkl.createdAtLabel),
          if (pkl.approvedAt != null) ...[
            const Divider(),
            _InfoRow(label: 'Tgl Disetujui', value: pkl.approvedAtLabel),
          ],
        ],
      ),
    );
  }

  Widget _buildTariffCard(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Tarif',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          if (pkl.tariffLabel != null) ...[
            _InfoRow(label: 'Jenis Tarif', value: pkl.tariffLabel!),
            const Divider(),
          ],
          if (pkl.tariffAmount != null) ...[
            _InfoRow(
              label: 'Nominal Tarif',
              value: 'Rp ${_formatNumber(pkl.tariffAmount!)}',
              isBold: true,
              valueColor: _accent,
            ),
            const Divider(),
          ],
          _InfoRow(
            label: 'Periode Tagihan',
            value: pkl.billingPeriod ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(
            pkl.notes!,
            style: const TextStyle(
              fontSize: 13,
              color: RetribusiColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  String _formatDateStr(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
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
    } catch (_) {
      return dateStr;
    }
  }

  String _formatNumber(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
        );
  }
}

// ── _StepData ────────────────────────────────────────────────────────────────

class _StepData {
  const _StepData({
    required this.label,
    required this.subtitle,
    required this.icon,
    this.isError = false,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool isError;
}

// ── _StepTile ────────────────────────────────────────────────────────────────

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isDone,
    required this.isCurrent,
    required this.isError,
    required this.showLine,
    required this.lineActive,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isDone;
  final bool isCurrent;
  final bool isError;
  final bool showLine;
  final bool lineActive;

  @override
  Widget build(BuildContext context) {
    final bool reached = isDone || isCurrent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left: circle + connector line ──────────────────────────
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: reached ? color : color.withAlpha(30),
                    shape: BoxShape.circle,
                    border: isCurrent && !isError
                        ? Border.all(
                            color: color.withAlpha(100),
                            width: 3,
                          )
                        : null,
                  ),
                  child: Icon(
                    isDone && !isCurrent ? Icons.check_rounded : icon,
                    color: reached ? Colors.white : color,
                    size: 16,
                  ),
                ),
                if (showLine)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: lineActive
                          ? color.withAlpha(200)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // ── Right: label + subtitle ─────────────────────────────────
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLine ? 16 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isCurrent ? FontWeight.w700 : FontWeight.w600,
                      color: reached
                          ? RetribusiColors.textPrimary
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: reached
                          ? RetribusiColors.textSecondary
                          : const Color(0xFFD1D5DB),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── _InfoRow ─────────────────────────────────────────────────────────────────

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
