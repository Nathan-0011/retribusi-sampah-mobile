import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/tagihan_sampah_model.dart';
import '../repositories/retribusi_sampah_repository.dart';
import '../../../router/app_router.dart';

/// Daftar pembayaran (tagihan PAID) retribusi sampah.
/// Route: /retribusi-sampah/pembayaran
class PembayaranSampahListScreen extends StatefulWidget {
  const PembayaranSampahListScreen({super.key});

  @override
  State<PembayaranSampahListScreen> createState() =>
      _PembayaranSampahListScreenState();
}

class _PembayaranSampahListScreenState
    extends State<PembayaranSampahListScreen> {
  final _repo = RetribusiSampahRepository();

  List<TagihanSampahModel> _items = [];
  int _total = 0;
  bool _isLoading = true;
  String? _error;
  String? _selectedPeriod; // null = semua

  static const _accent = RetribusiColors.categorySampah;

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
      final result = await _repo.getTagihanSampah(
        status: 'PAID',
        perPage: 50,
      );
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

  // ── derived periods for filter ─────────────────────────────────────────────

  List<String> get _periods {
    final periods = _items.map((i) => i.period).toSet().toList();
    periods.sort((a, b) => b.compareTo(a));
    return periods;
  }

  List<TagihanSampahModel> get _filtered {
    if (_selectedPeriod == null) return _items;
    return _items.where((i) => i.period == _selectedPeriod).toList();
  }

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
              if (!_isLoading && _periods.isNotEmpty)
                SliverToBoxAdapter(child: _buildPeriodFilter()),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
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
                      (context, i) => _PembayaranCard(
                        item: filtered[i],
                        onTap: () => _openDetail(filtered[i]),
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
      expandedHeight: 120,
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
                    'Riwayat Pembayaran',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _isLoading ? '…' : '$_total pembayaran',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13),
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
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }

  // ── Period filter ─────────────────────────────────────────────────────────

  Widget _buildPeriodFilter() {
    return SizedBox(
      height: 52,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        scrollDirection: Axis.horizontal,
        children: [
          // "Semua" chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Semua'),
              selected: _selectedPeriod == null,
              selectedColor: _accent,
              labelStyle: TextStyle(
                color: _selectedPeriod == null
                    ? Colors.white
                    : RetribusiColors.textPrimary,
                fontSize: 12,
                fontWeight: _selectedPeriod == null
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
              onSelected: (_) {
                if (_selectedPeriod != null) {
                  setState(() => _selectedPeriod = null);
                }
              },
            ),
          ),
          ..._periods.map((p) {
            final selected = _selectedPeriod == p;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_periodLabel(p)),
                selected: selected,
                selectedColor: _accent,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : RetribusiColors.textPrimary,
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                ),
                onSelected: (_) {
                  if (_selectedPeriod != p) {
                    setState(() => _selectedPeriod = p);
                  }
                },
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
              'Gagal memuat pembayaran.\n${_error ?? ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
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
            Icon(Icons.payments_outlined,
                color: Colors.grey.shade400, size: 56),
            const SizedBox(height: 16),
            Text(
              _selectedPeriod == null
                  ? 'Belum ada riwayat pembayaran.'
                  : 'Tidak ada pembayaran pada periode ini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(TagihanSampahModel item) {
    Navigator.of(context).pushNamed(
      AppRouter.retribusiSampahPembayaranDetail,
      arguments: item,
    );
  }
}

String _periodLabel(String period) {
  final parts = period.split('-');
  if (parts.length != 2) return period;
  const months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final m = int.tryParse(parts[1]) ?? 0;
  if (m < 1 || m > 12) return period;
  return '${months[m]} ${parts[0]}';
}

// ─────────────────────────────────────────────────────────────────────────────
// Pembayaran Card
// ─────────────────────────────────────────────────────────────────────────────
class _PembayaranCard extends StatelessWidget {
  const _PembayaranCard({required this.item, required this.onTap});

  final TagihanSampahModel item;
  final VoidCallback onTap;

  static const _accent = RetribusiColors.categorySampah;
  static const _green = Color(0xFF059669);

  @override
  Widget build(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Check icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: _green, size: 22),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.billNo,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: RetribusiColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Periode ${item.periodFormatted}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                    if (item.paidAt != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Dibayar ${_formatDate(item.paidAt!)}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ],
                ),
              ),
              // Amount + arrow
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatRupiah(item.amount.toInt()),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _accent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(Icons.chevron_right_rounded,
                      color: RetribusiColors.textSecondary, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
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
