import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';
import 'lapak_list_screen.dart';

/// Halaman Daftar Lapak — menampilkan semua Pasar aktif beserta jumlah
/// kios/lapak yang tersedia, lalu user bisa drill-down ke lapak dalam pasar.
class DaftarLapakScreen extends StatefulWidget {
  const DaftarLapakScreen({super.key});

  @override
  State<DaftarLapakScreen> createState() => _DaftarLapakScreenState();
}

class _DaftarLapakScreenState extends State<DaftarLapakScreen> {
  final _repo = RetribusiPasarRepository();

  List<PasarModel> _markets = [];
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
      final result = await _repo.getMarkets(perPage: 50);
      if (!mounted) return;
      setState(() {
        _markets = result.items;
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
        appBar: AppBar(
          backgroundColor: RetribusiColors.primary,
          foregroundColor: Colors.white,
          title: const Text(
            'Daftar Lapak',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              color: RetribusiColors.primary,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withAlpha(60)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: const Row(
                  children: [
                    Icon(Icons.store_mall_directory_rounded,
                        color: Colors.white70, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Pilih Pasar untuk melihat daftar lapak',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          color: RetribusiColors.primary,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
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
            const Text('Gagal memuat daftar pasar'),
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
    if (_markets.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.storefront_outlined, color: Colors.grey, size: 56),
            SizedBox(height: 12),
            Text(
              'Belum ada pasar aktif',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: _markets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) => _PasarCard(
        market: _markets[i],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LapakListScreen(market: _markets[i]),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Kartu Pasar
// ─────────────────────────────────────────────────────────────────────────────
class _PasarCard extends StatelessWidget {
  const _PasarCard({required this.market, required this.onTap});

  final PasarModel market;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final available = market.availableCount;
    final total = market.stallCount ?? 0;
    final occupied = market.occupiedCount ?? 0;
    final hasCount = market.stallCount != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        ),
        child: Row(
          children: [
            // Ikon pasar
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: RetribusiColors.primary.withAlpha(18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: RetribusiColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            // Info pasar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    market.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RetribusiColors.textPrimary,
                    ),
                  ),
                  if (market.address != null && market.address!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 12, color: RetribusiColors.textSecondary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            market.address!,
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
                  const SizedBox(height: 8),
                  if (hasCount)
                    Row(
                      children: [
                        _PillStat(
                          label: '$total lapak',
                          icon: Icons.grid_view_rounded,
                          color: RetribusiColors.primary,
                        ),
                        const SizedBox(width: 6),
                        _PillStat(
                          label: '$occupied terisi',
                          icon: Icons.person_rounded,
                          color: const Color(0xFF888888),
                        ),
                        const SizedBox(width: 6),
                        _PillStat(
                          label: '$available tersedia',
                          icon: Icons.check_circle_outline_rounded,
                          color: Colors.green.shade600,
                        ),
                      ],
                    )
                  else
                    const Text(
                      'Lihat daftar lapak',
                      style: TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: RetribusiColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _PillStat extends StatelessWidget {
  const _PillStat({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
