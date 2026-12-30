import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../models/aset_detail_model.dart';
import '../repositories/permohonan_repository.dart';

/// Detail lengkap satu aset tersedia.
/// Route: /sewa-aset/aset/:id
///
/// Menampilkan:
///   - Galeri foto (swipe carousel)
///   - Info utama: kode, nama, tipe, kategori, status
///   - Lokasi & batas wilayah
///   - Luas & penilaian
///   - Payload custom (key-value)
///   - Rental config (tarif, dll.)
///   - Tombol "Ajukan Sewa"
class AsetDetailScreen extends StatefulWidget {
  const AsetDetailScreen({
    super.key,
    required this.assetId,
    this.assetName,
  });

  final int assetId;
  final String? assetName;

  @override
  State<AsetDetailScreen> createState() => _AsetDetailScreenState();
}

class _AsetDetailScreenState extends State<AsetDetailScreen> {
  final _repo = PermohonanRepository();

  AsetDetail? _detail;
  bool _isLoading = true;
  String? _error;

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
      final detail = await _repo.getAsetDetail(widget.assetId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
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

  Future<void> _ajukan() async {
    final result =
        await Navigator.of(context).pushNamed('/sewa-aset/permohonan/baru');
    if (result == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: _buildBody(),
        bottomNavigationBar: _isLoading || _error != null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _ajukan,
                      icon: const Icon(Icons.add_task_rounded, size: 18),
                      label: const Text(
                        'Ajukan Sewa',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: RetribusiColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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
                'Gagal memuat detail aset',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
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

    final d = _detail!;
    return CustomScrollView(
      slivers: [
        _PhotoAppBar(
          photos: d.photos,
          title: d.name,
          code: d.code,
          onBack: () => Navigator.of(context).pop(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Identitas ────────────────────────────────────────────────
                _SectionCard(children: [
                  _InfoRow(
                      icon: Icons.qr_code_rounded,
                      label: 'Kode Aset',
                      value: d.code),
                  _InfoRow(
                      icon: Icons.domain_rounded,
                      label: 'Nama',
                      value: d.name),
                  _InfoRow(
                      icon: Icons.category_rounded,
                      label: 'Tipe Aset',
                      value: d.assetType.name),
                  if (d.assetType.tariffUnit != null)
                    _InfoRow(
                        icon: Icons.straighten_rounded,
                        label: 'Satuan Tarif',
                        value: d.assetType.tariffUnit!),
                  _InfoRow(
                      icon: Icons.folder_rounded,
                      label: 'Kategori',
                      value: d.category.name),
                  _InfoRow(
                      icon: Icons.radio_button_checked_rounded,
                      label: 'Status',
                      value: d.status.toUpperCase(),
                      valueColor: d.status == 'AVAILABLE'
                          ? RetribusiColors.lunas
                          : RetribusiColors.belumLunas),
                ]),
                const SizedBox(height: 16),

                // ── Lokasi ───────────────────────────────────────────────────
                if (d.address != null || d.latitude != null) ...[
                  _SectionTitle(
                      icon: Icons.location_on_rounded, label: 'Lokasi'),
                  const SizedBox(height: 8),
                  _SectionCard(children: [
                    if (d.address != null)
                      _InfoRow(
                          icon: Icons.signpost_rounded,
                          label: 'Alamat',
                          value: d.address!),
                    if (d.latitude != null && d.longitude != null)
                      _InfoRow(
                          icon: Icons.my_location_rounded,
                          label: 'Koordinat',
                          value:
                              '${d.latitude!.toStringAsFixed(6)}, ${d.longitude!.toStringAsFixed(6)}'),
                    if (d.boundaryNorth != null)
                      _InfoRow(
                          icon: Icons.north_rounded,
                          label: 'Batas Utara',
                          value: d.boundaryNorth!),
                    if (d.boundarySouth != null)
                      _InfoRow(
                          icon: Icons.south_rounded,
                          label: 'Batas Selatan',
                          value: d.boundarySouth!),
                    if (d.boundaryEast != null)
                      _InfoRow(
                          icon: Icons.east_rounded,
                          label: 'Batas Timur',
                          value: d.boundaryEast!),
                    if (d.boundaryWest != null)
                      _InfoRow(
                          icon: Icons.west_rounded,
                          label: 'Batas Barat',
                          value: d.boundaryWest!),
                  ]),
                  const SizedBox(height: 16),
                ],

                // ── Fisik & Nilai ────────────────────────────────────────────
                if (d.areaM2 != null || d.valuation != null) ...[
                  _SectionTitle(
                      icon: Icons.bar_chart_rounded, label: 'Data Fisik & Nilai'),
                  const SizedBox(height: 8),
                  _SectionCard(children: [
                    if (d.areaM2 != null)
                      _InfoRow(
                          icon: Icons.crop_square_rounded,
                          label: 'Luas',
                          value:
                              '${NumberFormat('#,##0.##').format(d.areaM2)} m²'),
                    if (d.valuation != null)
                      _InfoRow(
                          icon: Icons.attach_money_rounded,
                          label: 'Nilai Aset',
                          value: 'Rp ${NumberFormat('#,###').format(d.valuation)}'),
                    if (d.valuationYear != null)
                      _InfoRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Tahun Penilaian',
                          value: d.valuationYear.toString()),
                  ]),
                  const SizedBox(height: 16),
                ],

                // ── Rental Config ────────────────────────────────────────────
                if (d.rentalConfig != null &&
                    (d.rentalConfig as Map).isNotEmpty) ...[
                  _SectionTitle(
                      icon: Icons.settings_rounded,
                      label: 'Konfigurasi Sewa'),
                  const SizedBox(height: 8),
                  _KeyValueCard(data: d.rentalConfig!),
                  const SizedBox(height: 16),
                ],

                // ── Payload ──────────────────────────────────────────────────
                if (d.payload != null && (d.payload as Map).isNotEmpty) ...[
                  _SectionTitle(
                      icon: Icons.info_outline_rounded,
                      label: 'Informasi Tambahan'),
                  const SizedBox(height: 8),
                  _KeyValueCard(data: d.payload!),
                  const SizedBox(height: 16),
                ],

                // ── Timestamps ───────────────────────────────────────────────
                if (d.updatedAt != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Diperbarui: ${DateFormat('d MMM yyyy').format(d.updatedAt!.toLocal())}',
                      style: const TextStyle(
                          fontSize: 11,
                          color: RetribusiColors.textSecondary),
                    ),
                  ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// SliverAppBar dengan foto-foto sebagai background carousel.
/// Jika tidak ada foto, tampilkan placeholder.
class _PhotoAppBar extends StatefulWidget {
  const _PhotoAppBar({
    required this.photos,
    required this.title,
    required this.code,
    required this.onBack,
  });

  final List<AsetPhoto> photos;
  final String title;
  final String code;
  final VoidCallback onBack;

  @override
  State<_PhotoAppBar> createState() => _PhotoAppBarState();
}

class _PhotoAppBarState extends State<_PhotoAppBar> {
  final PageController _page = PageController();
  int _current = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPhotos = widget.photos.isNotEmpty;
    return SliverAppBar(
      expandedHeight: hasPhotos ? 280 : 200,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black26,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 16),
        ),
        onPressed: widget.onBack,
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Foto carousel / placeholder
            if (hasPhotos)
              PageView.builder(
                controller: _page,
                itemCount: widget.photos.length,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (ctx, i) {
                  final url = widget.photos[i].url;
                  return Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _photoPlaceholder(),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return _photoPlaceholder();
                    },
                  );
                },
              )
            else
              _photoPlaceholder(),
            // Gradient overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black45, Colors.transparent, Colors.black54],
                  stops: [0.0, 0.4, 1.0],
                ),
              ),
            ),
            // Indikator halaman foto
            if (hasPhotos && widget.photos.length > 1)
              Positioned(
                bottom: 56,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.photos.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _current ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _current
                            ? Colors.white
                            : Colors.white54,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            // Info nama & kode di bagian bawah
            Positioned(
              bottom: 12,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      title: Text(
        widget.title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _photoPlaceholder() => Container(
        color: const Color(0xFF1A1A2E),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.domain_rounded,
              size: 64,
              color: Colors.white.withAlpha(60),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada foto',
              style: TextStyle(
                  color: Colors.white.withAlpha(80), fontSize: 12),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 16, color: RetribusiColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: RetribusiColors.textPrimary,
            ),
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          children: children
              .expand((w) => [w, const Divider(height: 1, thickness: 0.5)])
              .toList()
            ..removeLast(),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: RetribusiColors.textSecondary),
            const SizedBox(width: 10),
            SizedBox(
              width: 110,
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? RetribusiColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
/// Tampilkan map<string, dynamic> sebagai rows.
class _KeyValueCard extends StatelessWidget {
  const _KeyValueCard({required this.data});
  final Map<String, dynamic> data;

  String _humanizeKey(String k) => k
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty
          ? ''
          : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  @override
  Widget build(BuildContext context) {
    final entries = data.entries
        .where((e) => e.value != null && e.value.toString().isNotEmpty)
        .toList();

    if (entries.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
        children: entries
            .expand((e) => [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(
                            _humanizeKey(e.key),
                            style: const TextStyle(
                              fontSize: 12,
                              color: RetribusiColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            e.value.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: RetribusiColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, thickness: 0.5),
                ])
            .toList()
          ..removeLast(),
      ),
    );
  }
}
