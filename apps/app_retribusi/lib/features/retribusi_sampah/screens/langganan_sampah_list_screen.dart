import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/langganan_sampah_model.dart';
import '../repositories/retribusi_sampah_repository.dart';
import '../../../router/app_router.dart';

/// Daftar langganan retribusi sampah.
/// Route: /retribusi-sampah/langganan
class LanggananSampahListScreen extends StatefulWidget {
  const LanggananSampahListScreen({super.key});

  @override
  State<LanggananSampahListScreen> createState() =>
      _LanggananSampahListScreenState();
}

class _LanggananSampahListScreenState
    extends State<LanggananSampahListScreen> {
  final _repo = RetribusiSampahRepository();

  List<LanggananSampahModel> _items = [];
  bool _isLoading = true;
  String? _error;
  String? _selectedStatus; // null = semua

  static const _accent = RetribusiColors.categorySampah;

  static const _statusFilters = [
    (label: 'Semua', value: null),
    (label: 'Aktif', value: 'ACTIVE'),
    (label: 'Menunggu', value: 'SUBMITTED'),
    (label: 'Ditangguhkan', value: 'SUSPENDED'),
    (label: 'Ditutup', value: 'CLOSED'),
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
      final result = await _repo.getLangganan(
        status: _selectedStatus,
        perPage: 50,
      );
      if (!mounted) return;
      setState(() {
        _items = result.items;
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

  Future<void> _openForm() async {
    final result = await Navigator.of(context)
        .pushNamed(AppRouter.retribusiSampahLanggananBaru);
    if (result == true && mounted) {
      _load();
    }
  }

  Future<void> _openDetail(LanggananSampahModel item) async {
    await Navigator.of(context).pushNamed(
      AppRouter.retribusiSampahLanggananDetail,
      arguments: item,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [_buildAppBar()],
          body: RefreshIndicator(
            color: _accent,
            onRefresh: _load,
            child: _buildBody(),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openForm,
          backgroundColor: _accent,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Daftar Baru',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 150,
      pinned: true,
      snap: false,
      floating: false,
      backgroundColor: _accent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(44),
        child: Container(
          color: _accent,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: _statusFilters
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChip(
                          label: f.label,
                          selected: _selectedStatus == f.value,
                          onSelected: (v) {
                            if (!v) return;
                            setState(() => _selectedStatus = f.value);
                            _load();
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFFF59E0B)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Langganan Sampah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLoading
                        ? 'Memuat data...'
                        : '${_items.length} data langganan',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Langganan Sampah',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: _accent));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: RetribusiColors.jatuhTempo),
              const SizedBox(height: 12),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13,
                      color: RetribusiColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 32, 32, 100),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _accent.withAlpha(15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.recycling_rounded,
                    size: 56, color: _accent.withAlpha(150)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Belum Ada Langganan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Daftarkan layanan pengangkutan sampah di lokasi Anda',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: RetribusiColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _openForm,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Daftar Sekarang'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
      itemCount: _items.length,
      itemBuilder: (_, i) => _LanggananCard(
        item: _items[i],
        onTap: () => _openDetail(_items[i]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter Chip
// ─────────────────────────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final void Function(bool) onSelected;

  static const _accent = RetribusiColors.categorySampah;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelected(true),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withAlpha(25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.white : Colors.white54,
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? _accent : Colors.white,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Langganan Card
// ─────────────────────────────────────────────────────────────────────────────
class _LanggananCard extends StatelessWidget {
  const _LanggananCard({required this.item, required this.onTap});
  final LanggananSampahModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = item.status;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
            color: status.color.withAlpha(40), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: no langganan + status badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.subscriptionNo,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: RetribusiColors.textPrimary,
                      ),
                    ),
                  ),
                  _StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 8),
              // Address
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 14,
                      color: RetribusiColors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.address,
                      style: const TextStyle(
                        fontSize: 12,
                        color: RetribusiColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: RetribusiColors.divider),
              const SizedBox(height: 8),
              // Bottom row: tariff + date + chevron
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: RetribusiColors.categorySampah.withAlpha(15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.tariffCode,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: RetribusiColors.categorySampah,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.formattedTarif,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: RetribusiColors.categorySampah,
                    ),
                  ),
                  const Spacer(),
                  if (item.unpaidBillsCount > 0)
                    _UnpaidBadge(count: item.unpaidBillsCount),
                  const SizedBox(width: 4),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final LanggananSampahStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: status.color.withAlpha(60), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 12, color: status.color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnpaidBadge extends StatelessWidget {
  const _UnpaidBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: RetribusiColors.jatuhTempo.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$count tagihan belum lunas',
        style: const TextStyle(
          fontSize: 10,
          color: RetribusiColors.jatuhTempo,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
