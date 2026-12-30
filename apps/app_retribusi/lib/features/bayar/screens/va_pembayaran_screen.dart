import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../../../router/app_router.dart';

/// Halaman instruksi pembayaran Virtual Account / Transfer via Bank Lain.
/// Menerima: tagihan, withAdminFee, metode (via Navigator arguments).
class VaPembayaranScreen extends StatefulWidget {
  const VaPembayaranScreen({
    super.key,
    required this.tagihan,
    required this.withAdminFee,
    required this.metode,
  });

  final TagihanItem tagihan;
  final bool withAdminFee;
  final String metode;

  @override
  State<VaPembayaranScreen> createState() => _VaPembayaranScreenState();
}

class _VaPembayaranScreenState extends State<VaPembayaranScreen> {
  late final String _nomorVa;
  static const int _adminFee = 2000;

  int get _totalBayar =>
      widget.tagihan.amount + (widget.withAdminFee ? _adminFee : 0);

  @override
  void initState() {
    super.initState();
    _nomorVa = _generateVa(widget.tagihan.id);
  }

  /// Generate 16-digit VA: prefix Bank Sumut 1145 + 12 derivasi dari bill id
  static String _generateVa(String billId) {
    final rand = Random(billId.hashCode.abs());
    final suffix = List.generate(12, (_) => rand.nextInt(10)).join();
    return '1145$suffix';
  }

  String _formatRupiah(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp ${buf.toString()}';
  }

  void _copyVa() {
    Clipboard.setData(ClipboardData(text: _nomorVa));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nomor VA berhasil disalin'),
        duration: Duration(seconds: 2),
        backgroundColor: Color(0xFF0D47A1),
      ),
    );
  }

  void _konfirmasi() {
    Navigator.of(context).pushNamed(
      AppRouter.bayarBerhasil,
      arguments: {
        'tagihan': widget.tagihan,
        'metode': widget.metode,
        'nomorReferensi': _nomorVa,
        'totalBayar': _totalBayar,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D47A1),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            widget.withAdminFee ? 'Transfer via Bank Lain' : 'Virtual Account',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          centerTitle: true,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Bank Sumut header ─────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bank Sumut',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'PT Bank Pembangunan Daerah Sumatera Utara',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── VA Number card ────────────────────────────────────────
              _SectionCard(
                title: 'Nomor Virtual Account',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _nomorVa,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0D47A1),
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: const Text('Salin'),
                          onPressed: _copyVa,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF0D47A1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 13, color: Color(0xFF6C757D)),
                        const SizedBox(width: 4),
                        Text(
                          'Atas nama: PEMDA KAB. TAPANULI UTARA',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6C757D),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Rincian pembayaran ────────────────────────────────────
              _SectionCard(
                title: 'Rincian Pembayaran',
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Nama Tagihan',
                      value: widget.tagihan.title,
                    ),
                    if (widget.tagihan.description.isNotEmpty)
                      _InfoRow(
                        label: 'Keterangan',
                        value: widget.tagihan.description,
                      ),
                    _InfoRow(
                      label: 'Jumlah Tagihan',
                      value: widget.tagihan.formattedAmount,
                    ),
                    if (widget.withAdminFee) ...[
                      _InfoRow(
                        label: 'Biaya Transfer',
                        value: _formatRupiah(_adminFee),
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total yang Harus Dibayar',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: RetribusiColors.textPrimary,
                            ),
                          ),
                          Text(
                            _formatRupiah(_totalBayar),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Color(0xFF0D47A1),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total yang Harus Dibayar',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: RetribusiColors.textPrimary,
                            ),
                          ),
                          Text(
                            _formatRupiah(_totalBayar),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Color(0xFF0D47A1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Cara pembayaran ───────────────────────────────────────
              _SectionCard(
                title: widget.withAdminFee
                    ? 'Cara Pembayaran via Transfer'
                    : 'Cara Pembayaran',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildInstructions(widget.withAdminFee),
                ),
              ),
              const SizedBox(height: 12),

              // ── Masa berlaku ──────────────────────────────────────────
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFD700), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 18, color: Color(0xFF856404)),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Nomor VA ini berlaku selama 24 jam. Bayar sebelum masa berlaku habis.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF856404),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: ElevatedButton(
              onPressed: _konfirmasi,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text(
                'Saya Sudah Membayar',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildInstructions(bool isTransfer) {
    final steps = isTransfer
        ? [
            'Login ke mobile banking / internet banking bank Anda.',
            'Pilih menu Transfer Antar Bank.',
            'Masukkan kode bank Bank Sumut (1145) diikuti nomor VA di atas.',
            'Masukkan nominal sesuai "Total yang Harus Dibayar" (termasuk biaya transfer).',
            'Periksa nama penerima: PEMDA KAB. TAPANULI UTARA.',
            'Konfirmasi dan selesaikan transfer.',
          ]
        : [
            'Melalui ATM: Pilih Pembayaran → Virtual Account → masukkan nomor VA.',
            'Melalui Teller: Kunjungi kantor Bank Sumut terdekat dengan nomor VA.',
            'Melalui Mobile Banking Bank Sumut: Pilih Bayar → Virtual Account.',
            'Masukkan nominal sesuai "Total yang Harus Dibayar".',
            'Simpan bukti pembayaran sebagai referensi.',
          ];

    return steps.asMap().entries.map((e) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 1),
              decoration: const BoxDecoration(
                color: Color(0xFF0D47A1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${e.key + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                e.value,
                style: const TextStyle(
                  fontSize: 12,
                  color: RetribusiColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6C757D),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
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
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6C757D)),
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
