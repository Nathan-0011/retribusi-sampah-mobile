import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/kontrak_pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';
import '../../../router/app_router.dart';

/// Halaman daftar Permohonan Sewa Kios/Balairung.
/// Menampilkan semua permohonan (semua status) dengan FAB untuk pengajuan baru.
class PermohonanSewaScreen extends StatefulWidget {
  const PermohonanSewaScreen({super.key});

  @override
  State<PermohonanSewaScreen> createState() => _PermohonanSewaScreenState();
}

class _PermohonanSewaScreenState extends State<PermohonanSewaScreen>
    with SingleTickerProviderStateMixin {
  final _repo = RetribusiPasarRepository();
  late final TabController _tabController;

  List<KontrakPasarModel> _all = [];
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
      final futures = await Future.wait([
        _repo.getMyKontrak(perPage: 100),
        _repo.getMyTaxpayerId(),
      ]);
      if (!mounted) return;
      final result = futures[0] as dynamic;
      final myTaxpayerId = futures[1] as int?;
      var items = (result.items as List<KontrakPasarModel>);
      // Filter: only current user's Kios/Balairung applications
      if (myTaxpayerId != null) {
        items = items
            .where((k) =>
                k.taxpayerId == myTaxpayerId.toString() &&
                k.isKiosOrBalairung)
            .toList();
      } else {
        items = items.where((k) => k.isKiosOrBalairung).toList();
      }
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

  List<KontrakPasarModel> _itemsForTab(int index) {
    return switch (index) {
      0 => _all,
      1 => _all
          .where((k) =>
              k.status.toLowerCase() == 'submitted' ||
              k.status.toLowerCase() == 'draft')
          .toList(),
      2 => _all.where((k) => k.status.toLowerCase() == 'approved').toList(),
      3 => _all
          .where((k) =>
              k.status.toLowerCase() == 'rejected' ||
              k.status.toLowerCase() == 'cancelled')
          .toList(),
      _ => _all,
    };
  }

  void _openPengajuan() {
    Navigator.of(context).pushNamed('/retribusi-pasar/permohonan/baru').then(
      (submitted) {
        if (submitted == true) _load();
      },
    );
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
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Permohonan Sewa',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              if (!_isLoading && _error == null)
                Text(
                  '${_all.length} permohonan',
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
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
            tabs: _tabs.map((t) => Tab(text: t)).toList(),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openPengajuan,
          backgroundColor: RetribusiColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Pengajuan Permohonan',
            style: TextStyle(fontWeight: FontWeight.w700),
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
              'Gagal memuat data permohonan',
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
    return TabBarView(
      controller: _tabController,
      children: List.generate(
        _tabs.length,
        (i) => _PermohonanTab(
          items: _itemsForTab(i),
          onRefresh: _load,
          emptyLabel: i == 0
              ? 'Belum ada permohonan sewa'
              : 'Tidak ada permohonan ${_tabs[i].toLowerCase()}',
        ),
      ),
    );
  }
}

class _PermohonanTab extends StatelessWidget {
  const _PermohonanTab({
    required this.items,
    required this.onRefresh,
    required this.emptyLabel,
  });

  final List<KontrakPasarModel> items;
  final Future<void> Function() onRefresh;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description_outlined,
                color: Colors.grey.shade300, size: 56),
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
      onRefresh: onRefresh,
      color: RetribusiColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 88),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, i) => _PermohonanCard(kontrak: items[i]),
      ),
    );
  }
}

class _PermohonanCard extends StatelessWidget {
  const _PermohonanCard({required this.kontrak});
  final KontrakPasarModel kontrak;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = switch (kontrak.status.toLowerCase()) {
      'approved' => RetribusiColors.lunas,
      'submitted' => RetribusiColors.jatuhTempo,
      'draft' => Colors.blueGrey,
      'rejected' || 'cancelled' => Colors.grey,
      _ => RetribusiColors.belumLunas,
    };

    return SurfaceCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).pushNamed(
          AppRouter.retribusiPasarPermohonanDetail,
          arguments: kontrak,
        ),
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
              Icons.description_rounded,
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
                  kontrak.stallCode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                _InfoRow(
                  icon: Icons.location_on_rounded,
                  text: kontrak.marketName,
                ),
                if (kontrak.noSurat != null)
                  _InfoRow(
                    icon: Icons.article_rounded,
                    text: 'No. Surat: ${kontrak.noSurat}',
                  ),
                if (kontrak.sipNumber != null)
                  _InfoRow(
                    icon: Icons.badge_rounded,
                    text: 'SIP: ${kontrak.sipNumber}',
                  ),
                _InfoRow(
                  icon: Icons.calendar_today_rounded,
                  text: 'Dibuat: ${kontrak.createdAtLabel}',
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusChip(
            label: kontrak.statusLabel.toUpperCase(),
            color: statusColor,
          ),
        ],
        ),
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
