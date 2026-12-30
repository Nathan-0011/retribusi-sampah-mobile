import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../../sewa_aset/models/complaint_model.dart';
import '../repositories/sampah_complaint_repository.dart';

/// Layar detail komplain / pengaduan retribusi sampah.
/// Route: /retribusi-sampah/komplain/detail
/// Arguments: ComplaintModel (dari list) — detail di-refresh dari API
class KomplainSampahDetailScreen extends StatefulWidget {
  const KomplainSampahDetailScreen({super.key, required this.complaint});

  final ComplaintModel complaint;

  @override
  State<KomplainSampahDetailScreen> createState() =>
      _KomplainSampahDetailScreenState();
}

class _KomplainSampahDetailScreenState
    extends State<KomplainSampahDetailScreen> {
  static const _primaryColor = Color(0xFF16A34A);

  final _repo = SampahComplaintRepository();
  late ComplaintModel _data;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _data = widget.complaint;
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    try {
      final detail = await _repo.getComplaint(_data.id);
      if (mounted) setState(() => _data = detail);
    } catch (_) {
      // Gunakan data dari list jika gagal refresh
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color get _statusColor {
    switch (_data.status) {
      case 'RESOLVED':
        return const Color(0xFF10B981);
      case 'REJECTED':
        return const Color(0xFFEF4444);
      case 'CLOSED':
        return const Color(0xFF6B7280);
      case 'IN_REVIEW':
        return const Color(0xFF6B7280);
      case 'IN_PROGRESS':
        return const Color(0xFF3B82F6);
      case 'APPROVED':
        return const Color(0xFF8B5CF6);
      default: // SUBMITTED
        return const Color(0xFF0EA5E9);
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
            SliverToBoxAdapter(
              child: _isLoading
                  ? const LinearProgressIndicator(
                      color: _primaryColor,
                      backgroundColor: Color(0xFFF0FDF4),
                    )
                  : const SizedBox.shrink(),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _StatusCard(data: _data, statusColor: _statusColor),
                  const SizedBox(height: 12),
                  _InfoCard(data: _data),
                  const SizedBox(height: 12),
                  _TimelineCard(data: _data),
                  if (_data.handlerNotes != null &&
                      _data.handlerNotes!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _HandlerNotesCard(notes: _data.handlerNotes!),
                  ],
                  if (_data.attachmentUrl != null) ...[
                    const SizedBox(height: 12),
                    _AttachmentCard(url: _data.attachmentUrl!),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: _primaryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        _data.complaintNo,
        style: const TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Card
// ─────────────────────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.data, required this.statusColor});
  final ComplaintModel data;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.support_agent_rounded,
                color: statusColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.subject,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    data.statusLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info Card (Deskripsi + Referensi)
// ─────────────────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.data});
  final ComplaintModel data;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Pengaduan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),
          _Row(label: 'Nomor Komplain', value: data.complaintNo),
          _Row(label: 'Subjek', value: data.subject),
          const Divider(height: 16),
          const Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.description,
            style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
          ),
          if (data.referenceType != null) ...[
            const Divider(height: 16),
            _Row(label: 'Tipe Referensi', value: data.referenceType!),
            if (data.referenceId != null)
              _Row(label: 'ID Referensi', value: '#${data.referenceId}'),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Timeline Card
// ─────────────────────────────────────────────────────────────────────────────

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.data});
  final ComplaintModel data;

  @override
  Widget build(BuildContext context) {
    final events = <_TimelineEvent>[
      _TimelineEvent(
          label: 'Diajukan',
          ts: data.createdAt,
          icon: Icons.send_rounded,
          color: const Color(0xFF0EA5E9)),
      if (data.reviewedAt != null)
        _TimelineEvent(
            label: 'Sedang Ditinjau',
            ts: data.reviewedAt,
            icon: Icons.search_rounded,
            color: const Color(0xFF6B7280)),
      if (data.inProgressAt != null)
        _TimelineEvent(
            label: 'Dalam Proses',
            ts: data.inProgressAt,
            icon: Icons.build_rounded,
            color: const Color(0xFF3B82F6)),
      if (data.approvedAt != null)
        _TimelineEvent(
            label: 'Disetujui',
            ts: data.approvedAt,
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF8B5CF6)),
      if (data.resolvedAt != null)
        _TimelineEvent(
            label: 'Diselesaikan',
            ts: data.resolvedAt,
            icon: Icons.task_alt_rounded,
            color: const Color(0xFF10B981)),
      if (data.rejectedAt != null)
        _TimelineEvent(
            label: 'Ditolak',
            ts: data.rejectedAt,
            icon: Icons.cancel_rounded,
            color: const Color(0xFFEF4444)),
      if (data.closedAt != null)
        _TimelineEvent(
            label: 'Ditutup',
            ts: data.closedAt,
            icon: Icons.lock_rounded,
            color: const Color(0xFF6B7280)),
    ];

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),
          ...events.asMap().entries.map((entry) {
            final i = entry.key;
            final ev = entry.value;
            final isLast = i == events.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: ev.color.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(ev.icon, size: 14, color: ev.color),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 28,
                        color: const Color(0xFFE5E7EB),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          ev.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ev.color,
                          ),
                        ),
                        Text(
                          _formatDate(ev.ts),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                        if (!isLast) const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  String _formatDate(String? iso) {
    if (iso == null) return '-';
    try {
      final dt = DateTime.parse(iso).toLocal();
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}, '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}

class _TimelineEvent {
  const _TimelineEvent({
    required this.label,
    required this.ts,
    required this.icon,
    required this.color,
  });
  final String label;
  final String? ts;
  final IconData icon;
  final Color color;
}

// ─────────────────────────────────────────────────────────────────────────────
// Handler Notes Card
// ─────────────────────────────────────────────────────────────────────────────

class _HandlerNotesCard extends StatelessWidget {
  const _HandlerNotesCard({required this.notes});
  final String notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFB74D).withAlpha(80)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFF97316), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Catatan Petugas',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF97316),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notes,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF374151)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Attachment Card
// ─────────────────────────────────────────────────────────────────────────────

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.attach_file_rounded,
                color: Color(0xFF3B82F6), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lampiran Bukti',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                Text(
                  url,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF3B82F6),
                  ),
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
