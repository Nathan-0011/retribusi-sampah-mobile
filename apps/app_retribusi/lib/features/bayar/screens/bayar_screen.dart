import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/status_chip.dart';

/// Layar bayar — input virtual account / pilih metode pembayaran
class BayarScreen extends StatefulWidget {
  const BayarScreen({super.key});

  @override
  State<BayarScreen> createState() => _BayarScreenState();
}

class _BayarScreenState extends State<BayarScreen> {
  final _vaCtrl = TextEditingController();
  int _selectedMethod = 0;

  static const _methods = [
    _PayMethod(
        icon: Icons.account_balance_rounded,
        label: 'Transfer Bank',
        sub: 'BNI, BRI, Mandiri, BCA'),
    _PayMethod(
        icon: Icons.phone_android_rounded,
        label: 'QRIS',
        sub: 'Semua e-wallet & m-banking'),
    _PayMethod(
        icon: Icons.storefront_rounded,
        label: 'Minimarket',
        sub: 'Indomaret, Alfamart'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 140,
            automaticallyImplyLeading: false,
            backgroundColor: RetribusiColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: RetribusiColors.heroGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bayar Tagihan',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Masukkan nomor tagihan atau scan QR',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            title: const Text(
              'Bayar Tagihan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Input nomor tagihan ─────────────────────────
                  Text(
                    'Nomor Tagihan',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _vaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Masukkan nomor tagihan',
                            prefixIcon: Icon(Icons.tag_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: RetribusiColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Metode pembayaran ───────────────────────────
                  Text(
                    'Metode Pembayaran',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_methods.length, (i) {
                    final method = _methods[i];
                    final isSelected = _selectedMethod == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMethod = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? RetribusiColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? RetribusiColors.primary.withAlpha(20)
                                    : RetribusiColors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                method.icon,
                                color: isSelected
                                    ? RetribusiColors.primary
                                    : RetribusiColors.textSecondary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontSize: 14),
                                  ),
                                  Text(
                                    method.sub,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: RetribusiColors.primary,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 32),

                  // ── Lanjutkan button ────────────────────────────
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: RetribusiColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: RetribusiColors.primary.withAlpha(80),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.payment_rounded,
                                  color: Colors.white, size: 22),
                              const SizedBox(width: 10),
                              Text(
                                'Lanjutkan Pembayaran',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _vaCtrl.dispose();
    super.dispose();
  }
}

class _PayMethod {
  const _PayMethod({
    required this.icon,
    required this.label,
    required this.sub,
  });
  final IconData icon;
  final String label;
  final String sub;
}

/// Mini widget untuk menampilkan status tagihan di screen bayar (jika dari tagihan list)
class BayarStatusCard extends StatelessWidget {
  const BayarStatusCard({
    super.key,
    required this.label,
    required this.nominal,
    required this.status,
    required this.color,
  });

  final String label;
  final String nominal;
  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(nominal,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: RetribusiColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        )),
              ],
            ),
          ),
          StatusChip(label: status, color: color),
        ],
      ),
    );
  }
}
