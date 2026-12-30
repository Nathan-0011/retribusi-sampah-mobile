/// STRUK PEMBAYARAN — Bukti Resmi Retribusi Kebersihan
///
/// Menampilkan struk bergaya thermal printer setelah pembayaran berhasil.
/// Branding: Pemerintah Kabupaten Tapanuli Utara
/// Dipanggil dari success dialog setelah konfirmasi pembayaran.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../tagihan/data/tagihan_model.dart';

// ─── Argument bag ────────────────────────────────────────────────────────────

class StrukPembayaranArgs {
  const StrukPembayaranArgs({
    required this.tagihanArgs,
    required this.referenceNumber,
    required this.paymentMethod,
    required this.paidAt,
    this.paidAmount,
  });

  final TagihanPaymentArgs tagihanArgs;
  final String referenceNumber;
  final String paymentMethod; // 'cash' | 'qris' | 'transfer'
  final DateTime paidAt;
  /// Jumlah yang benar-benar dibayar. Null = lunas penuh.
  final double? paidAmount;
}

// ─── Page ─────────────────────────────────────────────────────────────────────

class StrukPembayaranPage extends StatelessWidget {
  const StrukPembayaranPage({super.key, required this.args});

  final StrukPembayaranArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0E0E0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A3C6B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Bukti Pembayaran',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.tagihan),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Bagikan',
            onPressed: () => _onShare(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: _StrukWidget(args: args),
          ),
        ),
      ),
      bottomNavigationBar: _BottomBar(args: args),
    );
  }

  void _onShare(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur bagikan akan segera tersedia'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ─── Bottom action bar ───────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.args});
  final StrukPembayaranArgs args;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x18000000), blurRadius: 12, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.tagihan),
                icon: const Icon(Icons.list_alt_rounded, size: 18),
                label: const Text('Ke Tagihan'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF1A3C6B)),
                  foregroundColor: const Color(0xFF1A3C6B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home_rounded, size: 18),
                label: const Text('Beranda'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1A3C6B),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Struk widget (kertas thermal) ───────────────────────────────────────────

class _StrukWidget extends StatelessWidget {
  const _StrukWidget({required this.args});

  final StrukPembayaranArgs args;

  static final _fmtCurrency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  static final _fmtDate = DateFormat('dd/MM/yy-HH:mm');

  @override
  Widget build(BuildContext context) {
    final a = args.tagihanArgs;
    final amount = a.jumlah;
    final paidAmt = args.paidAmount ?? amount;
    final sisa = amount - paidAmt;
    final isLunas = sisa <= 0;
    final txTime = _fmtDate.format(args.paidAt);
    final txRef = args.referenceNumber;
    final methodLabel = _methodLabel(args.paymentMethod);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          // ── Serrated top edge ────────────────────────────────────────
          _SerrationEdge(top: true),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // ── HEADER: logo + nama instansi ─────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Teks instansi (kiri)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PEMERINTAH KABUPATEN',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Text(
                            'TAPANULI UTARA',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Badan Pengelola Retribusi\nJl. Sisingamangaraja No. 1\nTarutung, Kab. Tapanuli Utara 22416',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 9,
                              color: Color(0xFF444444),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'NPWP: 00.010.237.3-117.000',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 9,
                              color: Color(0xFF444444),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Logo Kabupaten Tapanuli Utara (kanan)
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: 'https://nos.wjv-1.neo.id/pajak-retribusi-platform/tenants/logos/D7WkYyYZQhGf6qdZdtFoX6MHxLVoXlKD35xBJuCH.jpg',
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const SizedBox(
                          width: 72,
                          height: 72,
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        errorWidget: (_, __, ___) => const _TaputLogo(size: 72),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const _DotDivider(),
                const SizedBox(height: 10),

                // ── INFO KANTOR ──────────────────────────────────────
                const _CenteredMono('KANTOR DINAS KEBERSIHAN', bold: true, fontSize: 10),
                const SizedBox(height: 3),
                const _CenteredMono('JL. SISINGAMANGARAJA, TARUTUNG', fontSize: 9),
                const _CenteredMono('KEC. TARUTUNG, KAB. TAPANULI UTARA', fontSize: 9),
                const _CenteredMono('SUMATERA UTARA 22416', fontSize: 9),

                const SizedBox(height: 10),
                const _DotDivider(),
                const SizedBox(height: 10),

                // ── NOMOR TRANSAKSI ──────────────────────────────────
                _CenteredMono(txTime, fontSize: 10),
                _CenteredMono('NO. TAGIHAN : ${a.billNo}', fontSize: 10, bold: true),

                const SizedBox(height: 10),
                const _DotDivider(),
                const SizedBox(height: 10),

                // ── ITEM ─────────────────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      flex: 6,
                      child: Text(
                        'RETRIBUSI KEBERSIHAN',
                        style: TextStyle(fontFamily: 'Courier', fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '1',
                      style: const TextStyle(fontFamily: 'Courier', fontSize: 10),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: Text(
                        _fmtCurrency.format(amount),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontFamily: 'Courier', fontSize: 10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Periode: ${a.period}',
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 9, color: Color(0xFF666666)),
                ),

                const SizedBox(height: 10),
                const _DashDivider(),
                const SizedBox(height: 6),

                // ── TOTAL PEMBAYARAN RETRIBUSI ────────────────────
                _LabelValue(
                  label: 'TOTAL PEMBAYARAN RETRIBUSI :',

                  value: _fmtCurrency.format(amount),
                  bold: true,
                ),

                const SizedBox(height: 6),
                const _DashDivider(),
                const SizedBox(height: 6),

                // ── METODE BAYAR ─────────────────────────────────────
                _LabelValue(
                  label: '$methodLabel :',
                  value: _fmtCurrency.format(paidAmt),
                  bold: true,
                ),

                const SizedBox(height: 6),
                const _DashDivider(),
                const SizedBox(height: 6),

                // ── STATUS PEMBAYARAN ─────────────────────────────────
                if (isLunas)
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'STATUS :',
                          style: TextStyle(fontFamily: 'Courier', fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '✓ LUNAS',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                else ...
                  [
                    _LabelValue(
                      label: 'TERBAYAR :',
                      value: _fmtCurrency.format(paidAmt),
                      fontSize: 10,
                    ),
                    _LabelValue(
                      label: 'SISA :',
                      value: _fmtCurrency.format(sisa),
                      fontSize: 10,
                      bold: true,
                      color: const Color(0xFFB71C1C),
                    ),
                  ],

                const SizedBox(height: 8),
                const _DotDivider(),
                const SizedBox(height: 8),

                // ── DATA WAJIB RETRIBUSI ──────────────────────────────
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'WAJIB RETRIBUSI : ${a.taxpayerName}',
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 9, color: Color(0xFF333333)),
                  ),
                ),
                if (a.taxpayerNik != null) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'NIK : ${a.taxpayerNik}',
                      style: const TextStyle(fontFamily: 'Courier', fontSize: 9, color: Color(0xFF333333)),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ID REF : ${_maskRef(txRef)}',
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 9, color: Color(0xFF333333)),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'BAYAR VIA $methodLabel',
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 9, color: Color(0xFF333333)),
                  ),
                ),

                const SizedBox(height: 10),
                const _DotDivider(),
                const SizedBox(height: 10),

                // ── FOOTER ───────────────────────────────────────────
                const _CenteredMono('LAYANAN KONSUMEN', bold: true, fontSize: 9),
                const _CenteredMono('TELP (0633) 21234  /  WA 0821-6000-7117', fontSize: 8),
                const _CenteredMono('retribusi@tapanulitara.go.id', fontSize: 8),
                const SizedBox(height: 8),
                const _CenteredMono('TERIMA KASIH ATAS PEMBAYARAN', bold: true, fontSize: 9),
                const _CenteredMono('RETRIBUSI ANDA', bold: true, fontSize: 9),
                const SizedBox(height: 6),
                const _CenteredMono('BUKTI INI SAH SEBAGAI TANDA TERIMA', fontSize: 8),
                const _CenteredMono('PEMBAYARAN RETRIBUSI KEBERSIHAN', fontSize: 8),
                const SizedBox(height: 6),

                // QR / reference
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFCCCCCC)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    txRef,
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 8, color: Color(0xFF888888)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // ── Serrated bottom edge ─────────────────────────────────────
          _SerrationEdge(top: false),
        ],
      ),
    );
  }

  String _methodLabel(String method) {
    switch (method.toLowerCase()) {
      case 'qris':   return 'QRIS';
      case 'cash':   return 'TUNAI';
      case 'transfer':
      case 'va':     return 'TRANSFER';
      default:       return method.toUpperCase();
    }
  }

  String _maskRef(String ref) {
    if (ref.length <= 8) return ref;
    return '${ref.substring(0, 4)}...${ref.substring(ref.length - 6)}';
  }
}

// ─── Logo Kabupaten Tapanuli Utara ────────────────────────────────────────────

class _TaputLogo extends StatelessWidget {
  const _TaputLogo({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TaputLogoPainter(),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bintang emas
              Icon(Icons.star_rounded, size: size * 0.22, color: const Color(0xFFFFD700)),
              const SizedBox(height: 1),
              // Singkatan
              Text(
                'TAPUT',
                style: TextStyle(
                  fontSize: size * 0.11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.8,
                  shadows: const [Shadow(color: Color(0xFF000000), blurRadius: 2)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaputLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.48;

    // Lingkaran luar (emas)
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()..color = const Color(0xFFB8960C),
    );

    // Lingkaran dalam (biru tua)
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.88,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF1E5BA8), Color(0xFF0D3B7A)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.88)),
    );

    // Gorga (garis hias Batak — 3 band horizontal)
    final bandPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.35)
      ..strokeWidth = size.height * 0.045
      ..style = PaintingStyle.stroke;

    for (int i = -1; i <= 1; i++) {
      final y = cy + i * size.height * 0.13;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.65),
        3.14 * 0.1 + i * 0.1,
        3.14 * 0.8,
        false,
        bandPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Helper widgets ───────────────────────────────────────────────────────────

class _CenteredMono extends StatelessWidget {
  const _CenteredMono(this.text, {this.bold = false, this.fontSize = 10});
  final String text;
  final bool bold;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Courier',
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          letterSpacing: 0.3,
        ),
      );
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value, this.bold = false, this.fontSize = 10, this.color});
  final String label;
  final String value;
  final bool bold;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Courier',
              fontSize: fontSize,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      );
}

/// Garis titik-titik (-----------)
class _DotDivider extends StatelessWidget {
  const _DotDivider();

  @override
  Widget build(BuildContext context) => const Text(
        '- - - - - - - - - - - - - - - - - - - - - - -',
        style: TextStyle(fontFamily: 'Courier', fontSize: 9, color: Color(0xFFAAAAAA), letterSpacing: 1),
        maxLines: 1,
        overflow: TextOverflow.clip,
      );
}

/// Garis solid (────────────────)
class _DashDivider extends StatelessWidget {
  const _DashDivider();

  @override
  Widget build(BuildContext context) => const Divider(
        color: Color(0xFFCCCCCC),
        thickness: 0.8,
        height: 1,
      );
}

/// Tepi bergerigi seperti kertas thermal
class _SerrationEdge extends StatelessWidget {
  const _SerrationEdge({required this.top});
  final bool top;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 10,
        child: CustomPaint(
          painter: _SerrationPainter(top: top),
          child: const SizedBox.expand(),
        ),
      );
}

class _SerrationPainter extends CustomPainter {
  const _SerrationPainter({required this.top});
  final bool top;

  @override
  void paint(Canvas canvas, Size size) {
    const toothWidth = 10.0;
    final toothHeight = size.height;
    final paint = Paint()..color = const Color(0xFFE0E0E0);
    final path = Path();

    if (top) {
      path.moveTo(0, 0);
      for (double x = 0; x < size.width; x += toothWidth) {
        path.lineTo(x + toothWidth / 2, toothHeight);
        path.lineTo(x + toothWidth, 0);
      }
      path.lineTo(size.width, 0);
      path.close();
    } else {
      path.moveTo(0, size.height);
      for (double x = 0; x < size.width; x += toothWidth) {
        path.lineTo(x + toothWidth / 2, 0);
        path.lineTo(x + toothWidth, size.height);
      }
      path.lineTo(size.width, size.height);
      path.close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
