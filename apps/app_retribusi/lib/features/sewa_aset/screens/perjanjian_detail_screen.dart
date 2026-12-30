import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/perjanjian_model.dart';
import '../repositories/perjanjian_repository.dart';

/// Detail satu perjanjian sewa aset.
/// Route: /sewa-aset/perjanjian/detail
/// Arguments: PerjanjianModel (data dari list — akan di-reload detail penuh)
class PerjanjianDetailScreen extends StatefulWidget {
  const PerjanjianDetailScreen({super.key, required this.perjanjian});

  final PerjanjianModel perjanjian;

  @override
  State<PerjanjianDetailScreen> createState() => _PerjanjianDetailScreenState();
}

class _PerjanjianDetailScreenState extends State<PerjanjianDetailScreen> {
  final _repo = PerjanjianRepository();

  late PerjanjianModel _data;
  bool _isLoading = true;
  String? _error;
  bool _isOpeningDoc = false;

  @override
  void initState() {
    super.initState();
    _data = widget.perjanjian;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await _repo.getDetail(_data.id);
      if (mounted) setState(() => _data = detail);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openDocument(String url) async {
    setState(() => _isOpeningDoc = true);
    try {
      await Process.run('xdg-open', [url]);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka dokumen. Pastikan PDF viewer tersedia.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isOpeningDoc = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: RetribusiColors.primary),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: _ErrorView(error: _error!, onRetry: _loadDetail),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: _AgreementInfoCard(data: _data),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: _StatusTrackCard(data: _data),
                ),
              ),
              if (_data.docAgreementUrl != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _DocumentCard(
                      url: _data.docAgreementUrl!,
                      isLoading: _isOpeningDoc,
                      onDownload: () => _openDocument(_data.docAgreementUrl!),
                    ),
                  ),
                ),
              if (_data.notes != null && _data.notes!.trim().isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _NotesCard(notes: _data.notes!),
                  ),
                ),
              if (_data.status == 'terminated' && _data.terminationReason != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _TerminationCard(
                      reason: _data.terminationReason!,
                      terminatedAt: _data.terminatedAt,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(gradient: RetribusiColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _data.agreementNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _data.displayName,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Detail Perjanjian',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Agreement info card
// ─────────────────────────────────────────────────────────────────────────────
class _AgreementInfoCard extends StatelessWidget {
  const _AgreementInfoCard({required this.data});
  final PerjanjianModel data;

  @override
  Widget build(BuildContext context) {
    final numFmt = NumberFormat('#,###', 'id_ID');

    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.handshake_rounded, size: 16, color: RetribusiColors.primary),
              const SizedBox(width: 8),
              const Text(
                'Informasi Perjanjian',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
              const Spacer(),
              _StatusBadge(status: data.status),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 12),
          _InfoRow(label: 'Nomor Perjanjian', value: data.agreementNumber),
          if (data.npwrd != null) _InfoRow(label: 'NPWRD', value: data.npwrd!),
          _InfoRow(label: 'Aset', value: data.displayName),
          if (data.assetCode != null) _InfoRow(label: 'Kode Aset', value: data.assetCode!),
          if (data.assetAddress != null) _InfoRow(label: 'Alamat Aset', value: data.assetAddress!),
          if (data.assetType != null) _InfoRow(label: 'Jenis Aset', value: data.assetType!),
          const SizedBox(height: 4),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _InfoBox(
                  label: 'Mulai',
                  value: data.startDateFormatted,
                  icon: Icons.calendar_today_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _InfoBox(
                  label: 'Berakhir',
                  value: data.endDateFormatted,
                  icon: Icons.event_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _InfoBox(
                  label: 'Durasi',
                  value: data.durationLabel,
                  icon: Icons.timer_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _InfoBox(
                  label: 'Biaya / Tahun',
                  value: 'Rp ${numFmt.format(data.annualFee)}',
                  icon: Icons.monetization_on_outlined,
                ),
              ),
            ],
          ),
          if (data.landArea != null || data.buildingArea != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (data.landArea != null)
                  Expanded(
                    child: _InfoBox(
                      label: 'Luas Tanah',
                      value: '${numFmt.format(data.landArea)} m²',
                      icon: Icons.terrain_rounded,
                    ),
                  ),
                if (data.landArea != null && data.buildingArea != null)
                  const SizedBox(width: 8),
                if (data.buildingArea != null)
                  Expanded(
                    child: _InfoBox(
                      label: 'Luas Bangunan',
                      value: '${numFmt.format(data.buildingArea)} m²',
                      icon: Icons.home_work_rounded,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status track (timeline)
// ─────────────────────────────────────────────────────────────────────────────
class _StatusTrackCard extends StatelessWidget {
  const _StatusTrackCard({required this.data});
  final PerjanjianModel data;

  @override
  Widget build(BuildContext context) {
    final isRatified = data.ratificationDate != null;
    final isActive = data.status == 'active';
    final isExpired = data.status == 'expired';
    final isTerminated = data.status == 'terminated';
    final isDone = isExpired || isTerminated;

    final steps = [
      _TrackStep(
        label: 'Perjanjian Dibuat',
        sublabel: data.createdAt != null ? _fmtDate(data.createdAt!) : null,
        isDone: true,
        icon: Icons.description_rounded,
      ),
      _TrackStep(
        label: 'Menunggu Ratifikasi',
        sublabel: null,
        isDone: isRatified,
        isActive: !isRatified,
        icon: Icons.pending_actions_rounded,
      ),
      _TrackStep(
        label: isRatified ? 'Diratifikasi' : 'Ratifikasi',
        sublabel: isRatified
            ? (data.ratificationDate != null ? _fmtDate(data.ratificationDate!) : null)
            : null,
        isDone: isRatified,
        isActive: isRatified && isActive && !isDone,
        icon: Icons.verified_rounded,
      ),
      _TrackStep(
        label: 'Perjanjian Aktif',
        sublabel: null,
        isDone: isActive || isDone,
        isActive: isActive && !isDone,
        icon: Icons.check_circle_outline_rounded,
      ),
      _TrackStep(
        label: isTerminated
            ? 'Dihentikan'
            : isExpired
                ? 'Kedaluwarsa'
                : 'Selesai / Berakhir',
        sublabel: isTerminated && data.terminatedAt != null
            ? _fmtDate(data.terminatedAt!)
            : isExpired
                ? data.endDateFormatted
                : null,
        isDone: isDone,
        isActive: false,
        icon: isTerminated
            ? Icons.cancel_outlined
            : Icons.flag_rounded,
      ),
    ];

    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.timeline_rounded, size: 16, color: RetribusiColors.primary),
              SizedBox(width: 8),
              Text(
                'Status Perjanjian',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((entry) {
            final i = entry.key;
            final step = entry.value;
            return _TrackStepTile(
              step: step,
              isLast: i == steps.length - 1,
            );
          }),
        ],
      ),
    );
  }

  String _fmtDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('d MMM yyyy').format(dt);
    } catch (_) {
      return raw;
    }
  }
}

class _TrackStep {
  const _TrackStep({
    required this.label,
    this.sublabel,
    required this.isDone,
    this.isActive = false,
    required this.icon,
  });
  final String label;
  final String? sublabel;
  final bool isDone;
  final bool isActive;
  final IconData icon;
}

class _TrackStepTile extends StatelessWidget {
  const _TrackStepTile({required this.step, required this.isLast});
  final _TrackStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final Color lineColor;
    if (step.isDone) {
      dotColor = const Color(0xFF16A34A);
      lineColor = const Color(0xFF16A34A);
    } else if (step.isActive) {
      dotColor = RetribusiColors.primary;
      lineColor = const Color(0xFFE5E7EB);
    } else {
      dotColor = const Color(0xFFD1D5DB);
      lineColor = const Color(0xFFE5E7EB);
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: step.isDone
                        ? const Color(0xFFDCFCE7)
                        : step.isActive
                            ? RetribusiColors.primary.withAlpha(20)
                            : const Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                    border: Border.all(color: dotColor, width: 2),
                  ),
                  child: Icon(
                    step.isDone ? Icons.check_rounded : step.icon,
                    size: 14,
                    color: dotColor,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: lineColor,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: step.isActive || step.isDone
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: step.isDone || step.isActive
                          ? RetribusiColors.textPrimary
                          : RetribusiColors.textSecondary,
                    ),
                  ),
                  if (step.sublabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      step.sublabel!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Document card
// ─────────────────────────────────────────────────────────────────────────────
class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.url,
    required this.isLoading,
    required this.onDownload,
  });
  final String url;
  final bool isLoading;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.picture_as_pdf_rounded, size: 16, color: RetribusiColors.primary),
              SizedBox(width: 8),
              Text(
                'Surat Perjanjian',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: RetribusiColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.insert_drive_file_rounded,
                  size: 28,
                  color: RetribusiColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dokumen Surat Perjanjian',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: RetribusiColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      url.split('/').last,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onDownload,
              icon: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(isLoading ? 'Membuka...' : 'Buka / Unduh Dokumen'),
              style: ElevatedButton.styleFrom(
                backgroundColor: RetribusiColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Notes card
// ─────────────────────────────────────────────────────────────────────────────
class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notes});
  final String notes;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notes_rounded, size: 16, color: RetribusiColors.primary),
              SizedBox(width: 8),
              Text(
                'Catatan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            notes,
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Termination card
// ─────────────────────────────────────────────────────────────────────────────
class _TerminationCard extends StatelessWidget {
  const _TerminationCard({required this.reason, this.terminatedAt});
  final String reason;
  final String? terminatedAt;

  @override
  Widget build(BuildContext context) {
    String? fmtDate;
    if (terminatedAt != null) {
      try {
        fmtDate = DateFormat('d MMM yyyy').format(DateTime.parse(terminatedAt!));
      } catch (_) {}
    }
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel_rounded, size: 16, color: Color(0xFFDC2626)),
                const SizedBox(width: 8),
                Text(
                  'Perjanjian Dihentikan${fmtDate != null ? ' — $fmtDate' : ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              reason,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF7F1D1D),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(fontSize: 12, color: RetribusiColors.textSecondary),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: RetribusiColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: RetribusiColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: RetribusiColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      'active' => ('Aktif', const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
      'pending_ratification' => (
          'Menunggu Ratifikasi',
          const Color(0xFFFFF7ED),
          const Color(0xFFEA580C)
        ),
      'terminated' => ('Dihentikan', const Color(0xFFFEF2F2), const Color(0xFFDC2626)),
      'expired' => ('Kedaluwarsa', const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
      _ => (status, const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});
  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: RetribusiColors.textSecondary.withAlpha(120),
            ),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: RetribusiColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
