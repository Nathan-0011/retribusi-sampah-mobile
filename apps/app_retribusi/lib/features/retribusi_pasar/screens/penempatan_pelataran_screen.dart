import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/pkl_registration_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman daftar Permohonan Penempatan Pelataran (Los/PKL/dsb).
/// Menampilkan semua permohonan penempatan milik WR yang login.
class PenempatanPelataranScreen extends StatefulWidget {
  const PenempatanPelataranScreen({super.key});

  @override
  State<PenempatanPelataranScreen> createState() =>
      _PenempatanPelataranScreenState();
}

class _PenempatanPelataranScreenState extends State<PenempatanPelataranScreen>
    with SingleTickerProviderStateMixin {
  final _repo = RetribusiPasarRepository();
  late final TabController _tabController;

  List<PklRegistrationModel> _all = [];
  bool _isLoading = true;
  String? _error;

  static const _tabs = ['Semua', 'Diajukan', 'Disetujui', 'Ditolak'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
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
      final items = await _repo.getMyPklRegistrations();
      if (!mounted) return;
      setState(() {
        _all = items;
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

  List<PklRegistrationModel> _itemsForTab(int index) {
    return switch (index) {
      0 => _all,
      1 => _all
          .where((k) =>
              k.status.toLowerCase() == 'submitted' ||
              k.status.toLowerCase() == 'pending')
          .toList(),
      2 => _all
          .where((k) =>
              k.status.toLowerCase() == 'approved' ||
              k.status.toLowerCase() == 'active')
          .toList(),
      3 => _all
          .where((k) =>
              k.status.toLowerCase() == 'rejected' ||
              k.status.toLowerCase() == 'cancelled' ||
              k.status.toLowerCase() == 'ended')
          .toList(),
      _ => _all,
    };
  }

  void _openPengajuan() {
    Navigator.of(context)
        .pushNamed('/retribusi-pasar/penempatan/baru')
        .then((result) {
      if (result == true && mounted) _load();
    });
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Permohonan Penempatan Pelataran',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            tabs: _tabs
                .map((t) => Tab(
                      child: Text(t),
                    ))
                .toList(),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          color: RetribusiColors.primary,
          child: TabBarView(
            controller: _tabController,
            children: List.generate(
              _tabs.length,
              (i) => _TabContent(
                isLoading: _isLoading,
                error: _error,
                items: _isLoading ? [] : _itemsForTab(i),
                onRetry: _load,
                onItemTap: (k) {
                  Navigator.of(context).pushNamed(
                    '/retribusi-pasar/penempatan/detail',
                    arguments: k,
                  );
                },
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openPengajuan,
          backgroundColor: RetribusiColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Pengajuan Baru',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

// ── Tab Content ───────────────────────────────────────────────────────────────

class _TabContent extends StatelessWidget {
  const _TabContent({
    required this.isLoading,
    required this.error,
    required this.items,
    required this.onRetry,
    required this.onItemTap,
  });

  final bool isLoading;
  final String? error;
  final List<PklRegistrationModel> items;
  final VoidCallback onRetry;
  final void Function(PklRegistrationModel) onItemTap;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: RetribusiColors.primary),
      );
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            const Text('Gagal memuat data'),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }
    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, color: Colors.grey, size: 48),
            SizedBox(height: 12),
            Text(
              'Belum ada permohonan penempatan',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
      itemCount: items.length,
      itemBuilder: (context, i) => _PermohonanCard(
        item: items[i],
        onTap: () => onItemTap(items[i]),
      ),
    );
  }
}

// ── Permohonan Card ───────────────────────────────────────────────────────────

class _PermohonanCard extends StatelessWidget {
  const _PermohonanCard({required this.item, required this.onTap});
  final PklRegistrationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SurfaceCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: RetribusiColors.categoryPasar.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.store_mall_directory_rounded,
                color: RetribusiColors.categoryPasar,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RetribusiColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (item.pklCode != null)
                    _InfoRow(
                      icon: Icons.tag_rounded,
                      text: 'Kode PKL: ${item.pklCode}',
                    ),
                  if (item.businessDescription != null &&
                      item.businessDescription!.isNotEmpty)
                    _InfoRow(
                      icon: Icons.info_outline_rounded,
                      text: item.businessDescription!,
                    ),
                  if (item.tariffLabel != null)
                    _InfoRow(
                      icon: Icons.category_rounded,
                      text: 'Tarif: ${item.tariffLabel}',
                    ),
                  _InfoRow(
                    icon: Icons.calendar_today_rounded,
                    text: 'Dibuat: ${item.createdAtLabel}',
                  ),
                  if (item.approvedAt != null)
                    _InfoRow(
                      icon: Icons.check_circle_outline_rounded,
                      text: 'Disetujui: ${item.approvedAtLabel}',
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(
              label: item.statusLabel.toUpperCase(),
              color: item.statusColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: RetribusiColors.textSecondary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: RetribusiColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
