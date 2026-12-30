import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/section_header.dart';
import '../../tagihan_list/data/bill_repository.dart';

/// Layar daftar tagihan dengan filter kategori — gaya tab chips myTelkomsel
class TagihanListScreen extends StatefulWidget {
  const TagihanListScreen({super.key});

  @override
  State<TagihanListScreen> createState() => _TagihanListScreenState();
}

class _TagihanListScreenState extends State<TagihanListScreen> {
  int _selectedFilter = 0;
  final _repo = BillRepository();
  List<TagihanData> _bills = [];
  bool _isLoading = true;
  String? _error;

  static const _filters = ['Semua', 'Pasar', 'Sewa Aset', 'Sampah'];
  static const _filterCategories = [null, 'PASAR', 'ASET', 'SAMPAH'];

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final raw = await _repo.getBills();
      final mapped = raw.map(_mapToTagihanData).toList();
      if (!mounted) return;
      setState(() {
        _bills = mapped;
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

  List<TagihanData> get _filteredBills {
    final kategori = _filterCategories[_selectedFilter];
    if (kategori == null) return _bills;
    return _bills.where((t) => t.kategori == kategori).toList();
  }

  TagihanData _mapToTagihanData(Map<String, dynamic> bill) {
    final statusStr = (bill['status'] as String? ?? '').toUpperCase();
    final status = switch (statusStr) {
      'PAID' => TagihanStatus.lunas,
      'OVERDUE' => TagihanStatus.jatuhTempo,
      _ => TagihanStatus.belumLunas,
    };
    final amount = (bill['amount'] as num?)?.toDouble() ?? 0;
    final fmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dueDateRaw = bill['due_date'] as String?;
    String? dueFormatted;
    if (dueDateRaw != null) {
      try {
        final dt = DateTime.parse(dueDateRaw);
        dueFormatted = DateFormat('d MMM yyyy', 'id_ID').format(dt);
      } catch (_) {
        dueFormatted = dueDateRaw;
      }
    }

    return TagihanData(
      id: bill['id']?.toString() ?? '',
      title: bill['title'] as String? ?? 'Tagihan',
      kategori: bill['category'] as String? ?? 'LAINNYA',
      subtitle: bill['description'] as String? ?? '',
      nominal: fmt.format(amount),
      status: status,
      periode: dueFormatted ?? '',
      dueDate: dueFormatted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: RefreshIndicator(
        onRefresh: _loadBills,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
          // ── App bar gradient ──────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 130,
            automaticallyImplyLeading: false,
            backgroundColor: RetribusiColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: RetribusiColors.heroGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Tagihan',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Semua tagihan retribusi Anda',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            title: const Text(
              'Daftar Tagihan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: _FilterChips(
                filters: _filters,
                selected: _selectedFilter,
                onSelected: (i) => setState(() => _selectedFilter = i),
              ),
            ),
          ),
          // ── Summary row ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: _SummaryRow(bills: _bills),
          ),
          const SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Tagihan Aktif',
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            ),
          ),
          // ── Loading / error / list ────────────────────────────────
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (_error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat tagihan',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _loadBills,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          else if (_filteredBills.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
                child: Column(
                  children: [
                    const Icon(Icons.inbox_outlined, size: 56, color: Color(0xFFBDBDBD)),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada tagihan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF9E9E9E),
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tagihan Anda akan muncul di sini',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFBDBDBD),
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildListDelegate(
                _filteredBills.map((t) => TagihanListItem(tagihan: t)).toList(),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<String> filters;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RetribusiColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(filters.length, (i) {
            final isSelected = i == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.white.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withAlpha(60),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    filters[i],
                    style: TextStyle(
                      color: isSelected
                          ? RetribusiColors.primary
                          : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.bills});
  final List<TagihanData> bills;

  @override
  Widget build(BuildContext context) {
    final belumLunas = bills.where((t) => t.status == TagihanStatus.belumLunas).length;
    final jatuhTempo = bills.where((t) => t.status == TagihanStatus.jatuhTempo).length;
    final lunas      = bills.where((t) => t.status == TagihanStatus.lunas).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          _SummaryBox(
            label: 'Belum Lunas',
            value: belumLunas.toString(),
            color: RetribusiColors.belumLunas,
          ),
          const SizedBox(width: 12),
          _SummaryBox(
            label: 'Jatuh Tempo',
            value: jatuhTempo.toString(),
            color: RetribusiColors.jatuhTempo,
          ),
          const SizedBox(width: 12),
          _SummaryBox(
            label: 'Lunas',
            value: lunas.toString(),
            color: RetribusiColors.lunas,
          ),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: RetribusiColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tagihan list item
// ─────────────────────────────────────────────────────────────────────────────
enum TagihanStatus { lunas, belumLunas, jatuhTempo }

class TagihanData {
  const TagihanData({
    required this.id,
    required this.title,
    required this.kategori,
    required this.subtitle,
    required this.nominal,
    required this.status,
    required this.periode,
    this.dueDate,
  });
  final String id;
  final String title;
  final String kategori;
  final String subtitle;
  final String nominal;
  final TagihanStatus status;
  final String periode;
  final String? dueDate;
}

class TagihanListItem extends StatelessWidget {
  const TagihanListItem({super.key, required this.tagihan});
  final TagihanData tagihan;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (tagihan.status) {
      TagihanStatus.lunas => ('LUNAS', RetribusiColors.lunas, Icons.check_circle),
      TagihanStatus.belumLunas => (
          'BELUM LUNAS',
          RetribusiColors.belumLunas,
          Icons.radio_button_unchecked
        ),
      TagihanStatus.jatuhTempo => (
          'JATUH TEMPO',
          RetribusiColors.jatuhTempo,
          Icons.warning_amber_rounded
        ),
    };

    return SurfaceCard(
      onTap: () => Navigator.of(context).pushNamed(
        '/tagihan/detail',
        arguments: tagihan,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Category icon circle
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tagihan.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${tagihan.subtitle} • ${tagihan.periode}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nominal',
                      style: TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tagihan.nominal,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusChip(label: label, color: color),
                  if (tagihan.dueDate != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Jatuh tempo: ${tagihan.dueDate}',
                      style: TextStyle(
                        fontSize: 11,
                        color: tagihan.status == TagihanStatus.jatuhTempo
                            ? RetribusiColors.jatuhTempo
                            : RetribusiColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
              if (tagihan.status != TagihanStatus.lunas) ...[
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: RetribusiColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Bayar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
