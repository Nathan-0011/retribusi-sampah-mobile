import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/kwitansi_pdf.dart';
import '../../dashboard/models/tagihan_summary.dart';

/// Halaman konfirmasi pembayaran berhasil.
/// Menerima argument berupa Map {'tagihan': TagihanItem, 'metode': String}
/// via GoRouter extra.
class BayarBerhasilScreen extends StatefulWidget {
  const BayarBerhasilScreen({
    super.key,
    required this.tagihan,
    required this.metode,
    this.nomorReferensiOverride,
    this.totalBayar,
  });

  final TagihanItem tagihan;
  final String metode;
  final String? nomorReferensiOverride;
  final int? totalBayar;

  @override
  State<BayarBerhasilScreen> createState() => _BayarBerhasilScreenState();
}

class _BayarBerhasilScreenState extends State<BayarBerhasilScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;
  late final String _nomorReferensi;
  late final DateTime _waktuBayar;
  bool _isDownloading = false;

  String get _formattedTotal {
    final total = widget.totalBayar ?? widget.tagihan.amount;
    final s = total.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp ${buf.toString()}';
  }

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut);
    _animCtrl.forward();

    // Generate nomor referensi
    final rand = Random();
    _nomorReferensi = widget.nomorReferensiOverride ??
        'TXN${DateFormat('yyyyMMdd').format(DateTime.now())}${rand.nextInt(900000) + 100000}';
    _waktuBayar = DateTime.now();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String get _formattedWaktu =>
      DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(_waktuBayar);

  Future<void> _download() async {
    setState(() => _isDownloading = true);
    try {
      final doc = await KwitansiPdf.build(
        nomorReferensi: _nomorReferensi,
        namaTagihan: widget.tagihan.title,
        keterangan: widget.tagihan.description,
        jumlah: _formattedTotal,
        metodePembayaran: widget.metode,
        tanggalPembayaran: _formattedWaktu,
        namaPembayar: '-',
      );
      final bytes = await doc.save();

      if (!mounted) return;

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'bukti_bayar_$_nomorReferensi.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded,
                color: RetribusiColors.textPrimary),
            onPressed: () {
              // Pop back to root (dashboard) — remove all bayar/tagihan stack
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          title: const Text(
            'Pembayaran Berhasil',
            style: TextStyle(
              color: RetribusiColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Success icon ──────────────────────────────────────────
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF22C55E),
                    size: 60,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pembayaran Berhasil!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF22C55E),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Terima kasih, pembayaran Anda telah diterima.',
                style: TextStyle(fontSize: 13, color: Color(0xFF6C757D)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // ── Receipt card ──────────────────────────────────────────
              _ReceiptCard(
                nomorReferensi: _nomorReferensi,
                tagihan: widget.tagihan,
                metode: widget.metode,
                waktuBayar: _formattedWaktu,
                totalFormatted: _formattedTotal,
              ),
              const SizedBox(height: 24),

              // ── Action buttons ────────────────────────────────────────
              if (_isDownloading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Download Bukti Bayar PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: RetribusiColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: _download,
                  ),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text(
                  'Kembali ke Beranda',
                  style: TextStyle(color: Color(0xFF6C757D)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Receipt card widget ───────────────────────────────────────────────────────

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.nomorReferensi,
    required this.tagihan,
    required this.metode,
    required this.waktuBayar,
    required this.totalFormatted,
  });

  final String nomorReferensi;
  final TagihanItem tagihan;
  final String metode;
  final String waktuBayar;
  final String totalFormatted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header band
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF22C55E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: const Text(
              'KWITANSI PEMBAYARAN',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                letterSpacing: 1,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _ReceiptRow(label: 'No. Referensi', value: nomorReferensi),
                _ReceiptRow(label: 'Waktu Bayar', value: waktuBayar),
                const Divider(height: 20),
                _ReceiptRow(label: 'Tagihan', value: tagihan.title),
                if (tagihan.description.isNotEmpty)
                  _ReceiptRow(label: 'Keterangan', value: tagihan.description),
                _ReceiptRow(label: 'Metode', value: metode),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Dibayar',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: RetribusiColors.textPrimary,
                      ),
                    ),
                    Text(
                      totalFormatted,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: Color(0xFF22C55E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});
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
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6C757D),
              ),
            ),
          ),
          const Text(': ', style: TextStyle(color: Color(0xFF6C757D))),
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
