import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/tagihan_sampah_model.dart';
import '../repositories/retribusi_sampah_repository.dart';
import '../../../router/app_router.dart';

/// Daftar tagihan retribusi sampah (UNPAID / OVERDUE).
/// Route: /retribusi-sampah/tagihan
class TagihanSampahListScreen extends StatefulWidget {
  const TagihanSampahListScreen({super.key});

  @override
  State<TagihanSampahListScreen> createState() =>
      _TagihanSampahListScreenState();
}

class _TagihanSampahListScreenState extends State<TagihanSampahListScreen> {
  final _repo = RetribusiSampahRepository();

  List<TagihanSampahModel> _items = [];
  int _total = 0;
  double _totalUnpaid = 0;
  bool _isLoading = true;
  String? _error;
  String? _selectedStatus; // null = semua

  static const _accent = RetribusiColors.categorySampah;

  static const _statusFilters = [
    (label: 'Semua', value: null),
    (label: 'Belum Bayar', value: 'UNPAID'),
    (label: 'Lunas', value: 'PAID'),
    (label: 'Batal', value: 'VOID'),
  ];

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
        status: _selectedStatus,
        perPage: 50,
      );
      if (!mounted) return;
      setState(() {
        _items = result.items;
        _total = result.total;
        _totalUnpaid = result.totalUnpaid;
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

  @override
  Widget build(BuildContext context) {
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
              SliverToBoxAdapter(child: _buildSummaryCard()),
              SliverToBoxAdapter(child: _buildFilterChips()),
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                SliverFillRemaining(child: _buildError())
              else if (_items.isEmpty)
                SliverFillRemaining(child: _buildEmpty())
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _TagihanCard(
                        item: _items[i],
                        onTap: () => _openDetail(_items[i]),
                      ),
                      childCount: _items.length,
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

  // ── App Bar ─────────────────────────────────────────────────────────────────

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
                    'Tagihan Sampah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _isLoading ? '…' : '$_total tagihan',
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
        'Tagihan Sampah',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }

  // ── Summary card ─────────────────────────────────────────────────────────────

  Widget _buildSummaryCard() {
    if (_isLoading || _selectedStatus != null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_rounded,
              color: Colors.white, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Belum Dibayar',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                _formatRupiah(_totalUnpaid.toInt()),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Filter chips ─────────────────────────────────────────────────────────────

  Widget _buildFilterChips() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        scrollDirection: Axis.horizontal,
        itemCount: _statusFilters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = _statusFilters[i];
          final selected = _selectedStatus == f.value;
          return ChoiceChip(
            label: Text(f.label),
            selected: selected,
            selectedColor: _accent,
            labelStyle: TextStyle(
              color: selected ? Colors.white : RetribusiColors.textPrimary,
              fontSize: 12,
              fontWeight:
                  selected ? FontWeight.w700 : FontWeight.w500,
            ),
            onSelected: (_) {
              if (_selectedStatus != f.value) {
                setState(() => _selectedStatus = f.value);
                _load();
              }
            },
          );
        },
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
              'Gagal memuat tagihan.\n${_error ?? ''}',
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
            Icon(Icons.receipt_long_outlined,
                color: Colors.grey.shade400, size: 56),
            const SizedBox(height: 16),
            Text(
              _selectedStatus == null
                  ? 'Belum ada tagihan.'
                  : 'Tidak ada tagihan dengan status ini.',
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
      AppRouter.retribusiSampahTagihanDetail,
      arguments: item,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tagihan Card
// ─────────────────────────────────────────────────────────────────────────────
class _TagihanCard extends StatelessWidget {
  const _TagihanCard({required this.item, required this.onTap});

  final TagihanSampahModel item;
  final VoidCallback onTap;

  static const _accent = RetribusiColors.categorySampah;

  @override
  Widget build(BuildContext context) {
    final Color statusColor;
    final Color statusBg;
    if (item.isPaid) {
      statusColor = const Color(0xFF059669);
      statusBg = const Color(0xFFD1FAE5);
    } else if (item.isVoid) {
      statusColor = Colors.grey;
      statusBg = Colors.grey.shade100;
    } else if (item.isOverdue) {
      statusColor = const Color(0xFFDC2626);
      statusBg = const Color(0xFFFEE2E2);
    } else {
      statusColor = const Color(0xFFD97706);
      statusBg = const Color(0xFFFEF3C7);
    }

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
              // Left accent
              Container(
                width: 4,
                height: 56,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.billNo,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: RetribusiColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item.statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Periode ${item.periodFormatted}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                    if (item.address != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ],
                ),
              ),
              // Amount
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
