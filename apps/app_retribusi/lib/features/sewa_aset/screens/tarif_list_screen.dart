import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../models/tarif_model.dart';
import '../repositories/permohonan_repository.dart';

/// Daftar tarif individual aset yang berlaku.
/// Route: /sewa-aset/tarif
class TarifListScreen extends StatefulWidget {
  const TarifListScreen({super.key});

  @override
  State<TarifListScreen> createState() => _TarifListScreenState();
}

class _TarifListScreenState extends State<TarifListScreen> {
  final _repo = PermohonanRepository();

  List<TarifAset> _all = [];
  List<TarifAset> _filtered = [];
  bool _isLoading = true;
  String? _error;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await _repo.getIndividualTariffs();
      if (!mounted) return;
      setState(() {
        _all = items;
        _applyFilterSilent();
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

  void _applyFilterSilent() {
    final q = _searchCtrl.text.trim().toLowerCase();
    _filtered = q.isEmpty
        ? List.of(_all)
        : _all
            .where((t) =>
                t.asset.name.toLowerCase().contains(q) ||
                t.asset.code.toLowerCase().contains(q) ||
                (t.asset.address?.toLowerCase().contains(q) ?? false) ||
                (t.periodicityCode?.toLowerCase().contains(q) ?? false))
            .toList();
  }

  void _applyFilter() => setState(_applyFilterSilent);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [_buildAppBar()],
          body: RefreshIndicator(
            color: RetribusiColors.primary,
            onRefresh: _load,
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 198,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: const Text(
        'Tarif Aset',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(66),
        child: Container(
          color: RetribusiColors.primary,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(18),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Cari nama aset, kode, atau lokasi...',
                hintStyle: const TextStyle(
                  color: RetribusiColors.textSecondary,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: RetribusiColors.textSecondary,
                  size: 18,
                ),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          size: 16,
                          color: RetribusiColors.textSecondary,
                        ),
                        onPressed: () => _searchCtrl.clear(),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          // Saat appbar mulai collapsed, ruang background jadi kecil.
          // Jadi teks header disembunyikan agar tidak overflow/tertutup search bar.
          final showExpandedHeader = constraints.maxHeight > 188;

          return FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Container(
              decoration: const BoxDecoration(
                gradient: RetribusiColors.heroGradient,
              ),
              child: SafeArea(
                child: showExpandedHeader
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          kToolbarHeight + 6,
                          20,
                          66,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tarif Aset',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _isLoading
                                  ? 'Memuat data tarif...'
                                  : '${_all.length} tarif individual terdaftar',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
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
              const Text(
                'Gagal memuat tarif',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: RetribusiColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, color: RetribusiColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: RetribusiColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _searchCtrl.text.isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.price_change_outlined,
                size: 56,
                color: RetribusiColors.textSecondary.withAlpha(80),
              ),
              const SizedBox(height: 12),
              Text(
                _searchCtrl.text.isNotEmpty
                    ? 'Tarif tidak ditemukan'
                    : 'Belum ada tarif terdaftar',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: _filtered.length,
      itemBuilder: (context, i) => _TarifCard(tarif: _filtered[i]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _TarifCard extends StatelessWidget {
  const _TarifCard({required this.tarif});
  final TarifAset tarif;

  String _formatRp(double v) =>
      'Rp ${NumberFormat('#,###').format(v.round())}';

  String _formatDate(String? d) {
    if (d == null || d.isEmpty) return '-';
    try {
      return DateFormat('d MMM yyyy').format(DateTime.parse(d));
    } catch (_) {
      return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = tarif.isActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            decoration: BoxDecoration(
              color: RetribusiColors.primary.withAlpha(8),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: RetribusiColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.price_change_rounded,
                    color: RetribusiColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarif.asset.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: RetribusiColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: RetribusiColors.primary.withAlpha(15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              tarif.asset.code,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: RetribusiColors.primary,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? RetribusiColors.lunas.withAlpha(20)
                                  : RetribusiColors.textSecondary
                                      .withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? RetribusiColors.lunas
                                        : RetribusiColors.textSecondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isActive ? 'Aktif' : 'Berakhir',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isActive
                                        ? RetribusiColors.lunas
                                        : RetribusiColors.textSecondary,
                                  ),
                                ),
                              ],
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

          // ── Tarif amount (menonjol) ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tarif',
                        style: TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatRp(tarif.tariffAmount),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: RetribusiColors.primary,
                        ),
                      ),
                      if (tarif.periodicityCode != null)
                        Text(
                          tarif.periodicityLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: RetribusiColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (tarif.asset.areaM2 != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Luas',
                        style: TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${NumberFormat('#,##0.##').format(tarif.asset.areaM2)} m²',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: RetribusiColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // ── Detail info ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Column(
              children: [
                const Divider(height: 1, thickness: 0.5),
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.calendar_month_rounded,
                  label: 'Berlaku',
                  value: _formatDate(tarif.effectiveDate),
                ),
                if (tarif.expiredDate != null)
                  _InfoRow(
                    icon: Icons.event_busy_rounded,
                    label: 'Berakhir',
                    value: _formatDate(tarif.expiredDate),
                  ),
                if (tarif.asset.address != null &&
                    tarif.asset.address!.isNotEmpty)
                  _InfoRow(
                    icon: Icons.location_on_rounded,
                    label: 'Lokasi',
                    value: tarif.asset.address!,
                  ),
                if (tarif.isValued && tarif.assessorName != null)
                  _InfoRow(
                    icon: Icons.person_search_rounded,
                    label: 'Penilai',
                    value: tarif.assessorName!,
                  ),
                if (tarif.landPrice != null)
                  _InfoRow(
                    icon: Icons.terrain_rounded,
                    label: 'Nilai Tanah',
                    value: _formatRp(tarif.landPrice!),
                  ),
                if (tarif.buildingPrice != null)
                  _InfoRow(
                    icon: Icons.apartment_rounded,
                    label: 'Nilai Bangunan',
                    value: _formatRp(tarif.buildingPrice!),
                  ),
                if (tarif.reason != null && tarif.reason!.isNotEmpty)
                  _InfoRow(
                    icon: Icons.notes_rounded,
                    label: 'Keterangan',
                    value: tarif.reason!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 13, color: RetribusiColors.textSecondary),
            const SizedBox(width: 8),
            SizedBox(
              width: 90,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: RetribusiColors.textSecondary,
                ),
              ),
            ),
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
