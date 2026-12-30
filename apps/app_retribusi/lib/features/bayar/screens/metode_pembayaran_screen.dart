import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../../../router/app_router.dart';

/// Halaman pilih metode pembayaran setelah user memilih tagihan dari QR sheet.
/// Menerima [TagihanItem] sebagai argument dari Navigator.
class MetodePembayaranScreen extends StatefulWidget {
  const MetodePembayaranScreen({super.key, required this.tagihan});

  final TagihanItem tagihan;

  @override
  State<MetodePembayaranScreen> createState() => _MetodePembayaranScreenState();
}

class _MetodePembayaranScreenState extends State<MetodePembayaranScreen> {
  int _selectedMethod = -1;

  static String _formatTotal(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp ${buf.toString()}';
  }

  static const _methods = [
    _PayMethod(
      icon: Icons.account_balance_rounded,
      label: 'Virtual Account',
      sub: 'Pembayaran melalui Teller, ATM, dan Mobile Banking Bank Sumut',
      color: Color(0xFF0D47A1),
    ),
    _PayMethod(
      icon: Icons.swap_horiz_rounded,
      label: 'Transfer via Bank Lain',
      sub: 'Transfer antar bank (BNI, BRI, Mandiri, BCA, dll) + biaya Rp 2.000',
      color: Color(0xFF1565C0),
    ),
    _PayMethod(
      icon: Icons.qr_code_scanner_rounded,
      label: 'QRIS',
      sub: 'Semua e-wallet & mobile banking',
      color: Color(0xFF00897B),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 160,
            backgroundColor: RetribusiColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                    gradient: RetribusiColors.heroGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        20, kToolbarHeight + 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih Metode Pembayaran',
                          style:
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih metode yang ingin digunakan',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            title: const Text(
              'Metode Pembayaran',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),

          // ── Tagihan card ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(16),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tagihan yang dibayar',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6C757D),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.tagihan.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: RetribusiColors.textPrimary,
                                ),
                              ),
                              if (widget.tagihan.description.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  widget.tagihan.description,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6C757D)),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                widget.tagihan.dueDateLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: widget.tagihan.isOverdue
                                      ? const Color(0xFFDC3545)
                                      : const Color(0xFF6C757D),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          widget.tagihan.formattedAmount,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: RetribusiColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Section header ────────────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Text(
                'Metode Pembayaran',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ),
          ),

          // ── Payment method list ───────────────────────────────────────
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final method = _methods[index];
                final isSelected = _selectedMethod == index;
                return _MethodTile(
                  method: method,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedMethod = index),
                );
              },
              childCount: _methods.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),

      // ── Bottom action bar ─────────────────────────────────────────────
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_selectedMethod >= 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Pembayaran',
                      style: TextStyle(
                          fontSize: 13, color: Color(0xFF6C757D)),
                    ),
                    Text(
                      _selectedMethod == 1
                          ? _formatTotal(widget.tagihan.amount + 2000)
                          : widget.tagihan.formattedAmount,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: RetribusiColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (_selectedMethod == 1)
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '(termasuk biaya transfer Rp 2.000)',
                        style: TextStyle(
                            fontSize: 11, color: Color(0xFF6C757D)),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedMethod < 0
                      ? null
                      : () {
                          final label = _methods[_selectedMethod].label;
                          if (label == 'QRIS') {
                            Navigator.of(context).pushNamed(
                              AppRouter.bayarQris,
                              arguments: widget.tagihan,
                            );
                          } else {
                            Navigator.of(context).pushNamed(
                              AppRouter.bayarVa,
                              arguments: {
                                'tagihan': widget.tagihan,
                                'withAdminFee': label == 'Transfer via Bank Lain',
                                'metode': label,
                              },
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RetribusiColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE9ECEF),
                    disabledForegroundColor: const Color(0xFF9EA7AD),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _selectedMethod < 0
                        ? 'Pilih Metode Pembayaran'
                        : 'Bayar dengan ${_methods[_selectedMethod].label}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Method Tile ──────────────────────────────────────────────────────────────

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final _PayMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? RetribusiColors.primary.withAlpha(8)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? RetribusiColors.primary
                : const Color(0xFFE9ECEF),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: method.color.withAlpha(18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(method.icon, color: method.color, size: 22),
            ),
            const SizedBox(width: 14),
            // Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: RetribusiColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    method.sub,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6C757D),
                    ),
                  ),
                ],
              ),
            ),
            // Radio
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? RetribusiColors.primary
                      : const Color(0xFFADB5BD),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: RetribusiColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data class ───────────────────────────────────────────────────────────────

class _PayMethod {
  const _PayMethod({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Color color;
}
