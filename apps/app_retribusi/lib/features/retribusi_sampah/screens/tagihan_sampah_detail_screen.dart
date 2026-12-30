import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../router/app_router.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../models/tagihan_sampah_model.dart';
import '../repositories/retribusi_sampah_repository.dart';

/// Detail tagihan retribusi sampah.
/// Route: /retribusi-sampah/tagihan/detail
/// Arguments: TagihanSampahModel (data ringkas dari list)
class TagihanSampahDetailScreen extends StatefulWidget {
  const TagihanSampahDetailScreen({super.key, required this.tagihan});

  final TagihanSampahModel tagihan;

  @override
  State<TagihanSampahDetailScreen> createState() =>
      _TagihanSampahDetailScreenState();
}

class _TagihanSampahDetailScreenState
    extends State<TagihanSampahDetailScreen> {
  final _repo = RetribusiSampahRepository();

  TagihanSampahModel? _detail;
  bool _isLoading = true;
  String? _error;

  static const _accent = RetribusiColors.categorySampah;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail =
          await _repo.getTagihanSampahDetail(widget.tagihan.id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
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
    final item = _detail ?? widget.tagihan;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context, item),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _detail == null)
              SliverFillRemaining(child: _buildError())
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatusCard(item),
                      const SizedBox(height: 16),
                      _buildInfoCard(item),
                      if (item.isPaid) ...[
                        const SizedBox(height: 16),
                        _buildPaymentCard(item),
                      ],
                      if (item.isVoid && item.voidReason != null) ...[
                        const SizedBox(height: 16),
                        _buildVoidCard(item),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: (!_isLoading && !item.isPaid && !item.isVoid)
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB45309), Color(0xFFD97706)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD97706).withAlpha(80),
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
                          arguments: _toTagihanItem(item),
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

  TagihanItem _toTagihanItem(TagihanSampahModel item) {
    final status = item.isPaid
        ? TagihanStatus.paid
        : item.isOverdue
            ? TagihanStatus.overdue
            : TagihanStatus.unpaid;
    return TagihanItem(
      id: item.billNo,
      title: 'Tagihan Sampah ${item.periodFormatted}',
      description: item.billNo,
      category: 'SAMPAH',
      amount: item.amount.toInt(),
      status: status,
      dueDate: item.dueDate,
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context, TagihanSampahModel item) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: _accent,
      leading: IconButton(
        icon:
            const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFB45309),
                Color(0xFFD97706),
                Color(0xFFF59E0B)
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Tagihan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.billNo,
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
        'Detail Tagihan',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }

  // ── Status card ────────────────────────────────────────────────────────────

  Widget _buildStatusCard(TagihanSampahModel item) {
    final Color statusColor;
    final Color statusBg;
    final IconData statusIcon;

    if (item.isPaid) {
      statusColor = const Color(0xFF059669);
      statusBg = const Color(0xFFD1FAE5);
      statusIcon = Icons.check_circle_rounded;
    } else if (item.isVoid) {
      statusColor = Colors.grey;
      statusBg = Colors.grey.shade100;
      statusIcon = Icons.cancel_rounded;
    } else if (item.isOverdue) {
      statusColor = const Color(0xFFDC2626);
      statusBg = const Color(0xFFFEE2E2);
      statusIcon = Icons.warning_rounded;
    } else {
      statusColor = const Color(0xFFD97706);
      statusBg = const Color(0xFFFEF3C7);
      statusIcon = Icons.receipt_long_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusBg,
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.statusLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatRupiah(item.amount.toInt()),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Info card ──────────────────────────────────────────────────────────────

  Widget _buildInfoCard(TagihanSampahModel item) {
    return _InfoCard(
      title: 'Informasi Tagihan',
      rows: [
        _InfoRow(
            label: 'Nomor Tagihan', value: item.billNo),
        _InfoRow(
            label: 'Periode', value: item.periodFormatted),
        _InfoRow(
            label: 'Jatuh Tempo',
            value: _formatDate(item.dueDate)),
        if (item.subscriptionNo != null)
          _InfoRow(
              label: 'No. Langganan',
              value: item.subscriptionNo!),
        if (item.tariffCode != null)
          _InfoRow(label: 'Kode Tarif', value: item.tariffCode!),
        if (item.address != null)
          _InfoRow(
              label: 'Alamat',
              value: item.address!,
              multiLine: true),
        if (item.createdAt != null)
          _InfoRow(
              label: 'Tanggal Tagihan',
              value: _formatDateFull(item.createdAt!)),
      ],
    );
  }

  // ── Payment info card ──────────────────────────────────────────────────────

  Widget _buildPaymentCard(TagihanSampahModel item) {
    return _InfoCard(
      title: 'Informasi Pembayaran',
      titleColor: const Color(0xFF059669),
      rows: [
        if (item.paidAt != null)
          _InfoRow(
              label: 'Tanggal Bayar',
              value: _formatDateFull(item.paidAt!)),
        if (item.paymentId != null)
          _InfoRow(label: 'ID Transaksi', value: item.paymentId!),
      ],
    );
  }

  // ── Void card ──────────────────────────────────────────────────────────────

  Widget _buildVoidCard(TagihanSampahModel item) {
    return _InfoCard(
      title: 'Alasan Pembatalan',
      titleColor: Colors.grey,
      rows: [
        _InfoRow(
            label: 'Keterangan',
            value: item.voidReason!,
            multiLine: true),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat detail.\n${_error ?? ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _loadDetail,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable widgets
// ─────────────────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.rows,
    this.titleColor = RetribusiColors.categorySampah,
  });

  final String title;
  final List<_InfoRow> rows;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
          ),
          const Divider(height: 1),
          ...rows.map((r) => _buildRow(r)),
        ],
      ),
    );
  }

  Widget _buildRow(_InfoRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: row.multiLine
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.label,
                    style: const TextStyle(
                        fontSize: 12,
                        color: RetribusiColors.textSecondary)),
                const SizedBox(height: 4),
                Text(row.value,
                    style: const TextStyle(
                        fontSize: 13,
                        color: RetribusiColors.textPrimary,
                        fontWeight: FontWeight.w500)),
              ],
            )
          : Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(row.label,
                      style: const TextStyle(
                          fontSize: 12,
                          color: RetribusiColors.textSecondary)),
                ),
                Expanded(
                  flex: 6,
                  child: Text(
                    row.value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 13,
                      color: RetribusiColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _InfoRow {
  const _InfoRow({
    required this.label,
    required this.value,
    this.multiLine = false,
  });

  final String label;
  final String value;
  final bool multiLine;
}

String _formatRupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]}.',
      );
  return 'Rp $formatted';
}

String _formatDate(DateTime d) {
  const months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  return '${d.day} ${months[d.month]} ${d.year}';
}

String _formatDateFull(DateTime d) {
  const months = [
    '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${months[d.month]} ${d.year} $h:$m';
}
