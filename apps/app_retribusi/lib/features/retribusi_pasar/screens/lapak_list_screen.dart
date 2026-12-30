import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman daftar lapak/kios dalam satu pasar.
/// Dua tab: Kios/Balairung dan Pelataran, masing-masing dengan pencarian.
class LapakListScreen extends StatefulWidget {
  const LapakListScreen({super.key, required this.market});

  final PasarModel market;

  @override
  State<LapakListScreen> createState() => _LapakListScreenState();
}

class _LapakListScreenState extends State<LapakListScreen>
    with SingleTickerProviderStateMixin {
  final _repo = RetribusiPasarRepository();
  late final TabController _tabController;

  List<LapakModel> _allItems = [];
  bool _isLoading = true;
  String? _error;

  // Tab 0: Kios / Balairung
  final _searchKios = TextEditingController();
  bool _onlyAvailableKios = false;

  // Tab 1: Pelataran (Los Basah, Los Kering, PKL, dll)
  final _searchPelataran = TextEditingController();
  bool _onlyAvailablePelataran = false;

  static const _kiosTypes = {'KIOS', 'BALAIRUNG'};
  static const _pelataranTypes = {'LOS_BASAH', 'LOS_KERING', 'PKL', 'LAINNYA'};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchKios.addListener(() => setState(() {}));
    _searchPelataran.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchKios.dispose();
    _searchPelataran.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await _repo.getMarketStalls(
        widget.market.id,
        perPage: 200,
      );
      if (!mounted) return;
      setState(() {
        _allItems = result.items;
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

  List<LapakModel> _getKiosItems() {
    final q = _searchKios.text.toLowerCase();
    return _allItems.where((l) {
      final typeOk = _kiosTypes.contains(l.stallType.toUpperCase());
      final availOk = !_onlyAvailableKios || l.isAvailable;
      final searchOk = q.isEmpty ||
          l.code.toLowerCase().contains(q) ||
          (l.name?.toLowerCase().contains(q) ?? false) ||
          l.stallTypeLabel.toLowerCase().contains(q);
      return typeOk && availOk && searchOk;
    }).toList();
  }

  List<LapakModel> _getPelataranItems() {
    final q = _searchPelataran.text.toLowerCase();
    return _allItems.where((l) {
      final typeOk = _pelataranTypes.contains(l.stallType.toUpperCase());
      final availOk = !_onlyAvailablePelataran || l.isAvailable;
      final searchOk = q.isEmpty ||
          l.code.toLowerCase().contains(q) ||
          (l.name?.toLowerCase().contains(q) ?? false) ||
          l.stallTypeLabel.toLowerCase().contains(q);
      return typeOk && availOk && searchOk;
    }).toList();
  }

  int get _kiosCount =>
      _allItems.where((l) => _kiosTypes.contains(l.stallType.toUpperCase())).length;
  int get _pelataranCount =>
      _allItems.where((l) => _pelataranTypes.contains(l.stallType.toUpperCase())).length;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: RetribusiColors.primary,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.market.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              if (widget.market.stallCount != null)
                Text(
                  '${widget.market.availableCount} lapak tersedia dari ${widget.market.stallCount}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.store_rounded, size: 15),
                    const SizedBox(width: 6),
                    Text(
                      _isLoading
                          ? 'Kios / Balairung'
                          : 'Kios / Balairung ($_kiosCount)',
                    ),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.storefront_rounded, size: 15),
                    const SizedBox(width: 6),
                    Text(
                      _isLoading
                          ? 'Pelataran'
                          : 'Pelataran ($_pelataranCount)',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildTabContent(
              items: _getKiosItems(),
              searchController: _searchKios,
              onlyAvailable: _onlyAvailableKios,
              onToggleAvailable: (v) =>
                  setState(() => _onlyAvailableKios = v),
              emptyLabel: 'Tidak ada kios/balairung',
              hintText: 'Cari kode atau nama kios...',
            ),
            _buildTabContent(
              items: _getPelataranItems(),
              searchController: _searchPelataran,
              onlyAvailable: _onlyAvailablePelataran,
              onToggleAvailable: (v) =>
                  setState(() => _onlyAvailablePelataran = v),
              emptyLabel: 'Tidak ada lapak pelataran',
              hintText: 'Cari kode atau nama lapak...',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent({
    required List<LapakModel> items,
    required TextEditingController searchController,
    required bool onlyAvailable,
    required ValueChanged<bool> onToggleAvailable,
    required String emptyLabel,
    required String hintText,
  }) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: RetribusiColors.primary),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            const Text('Gagal memuat daftar lapak'),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // ── Search + Toggle ──────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle:
                      TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 20, color: Colors.grey),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => searchController.clear(),
                        )
                      : null,
                  filled: true,
                  fillColor: RetribusiColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 10, horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: RetribusiColors.primary.withAlpha(150)),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 6),
                  Text(
                    'Tampilkan hanya yang tersedia',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const Spacer(),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: onlyAvailable,
                      onChanged: onToggleAvailable,
                      activeColor: RetribusiColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // ── List ─────────────────────────────────────────────────────────
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            color: RetribusiColors.primary,
            child: items.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: 280,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.store_outlined,
                                  color: Colors.grey.shade300, size: 56),
                              const SizedBox(height: 12),
                              Text(
                                emptyLabel,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15),
                              ),
                              if (searchController.text.isNotEmpty ||
                                  onlyAvailable) ...[
                                const SizedBox(height: 4),
                                const Text(
                                  'Coba ubah pencarian atau filter',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) =>
                        _LapakCard(lapak: items[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Kartu Lapak/Kios
// ─────────────────────────────────────────────────────────────────────────────
class _LapakCard extends StatelessWidget {
  const _LapakCard({required this.lapak});

  final LapakModel lapak;

  @override
  Widget build(BuildContext context) {
    final isAvailable = lapak.isAvailable;
    final availColor =
        isAvailable ? Colors.green.shade600 : const Color(0xFFCC3333);
    final availLabel = isAvailable ? 'Tersedia' : 'Terisi';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isAvailable
              ? Colors.green.shade100
              : const Color(0xFFFFEEEE),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Tipe icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: RetribusiColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _iconForType(lapak.stallType),
                  color: RetribusiColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          lapak.code,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: RetribusiColors.textPrimary,
                          ),
                        ),
                        if (lapak.name != null &&
                            lapak.name!.isNotEmpty) ...[
                          const Text(
                            ' — ',
                            style: TextStyle(
                                color: RetribusiColors.textSecondary),
                          ),
                          Expanded(
                            child: Text(
                              lapak.name!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: RetribusiColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lapak.stallTypeLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge ketersediaan
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: availColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  availLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: availColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Info tarif & luas
          Row(
            children: [
              if (lapak.tariffAmount != null) ...[
                _InfoChip(
                  icon: Icons.payments_outlined,
                  label: lapak.formattedTariff,
                  sub: lapak.billingPeriodLabel,
                ),
                const SizedBox(width: 8),
              ],
              if (lapak.areaM2 != null) ...[
                _InfoChip(
                  icon: Icons.square_foot_rounded,
                  label: '${lapak.areaM2!.toStringAsFixed(0)} m²',
                  sub: 'Luas',
                ),
                const SizedBox(width: 8),
              ],
              if (lapak.requiresSip)
                _InfoChip(
                  icon: Icons.assignment_turned_in_outlined,
                  label: 'Wajib SIP',
                  sub: 'Izin',
                  color: const Color(0xFFE5A000),
                ),
            ],
          ),
          // Jika terisi: tampilkan info SIP
          if (!isAvailable && lapak.activeSipNumber != null) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 12, color: RetribusiColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  'SIP: ${lapak.activeSipNumber}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: RetribusiColors.textSecondary,
                  ),
                ),
                if (lapak.activeSipUntil != null) ...[
                  const Text(
                    '  ·  s/d ',
                    style: TextStyle(
                        fontSize: 11, color: RetribusiColors.textSecondary),
                  ),
                  Text(
                    lapak.activeSipUntil!.length >= 10
                        ? lapak.activeSipUntil!.substring(0, 10)
                        : lapak.activeSipUntil!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: RetribusiColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconForType(String type) => switch (type.toUpperCase()) {
        'KIOS' => Icons.store_rounded,
        'LOS_BASAH' => Icons.water_drop_rounded,
        'LOS_KERING' => Icons.shopping_bag_rounded,
        'PKL' => Icons.storefront_rounded,
        'BALAIRUNG' => Icons.domain_rounded,
        _ => Icons.grid_view_rounded,
      };
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.sub,
    this.color,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? RetribusiColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: c.withAlpha(15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c,
                ),
              ),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 9,
                  color: c.withAlpha(180),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
