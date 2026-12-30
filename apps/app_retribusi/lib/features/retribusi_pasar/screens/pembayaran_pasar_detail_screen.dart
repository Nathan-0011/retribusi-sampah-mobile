import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/kwitansi_pdf.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/pasar_bill_model.dart';

/// Detail pembayaran retribusi pasar (tagihan sudah LUNAS).
/// Route: /retribusi-pasar/pembayaran/detail
/// Arguments: PasarBillModel
class PembayaranPasarDetailScreen extends StatefulWidget {
  const PembayaranPasarDetailScreen({super.key, required this.bill});

  final PasarBillModel bill;

  @override
  State<PembayaranPasarDetailScreen> createState() =>
      _PembayaranPasarDetailScreenState();
}

class _PembayaranPasarDetailScreenState
    extends State<PembayaranPasarDetailScreen> {
  bool _isPrinting = false;

  static const _accent = Color(0xFF059669);
  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF065F46), Color(0xFF059669), Color(0xFF34D399)],
  );

  Future<void> _downloadPdf() async {
    setState(() => _isPrinting = true);
    try {
      final bill = widget.bill;
      final doc = await KwitansiPdf.build(
        nomorReferensi: bill.billId,
        namaTagihan: 'Retribusi Pasar - ${bill.stallName}',
        keterangan: '${bill.stallTypeLabel} · ${bill.periodFormatted}',
        jumlah: bill.formattedAmount,
        metodePembayaran: bill.paymentMethod ?? '-',
        tanggalPembayaran: _formatDate(bill.paidAt),
        namaPembayar: '-',
      );
      final bytes = await doc.save();
      if (!mounted) return;
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'kwitansi_${bill.billId}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bill = widget.bill;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context, bill),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ── LUNAS status badge ────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: _accent.withAlpha(15),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: _accent.withAlpha(60)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: _accent, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'LUNAS',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: _accent,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Informasi Pembayaran ─────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _CardHeader(
                            title: 'Informasi Pembayaran',
                            icon: Icons.payments_rounded,
                            accent: _accent,
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            label: 'Jumlah Bayar',
                            value: bill.formattedAmount,
                            isBold: true,
                            valueColor: _accent,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Tgl Dibayar',
                            value: _formatDate(bill.paidAt),
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Metode Bayar',
                            value: bill.paymentMethod ?? '-',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Informasi Tagihan ─────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _CardHeader(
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
                          _InfoRow(
                            label: 'No. SIP',
                            value: bill.sipNumber,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Periode',
                            value: bill.periodFormatted,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Jatuh Tempo',
                            value: bill.dueDateLabel,
                          ),
                          const Divider(),
                          _InfoRow(
                            label: 'Jumlah Tagihan',
                            value: bill.formattedAmount,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Informasi Lapak ───────────────────────────────────
                    SurfaceCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _CardHeader(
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
                          _InfoRow(
                            label: 'Pasar',
                            value: bill.marketName,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),

        // ── Bottom: Download PDF ─────────────────────────────────────────
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: _isPrinting
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF065F46), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _accent.withAlpha(80),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _downloadPdf,
                        borderRadius: BorderRadius.circular(16),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.download_rounded,
                                color: Colors.white, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Download Bukti Bayar PDF',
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

  Widget _buildAppBar(BuildContext context, PasarBillModel bill) {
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
        'Detail Pembayaran',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
