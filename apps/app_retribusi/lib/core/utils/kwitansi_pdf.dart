import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates a PDF kwitansi (receipt) for retribusi payment.
class KwitansiPdf {
  static Future<pw.Document> build({
    required String nomorReferensi,
    required String namaTagihan,
    required String keterangan,
    required String jumlah,
    required String metodePembayaran,
    required String tanggalPembayaran,
    required String namaPembayar,
    String instansi = 'Pemerintah Kabupaten Tapanuli Utara',
    String unitKerja = 'Badan Keuangan dan Aset Daerah (BKAD)',
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    instansi.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    unitKerja,
                    style: const pw.TextStyle(fontSize: 9),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ),
            pw.Divider(thickness: 1.5),
            pw.Center(
              child: pw.Text(
                'KWITANSI PEMBAYARAN RETRIBUSI',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 12),

            // ── Info rows ─────────────────────────────────────────────
            _row('No. Referensi', nomorReferensi),
            _row('Tanggal Bayar', tanggalPembayaran),
            _row('Nama Pembayar', namaPembayar),
            pw.Divider(thickness: 0.5),
            _row('Uraian', namaTagihan),
            if (keterangan.isNotEmpty) _row('Keterangan', keterangan),
            _row('Metode Bayar', metodePembayaran),
            pw.Divider(thickness: 1),

            // ── Total ─────────────────────────────────────────────────
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL DIBAYAR',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  jumlah,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // ── Signature area ────────────────────────────────────────
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  children: [
                    pw.Text('Pembayar', style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 48),
                    pw.Text('(___________________)',
                        style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Bendahara Penerimaan',
                        style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 48),
                    pw.Text('(___________________)',
                        style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ],
            ),
            pw.Spacer(),

            // ── Footer ────────────────────────────────────────────────
            pw.Divider(thickness: 0.5),
            pw.Center(
              child: pw.Text(
                'Kwitansi ini dibuat secara elektronik dan sah tanpa tanda tangan basah.',
                style: const pw.TextStyle(fontSize: 7),
                textAlign: pw.TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );

    return doc;
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 110,
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
          ),
          pw.Text(': ', style: const pw.TextStyle(fontSize: 9)),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
