import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/kwitansi_pdf.dart';
import '../../dashboard/models/tagihan_summary.dart';

/// Halaman detail pembayaran (riwayat) sewa aset.
/// Menampilkan detail tagihan LUNAS + kwitansi PDF + cetak.
/// Menerima [TagihanItem] via GoRouter extra.
class PembayaranDetailScreen extends StatefulWidget {
  const PembayaranDetailScreen({
    super.key,
    required this.tagihan,
  });

  final TagihanItem tagihan;

  @override
  State<PembayaranDetailScreen> createState() => _PembayaranDetailScreenState();
}

class _PembayaranDetailScreenState extends State<PembayaranDetailScreen> {
  bool _isPrinting = false;

  // Karena data API tidak menyimpan waktu bayar / nomor referensi di TagihanItem,
  // kita tampilkan informasi yang tersedia dari model.
  String get _tanggalBayar {
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID').format(widget.tagihan.dueDate);
    } catch (_) {
      return '-';
    }
  }

  Future<void> _download() async {
    setState(() => _isPrinting = true);
    try {
      final doc = await KwitansiPdf.build(
        nomorReferensi: widget.tagihan.id,
        namaTagihan: widget.tagihan.title,
        keterangan: widget.tagihan.description,
        jumlah: widget.tagihan.formattedAmount,
        metodePembayaran: '-',
        tanggalPembayaran: _tanggalBayar,
        namaPembayar: '-',
      );
      final bytes = await doc.save();

      if (!mounted) return;

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'bukti_bayar_${widget.tagihan.id}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagihan = widget.tagihan;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: RetribusiColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Detail Pembayaran',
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
              // ── Status badge ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF22C55E).withAlpha(60), width: 1),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Color(0xFF22C55E), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'LUNAS',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFF22C55E),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Detail card ───────────────────────────────────────────
              Container(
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
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      decoration: const BoxDecoration(
                        color: Color(0xFF0EA5E9),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: const Text(
                        'DETAIL TAGIHAN',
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
                          _DetailRow(label: 'ID Tagihan', value: tagihan.id),
                          _DetailRow(
                              label: 'Nama Tagihan', value: tagihan.title),
                          if (tagihan.description.isNotEmpty)
                            _DetailRow(
                                label: 'Keterangan',
                                value: tagihan.description),
                          _DetailRow(
                              label: 'Kategori', value: tagihan.category),
                          _DetailRow(
                              label: 'Tanggal Jatuh Tempo',
                              value: _tanggalBayar),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Jumlah Dibayar',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: RetribusiColors.textPrimary,
                                ),
                              ),
                              Text(
                                tagihan.formattedAmount,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  color: Color(0xFF0EA5E9),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Action buttons ────────────────────────────────────────
              if (_isPrinting)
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
                      backgroundColor: const Color(0xFF0EA5E9),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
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
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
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
