import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/kontrak_pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman detail Perjanjian Sewa Kios/Balairung.
/// Memuat ulang data dari API untuk mendapatkan dokumen terbaru.
class PerjanjianSewaDetailScreen extends StatefulWidget {
  const PerjanjianSewaDetailScreen({super.key, required this.kontrak});

  final KontrakPasarModel kontrak;

  @override
  State<PerjanjianSewaDetailScreen> createState() =>
      _PerjanjianSewaDetailScreenState();
}

class _PerjanjianSewaDetailScreenState
    extends State<PerjanjianSewaDetailScreen> {
  final _repo = RetribusiPasarRepository();

  late KontrakPasarModel _kontrak;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _kontrak = widget.kontrak;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await _repo.getApplicationDetail(_kontrak.id);
      if (!mounted) return;
      setState(() {
        _kontrak = detail;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: RefreshIndicator(
          onRefresh: _loadDetail,
          color: RetribusiColors.primary,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(context),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: RetribusiColors.primary),
                  ),
                )
              else if (_error != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off_rounded,
                            color: Colors.grey, size: 48),
                        const SizedBox(height: 12),
                        const Text('Gagal memuat data'),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _loadDetail,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 140,
      backgroundColor: RetribusiColors.primary,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: const Text(
        'Detail Perjanjian Sewa',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [RetribusiColors.primary, Color(0xFF8B0000)],
            ),
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _kontrak.stallCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: Colors.white60, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _kontrak.marketName,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(width: 12),
                      _StatusBadge(status: _kontrak.status),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Content ─────────────────────────────────────────────────────────────────

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Steps
          _buildProgressSteps(),

          const SizedBox(height: 4),

          // Info Perjanjian
          _Section(
            title: 'Informasi Perjanjian Sewa',
            icon: Icons.assignment_rounded,
            children: [
              _Row(
                  label: 'Tipe Permohonan',
                  value: _appTypeLabel(_kontrak.applicationType)),
              _Row(label: 'Nomor Surat', value: _kontrak.noSurat ?? '-'),
              if (_kontrak.noSuratPerjanjian != null)
                _Row(
                    label: 'No. Surat Perjanjian',
                    value: _kontrak.noSuratPerjanjian!),
              if (_kontrak.sipNumber != null)
                _Row(label: 'Nomor SIP', value: _kontrak.sipNumber!),
              if (_kontrak.approvedBy != null)
                _Row(label: 'Disetujui Oleh', value: _kontrak.approvedBy!),
              if (_kontrak.purpose != null && _kontrak.purpose!.isNotEmpty)
                _Row(
                    label: 'Peruntukan / Jenis Usaha', value: _kontrak.purpose!),
            ],
          ),

          // Info Lapak
          _Section(
            title: 'Informasi Lapak',
            icon: Icons.store_rounded,
            children: [
              _Row(label: 'Pasar', value: _kontrak.marketName),
              _Row(label: 'Kode Lapak', value: _kontrak.stallCode),
              if (_kontrak.stallName != null)
                _Row(label: 'Nama Lapak', value: _kontrak.stallName!),
              _Row(label: 'Jenis Lapak', value: _kontrak.stallTypeLabel),
            ],
          ),

          // Durasi & Masa Berlaku
          _Section(
            title: 'Masa Berlaku',
            icon: Icons.calendar_month_rounded,
            children: [
              if (_kontrak.durationValue != null)
                _Row(
                    label: 'Lama Sewa',
                    value: _kontrak.durationLabel ?? '-'),
              if (_kontrak.sipValidFrom != null)
                _Row(
                    label: 'Berlaku Mulai',
                    value: _kontrak.sipValidFromLabel),
              if (_kontrak.sipValidUntil != null)
                _Row(
                  label: 'Berlaku Sampai',
                  value: _kontrak.sipValidUntilLabel,
                  valueStyle: _kontrak.isExpired
                      ? const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: RetribusiColors.jatuhTempo,
                        )
                      : null,
                ),
              if (_kontrak.approvedAt != null)
                _Row(label: 'Tanggal Disetujui', value: _kontrak.approvedAtLabel),
            ],
          ),

          // Riwayat Tanggal
          _Section(
            title: 'Riwayat',
            icon: Icons.history_rounded,
            children: [
              _Row(label: 'Tanggal Dibuat', value: _kontrak.createdAtLabel),
              if (_kontrak.submittedAt != null)
                _Row(
                    label: 'Tanggal Diajukan',
                    value: _kontrak.submittedAtLabel),
              if (_kontrak.rejectedAt != null)
                _Row(
                    label: 'Tanggal Ditolak',
                    value: _kontrak.rejectedAtLabel),
              if (_kontrak.cancelledAt != null)
                _Row(
                    label: 'Tanggal Dibatalkan',
                    value: _kontrak.cancelledAtLabel),
            ],
          ),

          // Alasan Penolakan
          if (_kontrak.rejectionReason != null &&
              _kontrak.rejectionReason!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.cancel_outlined,
                            color: Colors.red.shade700, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Alasan Penolakan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _kontrak.rejectionReason!,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Dokumen Perjanjian Sewa
          _buildDokumenSection(),
        ],
      ),
    );
  }

  // ── Progress Steps ──────────────────────────────────────────────────────────

  Widget _buildProgressSteps() {
    final steps = <({String label, String? date, bool done, bool active})>[
      (
        label: 'Permohonan\nDibuat',
        date: _kontrak.createdAtLabel,
        done: true,
        active: false,
      ),
      (
        label: 'Diajukan ke\nPetugas',
        date: _kontrak.submittedAt != null ? _kontrak.submittedAtLabel : null,
        done: _kontrak.submittedAt != null,
        active: false,
      ),
      (
        label: 'Perjanjian\nDisetujui',
        date: _kontrak.approvedAt != null ? _kontrak.approvedAtLabel : null,
        done: _kontrak.approvedAt != null,
        active: _kontrak.approvedAt != null,
      ),
      (
        label: 'SIP\nDitetapkan',
        date: _kontrak.sipNumber != null ? _kontrak.sipNumber : null,
        done: _kontrak.sipNumber != null,
        active: _kontrak.sipNumber != null,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.checklist_rounded,
                      color: RetribusiColors.primary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Progres Pengajuan',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(steps.length, (i) {
                  final step = steps[i];
                  final isLast = i == steps.length - 1;
                  return Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              // Circle
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: step.done
                                      ? RetribusiColors.primary
                                      : Colors.grey.shade200,
                                  border: Border.all(
                                    color: step.done
                                        ? RetribusiColors.primary
                                        : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: step.done
                                      ? const Icon(Icons.check_rounded,
                                          color: Colors.white, size: 16)
                                      : Text(
                                          '${i + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                step.label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: step.done
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: step.done
                                      ? RetribusiColors.primary
                                      : Colors.grey.shade500,
                                ),
                              ),
                              if (step.date != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  step.date!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (!isLast)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Container(
                              height: 2,
                              width: 12,
                              color: steps[i + 1].done
                                  ? RetribusiColors.primary
                                  : Colors.grey.shade300,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Dokumen ─────────────────────────────────────────────────────────────────

  Widget _buildDokumenSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.folder_open_rounded,
                      color: RetribusiColors.primary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Dokumen Perjanjian Sewa',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_kontrak.docs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: 20, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.description_outlined,
                          color: Colors.grey.shade400, size: 36),
                      const SizedBox(height: 8),
                      Text(
                        'Dokumen perjanjian sewa belum tersedia',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ...List.generate(_kontrak.docs.length, (i) {
                  final doc = _kontrak.docs[i];
                  final url = doc['url'] as String?;
                  final fileName = doc['file_name'] as String? ??
                      doc['name'] as String? ??
                      'Dokumen ${i + 1}';
                  final docType = doc['doc_type'] as String? ?? '';
                  return _DocItem(
                    index: i + 1,
                    fileName: fileName,
                    docType: docType,
                    url: url,
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  String _appTypeLabel(String type) => switch (type.toLowerCase()) {
        'new' => 'Permohonan Baru',
        'renewal' => 'Perpanjangan',
        'transfer' => 'Pengalihan',
        _ => type,
      };
}

// ── Doc Item ─────────────────────────────────────────────────────────────────

class _DocItem extends StatelessWidget {
  const _DocItem({
    required this.index,
    required this.fileName,
    required this.docType,
    this.url,
  });

  final int index;
  final String fileName;
  final String docType;
  final String? url;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: RetribusiColors.categoryPasar.withAlpha(10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: RetribusiColors.categoryPasar.withAlpha(40)),
      ),
      child: Row(
        children: [
          const Icon(Icons.insert_drive_file_rounded,
              color: RetribusiColors.categoryPasar, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (docType.isNotEmpty)
                  Text(
                    docType,
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500),
                  ),
              ],
            ),
          ),
          if (url != null)
            TextButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Membuka dokumen: $fileName'),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: TextButton.styleFrom(
                  foregroundColor: RetribusiColors.primary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4)),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Lihat',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

// ── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status.toLowerCase()) {
      'approved' => ('Aktif', RetribusiColors.lunas),
      'submitted' => ('Diajukan', RetribusiColors.jatuhTempo),
      'draft' => ('Draft', Colors.blue),
      'rejected' => ('Ditolak', Colors.grey),
      'cancelled' => ('Dibatalkan', Colors.grey),
      _ => (status, Colors.grey),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ── Section Card ─────────────────────────────────────────────────────────────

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
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: RetribusiColors.primary, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

// ── Row Item ─────────────────────────────────────────────────────────────────

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: valueStyle ??
                  const TextStyle(
                    fontSize: 14,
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
