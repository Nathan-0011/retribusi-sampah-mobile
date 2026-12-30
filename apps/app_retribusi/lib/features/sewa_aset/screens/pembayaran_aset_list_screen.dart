import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../repositories/sewa_aset_bill_repository.dart';
import '../../../router/app_router.dart';

/// Riwayat pembayaran (tagihan PAID) sewa aset daerah.
/// Route: /sewa-aset/pembayaran
class PembayaranAsetListScreen extends StatefulWidget {
  const PembayaranAsetListScreen({super.key});

  @override
  State<PembayaranAsetListScreen> createState() =>
      _PembayaranAsetListScreenState();
}

class _PembayaranAsetListScreenState extends State<PembayaranAsetListScreen> {
  final _repo = SewaAsetBillRepository();

  List<TagihanItem> _items = [];
  int _total = 0;
  bool _isLoading = true;
  String? _error;
  int? _selectedYear; // null = semua tahun

  static const _accent = Color(0xFF0EA5E9); // biru langit pembayaran

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await _repo.getMyAssetBills(limit: 20, status: 'paid');
      if (!mounted) return;
      setState(() {
        _items = result.items;
        _total = result.total;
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

  List<int> get _years {
    final years = _items.map((i) => i.dueDate.year).toSet().toList();
    years.sort((a, b) => b.compareTo(a));
    return years;
  }

  List<TagihanItem> get _filtered {
    if (_selectedYear == null) return _items;
    return _items.where((i) => i.dueDate.year == _selectedYear).toList();
  }

  int get _totalPaid =>
      _filtered.fold(0, (sum, t) => sum + t.amount);

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: RefreshIndicator(
          onRefresh: _load,
          color: _accent,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(context),
              if (!_isLoading && _years.isNotEmpty)
                SliverToBoxAdapter(child: _buildYearFilter()),
              if (!_isLoading && filtered.isNotEmpty)
                SliverToBoxAdapter(child: _buildSummaryCard()),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: _accent),
                  ),
                )
              else if (_error != null)
                SliverFillRemaining(child: _buildError())
              else if (filtered.isEmpty)
                SliverFillRemaining(child: _buildEmpty())
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _PembayaranAsetCard(
                        item: filtered[i],
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRouter.sewaAsetPembayaranDetail,
                          arguments: filtered[i],
                        ),
                      ),
                      childCount: filtered.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── App Bar ──────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: _accent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0284C7), Color(0xFF0EA5E9), Color(0xFF38BDF8)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Pembayaran',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isLoading ? '…' : '$_total pembayaran',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Riwayat Pembayaran',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }

  // ── Summary card ─────────────────────────────────────────────────────────────

  Widget _buildSummaryCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet_rounded,
              color: Colors.white, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Dibayar',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                _formatRupiah(_totalPaid),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Transaksi',
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(
                '${_filtered.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Year filter ───────────────────────────────────────────────────────────────

  Widget _buildYearFilter() {
    return SizedBox(
      height: 52,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Semua'),
              selected: _selectedYear == null,
              selectedColor: _accent,
              labelStyle: TextStyle(
                color: _selectedYear == null
                    ? Colors.white
                    : RetribusiColors.textPrimary,
                fontSize: 12,
                fontWeight: _selectedYear == null
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
              onSelected: (_) => setState(() => _selectedYear = null),
            ),
          ),
          ..._years.map((y) {
            final selected = _selectedYear == y;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('$y'),
                selected: selected,
                selectedColor: _accent,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : RetribusiColors.textPrimary,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                onSelected: (_) => setState(() => _selectedYear = y),
              ),
            );
          }),
        ],
      ),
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
              'Gagal memuat riwayat pembayaran.\n${_error ?? ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: RetribusiColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_wallet_outlined,
                color: Colors.grey.shade400, size: 56),
            const SizedBox(height: 16),
            Text(
              _selectedYear == null
                  ? 'Belum ada riwayat pembayaran sewa aset.'
                  : 'Tidak ada pembayaran pada tahun $_selectedYear.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card pembayaran
// ─────────────────────────────────────────────────────────────────────────────
class _PembayaranAsetCard extends StatelessWidget {
  const _PembayaranAsetCard({required this.item, this.onTap});
  final TagihanItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF059669);
    const accentBg = Color(0xFFD1FAE5);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon check
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: RetribusiColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accentBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'LUNAS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded,
                              size: 11,
                              color: RetribusiColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            _formatTanggal(item.dueDate),
                            style: const TextStyle(
                              fontSize: 11,
                              color: RetribusiColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        item.formattedAmount,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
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
      ),
    );
  }

  String _formatTanggal(DateTime d) {
    const bulan = [
      '',
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${d.day} ${bulan[d.month]} ${d.year}';
  }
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
