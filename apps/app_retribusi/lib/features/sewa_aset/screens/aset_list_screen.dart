import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/aset_available_model.dart';
import '../repositories/permohonan_repository.dart';
import 'aset_detail_screen.dart';

/// Daftar aset yang tersedia untuk disewa.
///
/// Hanya menampilkan aset yang:
///   - Berstatus AVAILABLE di asset-service
///   - Tidak sedang terikat permohonan aktif (draft/submitted/approved)
///   - Tidak sedang terikat perjanjian aktif (pending_ratification/active)
///
/// Jika permohonan ditolak/dibatalkan, aset kembali muncul di list ini.
/// Route: /sewa-aset/aset
class AsetListScreen extends StatefulWidget {
  const AsetListScreen({super.key});

  @override
  State<AsetListScreen> createState() => _AsetListScreenState();
}

class _AsetListScreenState extends State<AsetListScreen> {
  final _repo = PermohonanRepository();

  List<AsetAvailable> _all = [];
  List<AsetAvailable> _filtered = [];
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
      final items = await _repo.getAvailableAssets();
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
            .where((a) =>
                a.name.toLowerCase().contains(q) ||
                a.assetCode.toLowerCase().contains(q) ||
                a.assetTypeName.toLowerCase().contains(q) ||
                (a.location?.toLowerCase().contains(q) ?? false))
            .toList();
  }

  void _applyFilter() {
    setState(_applyFilterSilent);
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
      expandedHeight: 160,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Container(
          color: RetribusiColors.primary,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(
                  fontSize: 13, color: RetribusiColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Cari nama, kode, atau lokasi...',
                hintStyle: const TextStyle(
                    color: RetribusiColors.textSecondary, fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: RetribusiColors.textSecondary, size: 18),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            size: 16, color: RetribusiColors.textSecondary),
                        onPressed: () => _searchCtrl.clear(),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: RetribusiColors.heroGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aset Tersedia',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLoading
                        ? 'Memuat data aset...'
                        : '${_all.length} aset dapat disewa',
                    style: const TextStyle(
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
        'Aset Tersedia',
        style:
            TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
                'Gagal memuat aset',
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
                    : Icons.domain_disabled_rounded,
                size: 56,
                color: RetribusiColors.textSecondary.withAlpha(80),
              ),
              const SizedBox(height: 12),
              Text(
                _searchCtrl.text.isNotEmpty
                    ? 'Aset tidak ditemukan'
                    : 'Tidak ada aset tersedia',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: RetribusiColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _searchCtrl.text.isNotEmpty
                    ? 'Coba kata kunci lain.'
                    : 'Semua aset sedang digunakan atau dalam proses permohonan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: RetribusiColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: _filtered.length,
      itemBuilder: (context, i) => _AsetCard(
        aset: _filtered[i],
        onDetail: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => AsetDetailScreen(
              assetId: _filtered[i].id,
              assetName: _filtered[i].name,
            ),
          ));
        },
        onAjukan: () async {
          final created = await Navigator.of(context)
              .pushNamed('/sewa-aset/permohonan/baru');
          if (created == true) _load();
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _AsetCard extends StatelessWidget {
  const _AsetCard({
    required this.aset,
    required this.onDetail,
    required this.onAjukan,
  });

  final AsetAvailable aset;
  final VoidCallback onDetail;
  final VoidCallback onAjukan;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDetail,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Icon jenis aset
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: RetribusiColors.categoryAset.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.domain_rounded,
              color: RetribusiColors.categoryAset,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama aset
                Text(
                  aset.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: RetribusiColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Kode & jenis
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: RetribusiColors.categoryAset.withAlpha(15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        aset.assetCode,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: RetribusiColors.categoryAset,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        aset.assetTypeName,
                        style: const TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                // Lokasi
                if (aset.location != null && aset.location!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 12,
                          color: RetribusiColors.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          aset.location!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: RetribusiColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                // Badge tersedia + tombol ajukan
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: RetribusiColors.lunas.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: RetribusiColors.lunas,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Tersedia',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: RetribusiColors.lunas,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onAjukan,
                      icon: const Icon(Icons.add_task_rounded,
                          size: 14),
                      label: const Text(
                        'Ajukan',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: RetribusiColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
  );
  }
}
