import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core_network/core_network.dart';

import '../../../core/theme/app_colors.dart';
import '../models/kontrak_pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman detail Permohonan Sewa Kios/Balairung.
/// Menampilkan informasi lengkap permohonan + progress/step pengajuan.
class PermohonanDetailScreen extends StatefulWidget {
  const PermohonanDetailScreen({super.key, required this.kontrak});

  final KontrakPasarModel kontrak;

  @override
  State<PermohonanDetailScreen> createState() => _PermohonanDetailScreenState();
}

class _PermohonanDetailScreenState extends State<PermohonanDetailScreen> {
  final _repo = RetribusiPasarRepository();
  bool _submitting = false;

  KontrakPasarModel get kontrak => widget.kontrak;

  Future<void> _submitDraft() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajukan Permohonan'),
        content: const Text(
            'Apakah Anda yakin ingin mengajukan permohonan ini ke petugas?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
                backgroundColor: RetribusiColors.primary),
            child: const Text('Ya, Ajukan'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _submitting = true);
    try {
      await _repo.submitPermohonanDraft(kontrak.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permohonan berhasil diajukan ke petugas!',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: RetribusiColors.lunas,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      String msg = 'Gagal mengajukan permohonan.\n${e.toString()}';
      if (e is ApiException && e.statusCode == 422) {
        msg = 'Permohonan tidak dapat diajukan: ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: RetribusiColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDraft = kontrak.status.toLowerCase() == 'draft';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context),
            SliverToBoxAdapter(child: _buildContent(context)),
          ],
        ),
        bottomNavigationBar: isDraft
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton.icon(
                    onPressed: _submitting ? null : _submitDraft,
                    style: FilledButton.styleFrom(
                      backgroundColor: RetribusiColors.primary,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(
                      _submitting ? 'Mengajukan...' : 'Ajukan ke Petugas',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ),
              )
            : null,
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
        'Detail Permohonan SIP',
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
                    kontrak.stallCode,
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
                        kontrak.marketName,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(width: 12),
                      _StatusBadge(status: kontrak.status),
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

  // ── Body ────────────────────────────────────────────────────────────────────

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Steps
          _buildProgressSteps(),
          const SizedBox(height: 8),

          // Info Umum
          _Section(
            title: 'Informasi Permohonan',
            icon: Icons.description_rounded,
            children: [
              _Row(label: 'Tipe Permohonan', value: _appTypeLabel),
              _Row(label: 'Nomor Surat', value: kontrak.noSurat ?? '-'),
              if (kontrak.sipNumber != null)
                _Row(label: 'Nomor SIP', value: kontrak.sipNumber!),
              if (kontrak.sipNumber == null)
                _Row(
                  label: 'Nomor SIP',
                  value: 'Ditetapkan saat disetujui',
                  valueStyle: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              if (kontrak.approvedBy != null)
                _Row(label: 'Disetujui Oleh', value: kontrak.approvedBy!),
              if (kontrak.purpose != null && kontrak.purpose!.isNotEmpty)
                _Row(label: 'Peruntukan / Jenis Usaha', value: kontrak.purpose!),
            ],
          ),

          // Info Lapak
          _Section(
            title: 'Informasi Lapak',
            icon: Icons.store_rounded,
            children: [
              _Row(label: 'Pasar', value: kontrak.marketName),
              _Row(label: 'Kode Lapak', value: kontrak.stallCode),
              if (kontrak.stallName != null)
                _Row(label: 'Nama Lapak', value: kontrak.stallName!),
              _Row(label: 'Jenis Lapak', value: kontrak.stallTypeLabel),
            ],
          ),

          // Durasi & Perioditas
          if (kontrak.durationValue != null || kontrak.periodicityId != null)
            _Section(
              title: 'Durasi & Perioditas',
              icon: Icons.access_time_rounded,
              children: [
                if (kontrak.durationValue != null)
                  _Row(
                    label: 'Lama Sewa',
                    value: kontrak.durationLabel ?? '-',
                  ),
                if (kontrak.periodicityId != null)
                  _Row(
                    label: 'Perioditas Sewa',
                    value: kontrak.periodicityId!,
                  ),
              ],
            ),

          // Alasan Penolakan (jika ada)
          if (kontrak.rejectionReason != null &&
              kontrak.rejectionReason!.isNotEmpty)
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
                      kontrak.rejectionReason!,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Progress Steps ──────────────────────────────────────────────────────────

  Widget _buildProgressSteps() {
    final steps = _buildSteps();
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
                  Icon(Icons.linear_scale_rounded,
                      color: RetribusiColors.primary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Progress Permohonan',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...List.generate(steps.length, (i) {
                final step = steps[i];
                final isLast = i == steps.length - 1;
                return _StepItem(
                  step: step,
                  isLast: isLast,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  List<_StepData> _buildSteps() {
    final st = kontrak.status.toLowerCase();
    final isDone = (String target) {
      return switch (target) {
        'draft' => true,
        'submitted' => ['submitted', 'approved', 'rejected', 'cancelled']
            .contains(st),
        'approved' => st == 'approved',
        'rejected' => st == 'rejected',
        'cancelled' => st == 'cancelled',
        _ => false,
      };
    };
    final isActive = (String target) => st == target;

    if (st == 'rejected') {
      return [
        _StepData(
          title: 'Permohonan Dibuat',
          subtitle: kontrak.createdAtLabel,
          state: _StepState.done,
        ),
        _StepData(
          title: 'Diajukan',
          subtitle: kontrak.submittedAtLabel,
          state: isDone('submitted') ? _StepState.done : _StepState.pending,
        ),
        _StepData(
          title: 'Ditolak',
          subtitle: kontrak.rejectedAtLabel,
          state: _StepState.failed,
        ),
      ];
    }
    if (st == 'cancelled') {
      return [
        _StepData(
          title: 'Permohonan Dibuat',
          subtitle: kontrak.createdAtLabel,
          state: _StepState.done,
        ),
        _StepData(
          title: 'Dibatalkan',
          subtitle: kontrak.cancelledAtLabel,
          state: _StepState.failed,
        ),
      ];
    }
    return [
      _StepData(
        title: 'Permohonan Dibuat',
        subtitle: kontrak.createdAtLabel,
        state: _StepState.done,
      ),
      _StepData(
        title: 'Diajukan ke Petugas',
        subtitle: isDone('submitted') ? kontrak.submittedAtLabel : 'Menunggu',
        state: isDone('submitted')
            ? _StepState.done
            : isActive('draft')
                ? _StepState.current
                : _StepState.pending,
      ),
      _StepData(
        title: 'Ditinjau',
        subtitle: isDone('submitted') ? 'Sedang ditinjau petugas' : '-',
        state: isActive('submitted')
            ? _StepState.current
            : isDone('approved')
                ? _StepState.done
                : _StepState.pending,
      ),
      _StepData(
        title: 'Disetujui',
        subtitle: isDone('approved') ? kontrak.approvedAtLabel : '-',
        state: isDone('approved') ? _StepState.done : _StepState.pending,
      ),
    ];
  }

  String get _appTypeLabel => switch (kontrak.applicationType) {
        'new' => 'Permohonan Baru',
        'renewal' => 'Perpanjangan',
        'transfer' => 'Pengalihan',
        _ => kontrak.applicationType ?? '-',
      };
}


// ── Step Widget ──────────────────────────────────────────────────────────────

enum _StepState { done, current, pending, failed }

class _StepData {
  const _StepData({
    required this.title,
    required this.subtitle,
    required this.state,
  });
  final String title;
  final String? subtitle;
  final _StepState state;
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.step, required this.isLast});
  final _StepData step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = switch (step.state) {
      _StepState.done => RetribusiColors.lunas,
      _StepState.current => RetribusiColors.primary,
      _StepState.pending => Colors.grey.shade300,
      _StepState.failed => Colors.redAccent,
    };

    final icon = switch (step.state) {
      _StepState.done => Icons.check_rounded,
      _StepState.current => Icons.radio_button_checked_rounded,
      _StepState.pending => Icons.radio_button_unchecked_rounded,
      _StepState.failed => Icons.close_rounded,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Circle + Line
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: step.state == _StepState.pending
                    ? Colors.white
                    : color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 16,
                color: step.state == _StepState.pending
                    ? Colors.grey.shade400
                    : Colors.white,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: step.state == _StepState.done
                    ? color
                    : Colors.grey.shade200,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: step.state == _StepState.current
                        ? FontWeight.w800
                        : FontWeight.w600,
                    color: step.state == _StepState.pending
                        ? Colors.grey.shade400
                        : RetribusiColors.textPrimary,
                  ),
                ),
                if (step.subtitle != null && step.subtitle!.isNotEmpty)
                  Text(
                    step.subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: step.state == _StepState.pending
                          ? Colors.grey.shade400
                          : RetribusiColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Shared Widgets ───────────────────────────────────────────────────────────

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
              const Divider(height: 1),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.valueStyle});
  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 148,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(color: RetribusiColors.textSecondary),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status.toLowerCase()) {
      'draft' => ('Draft', Colors.blueGrey),
      'submitted' => ('Diajukan', RetribusiColors.jatuhTempo),
      'approved' => ('Disetujui', RetribusiColors.lunas),
      'rejected' => ('Ditolak', Colors.redAccent),
      'cancelled' => ('Dibatalkan', Colors.grey),
      _ => (status, Colors.grey),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
