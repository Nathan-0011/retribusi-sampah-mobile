import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/kontrak_pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman Lapak Kita — daftar lapak yang disewa oleh wajib retribusi yang login.
/// Dua tab: Kios / Balairung dan Pelataran.
class LapakSayaScreen extends StatefulWidget {
  const LapakSayaScreen({super.key});

  @override
  State<LapakSayaScreen> createState() => _LapakSayaScreenState();
}

class _LapakSayaScreenState extends State<LapakSayaScreen>
    with SingleTickerProviderStateMixin {
  final _repo = RetribusiPasarRepository();
  late final TabController _tabController;

  List<KontrakPasarModel> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await _repo.getMyKontrak(perPage: 100);
      if (!mounted) return;
      setState(() {
        _items = result.items.where((k) => k.isActive).toList();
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

  List<KontrakPasarModel> get _kiosItems =>
      _items.where((k) => k.isKiosOrBalairung).toList();
  List<KontrakPasarModel> get _pelataranItems =>
      _items.where((k) => k.isPelataran).toList();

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
              const Text(
                'Lapak Kita',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              if (!_isLoading && _error == null)
                Text(
                  '${_items.length} lapak aktif',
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
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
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
                          : 'Kios / Balairung (${_kiosItems.length})',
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
                          : 'Pelataran (${_pelataranItems.length})',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: _buildBody(),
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
            const Text(
              'Gagal memuat data lapak',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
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
    if (_items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.store_outlined, color: Colors.grey, size: 56),
            SizedBox(height: 12),
            Text(
              'Belum ada lapak yang disewa',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }
    return TabBarView(
      controller: _tabController,
      children: [
        _buildTab(_kiosItems, 'Tidak ada kios/balairung aktif'),
        _buildTab(_pelataranItems, 'Tidak ada lapak pelataran aktif'),
      ],
    );
  }

  Widget _buildTab(List<KontrakPasarModel> items, String emptyLabel) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.store_outlined, color: Colors.grey.shade300, size: 56),
            const SizedBox(height: 12),
            Text(
              emptyLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: RetribusiColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, i) => _LapakSayaCard(kontrak: items[i]),
      ),
    );
  }
}

class _LapakSayaCard extends StatelessWidget {
  const _LapakSayaCard({required this.kontrak});
  final KontrakPasarModel kontrak;

  @override
  Widget build(BuildContext context) {
    final bool isExpired = kontrak.isExpired;
    final IconData icon = kontrak.isKiosOrBalairung
        ? Icons.store_rounded
        : Icons.storefront_rounded;

    return SurfaceCard(
      onTap: () => Navigator.of(context).pushNamed(
        '/retribusi-pasar/lapak/detail',
        arguments: kontrak,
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
            child: Icon(icon, color: RetribusiColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kontrak.stallCode,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
                if (kontrak.stallName != null &&
                    kontrak.stallName!.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    kontrak.stallName!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: RetribusiColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                _InfoRow(
                  icon: Icons.location_on_rounded,
                  text: kontrak.marketName,
                ),
                if (kontrak.sipNumber != null)
                  _InfoRow(
                    icon: Icons.badge_rounded,
                    text: 'SIP: ${kontrak.sipNumber}',
                  ),
                if (kontrak.noSuratPerjanjian != null)
                  _InfoRow(
                    icon: Icons.description_rounded,
                    text: 'Perjanjian: ${kontrak.noSuratPerjanjian}',
                  ),
                if (kontrak.sipValidUntil != null)
                  _InfoRow(
                    icon: Icons.calendar_today_rounded,
                    text: 'Berlaku s/d ${kontrak.sipValidUntilLabel}',
                    color: isExpired ? RetribusiColors.jatuhTempo : null,
                  ),
              ],
            ),
          ),
          if (isExpired) ...[
            const SizedBox(width: 8),
            StatusChip(
              label: 'KADALUARSA',
              color: RetribusiColors.jatuhTempo,
            ),
          ],
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: RetribusiColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? RetribusiColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: effectiveColor),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: effectiveColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
