import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/kwitansi_pdf.dart';
import '../models/tagihan_sampah_model.dart';
import '../repositories/retribusi_sampah_repository.dart';

/// Detail pembayaran (tagihan PAID) retribusi sampah.
/// Route: /retribusi-sampah/pembayaran/detail
/// Arguments: TagihanSampahModel
class PembayaranSampahDetailScreen extends StatefulWidget {
  const PembayaranSampahDetailScreen({super.key, required this.tagihan});

  final TagihanSampahModel tagihan;

  @override
  State<PembayaranSampahDetailScreen> createState() =>
      _PembayaranSampahDetailScreenState();
}

class _PembayaranSampahDetailScreenState
    extends State<PembayaranSampahDetailScreen> {
  final _repo = RetribusiSampahRepository();

  TagihanSampahModel? _detail;
  bool _isLoading = true;
  String? _error;
  bool _isPrinting = false;

  static const _accent = RetribusiColors.categorySampah;
  static const _green = Color(0xFF059669);

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _download() async {
    final item = _detail ?? widget.tagihan;
    setState(() => _isPrinting = true);
    try {
      final doc = await KwitansiPdf.build(
        nomorReferensi: item.paymentId ?? item.billNo,
        namaTagihan: 'Tagihan Retribusi Sampah',
        keterangan: 'Periode ${item.periodFormatted}',
        jumlah: _formatRupiah(item.amount.toInt()),
        metodePembayaran: '-',
        tanggalPembayaran:
            item.paidAt != null ? _formatDateFull(item.paidAt!) : '-',
        namaPembayar: '-',
      );
      final bytes = await doc.save();
      if (!mounted) return;
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'bukti_bayar_${item.billNo}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal mengunduh: $e'),
            backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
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
                      _buildSuccessCard(item),
                      const SizedBox(height: 16),
                      _buildBillInfoCard(item),
                      const SizedBox(height: 16),
                      _buildPaymentInfoCard(item),
                      const SizedBox(height: 24),
                      if (_isPrinting)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(
                                color: Color(0xFF059669)),
                          ),
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.download_rounded),
                            label: const Text('Download Bukti Bayar PDF'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            onPressed: _download,
                          ),
                        ),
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
                Color(0xFFF59E0B),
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
                    'Detail Pembayaran',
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
        'Detail Pembayaran',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }

  // ── Success card ───────────────────────────────────────────────────────────

  Widget _buildSuccessCard(TagihanSampahModel item) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF059669), Color(0xFF10B981)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PEMBAYARAN BERHASIL',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatRupiah(item.amount.toInt()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (item.paidAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatDateFull(item.paidAt!),
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Bill info card ─────────────────────────────────────────────────────────

  Widget _buildBillInfoCard(TagihanSampahModel item) {
    return _InfoCard(
      title: 'Informasi Tagihan',
      rows: [
        _InfoRow(label: 'Nomor Tagihan', value: item.billNo),
        _InfoRow(label: 'Periode', value: item.periodFormatted),
        _InfoRow(
            label: 'Jatuh Tempo', value: _formatDate(item.dueDate)),
        if (item.subscriptionNo != null)
          _InfoRow(
              label: 'No. Langganan', value: item.subscriptionNo!),
        if (item.tariffCode != null)
          _InfoRow(label: 'Kode Tarif', value: item.tariffCode!),
        if (item.address != null)
          _InfoRow(
              label: 'Alamat', value: item.address!, multiLine: true),
      ],
    );
  }

  // ── Payment info card ──────────────────────────────────────────────────────

  Widget _buildPaymentInfoCard(TagihanSampahModel item) {
    return _InfoCard(
      title: 'Informasi Pembayaran',
      titleColor: _green,
      rows: [
        _InfoRow(label: 'Status', value: 'Lunas'),
        if (item.paidAt != null)
          _InfoRow(
              label: 'Tanggal Bayar',
              value: _formatDateFull(item.paidAt!)),
        if (item.paymentId != null)
          _InfoRow(label: 'ID Transaksi', value: item.paymentId!),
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
