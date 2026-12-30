import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../models/kontrak_pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Dashboard Retribusi Pasar — sub-modul retribusi pasar tradisional
///
/// Sections:
///   1. SliverAppBar merah gradient (ringkasan: pasar aktif, tagihan baru, kontrak)
///   2. Sub-menu: Daftar Pasar, Lapak Saya, Kontrak/SIP, Tagihan, Pembayaran, Riwayat
///   3. Tagihan Baru (dari my-bills kategori PASAR)
///   4. Kontrak/SIP Terbaru (dari traditional/applications)
class RetribusiPasarScreen extends StatefulWidget {
  const RetribusiPasarScreen({super.key});

  @override
  State<RetribusiPasarScreen> createState() => _RetribusiPasarScreenState();
}

class _RetribusiPasarScreenState extends State<RetribusiPasarScreen> {
  final _repo = RetribusiPasarRepository();

  RetribusiPasarSummary? _summary;
  List<TagihanItem> _tagihan = [];
  List<KontrakPasarModel> _kontrak = [];
  int _tagihanTotal = 0;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final (summary, billResult, kontrakList) = await (
        _repo.getSummary(),
        _repo.getMyPasarBills(limit: 3),
        _repo.getRecentKontrak(limit: 3),
      ).wait;
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _tagihan = billResult.items;
        _tagihanTotal = billResult.total;
        _kontrak = kontrakList;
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
        body: RefreshIndicator(
          onRefresh: _loadData,
          color: RetribusiColors.primary,
          child: CustomScrollView(
            slivers: [
              _PasarHeader(
                isLoading: _isLoading,
                pasarAktif: _summary?.pasarAktif,
                tagihanBaru: _isLoading ? null : _tagihanTotal,
                kontrakAktif: _summary?.kontrakAktif,
              ),
              SliverToBoxAdapter(child: _SubMenu()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Tagihan Baru',
                  actionLabel: 'Lihat Semua',
                  onAction: () => Navigator.of(context)
                      .pushNamed('/retribusi-pasar/tagihan'),
                ),
              ),
              _TagihanBaruSliver(
                isLoading: _isLoading,
                error: _error,
                items: _tagihan,
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Kontrak / SIP Terbaru',
                  actionLabel: 'Lihat Semua',
                  onAction: () =>
                      Navigator.of(context).pushNamed('/retribusi-pasar/kontrak'),
                ),
              ),
              _KontrakSliver(
                isLoading: _isLoading,
                error: _error,
                items: _kontrak,
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Header
// ─────────────────────────────────────────────────────────────────────────────
class _PasarHeader extends StatelessWidget {
  const _PasarHeader({
    required this.isLoading,
    this.pasarAktif,
    this.tagihanBaru,
    this.kontrakAktif,
  });

  final bool isLoading;
  final int? pasarAktif;
  final int? tagihanBaru;
  final int? kontrakAktif;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE5001A), Color(0xFFAA0033), Color(0xFFFF4444)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.store_mall_directory_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Retribusi Pasar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _StatCard(
                        label: 'Pasar Aktif',
                        value: isLoading ? '--' : '${pasarAktif ?? 0}',
                        icon: Icons.storefront_rounded,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Tagihan Baru',
                        value: isLoading ? '--' : '${tagihanBaru ?? 0}',
                        icon: Icons.receipt_long_rounded,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Kontrak Aktif',
                        value: isLoading ? '--' : '${kontrakAktif ?? 0}',
                        icon: Icons.assignment_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Retribusi Pasar',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withAlpha(50), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-Menu — 7 menu dalam grid 3 kolom
// ─────────────────────────────────────────────────────────────────────────────
class _SubMenu extends StatelessWidget {
  static const _menus = [
    _MenuData(
      icon: Icons.map_rounded,
      label: 'Daftar\nLapak',
      color: Color(0xFFE5001A),
      route: '/retribusi-pasar/pasar',
    ),
    _MenuData(
      icon: Icons.store_rounded,
      label: 'Lapak\nSaya',
      color: Color(0xFFB0001A),
      route: '/retribusi-pasar/lapak',
    ),
    _MenuData(
      icon: Icons.description_rounded,
      label: 'Permohonan\nSewa',
      color: Color(0xFF990022),
      route: '/retribusi-pasar/permohonan',
    ),
    _MenuData(
      icon: Icons.assignment_rounded,
      label: 'Perjanjian\nSewa',
      color: Color(0xFFAA0033),
      route: '/retribusi-pasar/kontrak',
    ),
    _MenuData(
      icon: Icons.storefront_rounded,
      label: 'Penempatan\nPelataran',
      color: Color(0xFF660011),
      route: '/retribusi-pasar/penempatan',
    ),
    _MenuData(
      icon: Icons.receipt_long_rounded,
      label: 'Tagihan',
      color: Color(0xFFCC1133),
      route: '/retribusi-pasar/tagihan',
    ),
    _MenuData(
      icon: Icons.payments_rounded,
      label: 'Pembayaran',
      color: Color(0xFFE5001A),
      route: '/retribusi-pasar/pembayaran',
    ),
    _MenuData(
      icon: Icons.history_rounded,
      label: 'Riwayat',
      color: Color(0xFF8B0000),
      route: '/retribusi-pasar/riwayat',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.05,
        children: _menus.map((m) => _MenuTile(menu: m)).toList(),
      ),
    );
  }
}

class _MenuData {
  const _MenuData({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });
  final IconData icon;
  final String label;
  final Color color;
  final String route;
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.menu});
  final _MenuData menu;

  static const _implementedRoutes = {
    '/retribusi-pasar/kontrak',
    '/retribusi-pasar/pasar',
    '/retribusi-pasar/lapak',
    '/retribusi-pasar/permohonan',
    '/retribusi-pasar/penempatan',
    '/retribusi-pasar/tagihan',
    '/retribusi-pasar/pembayaran',
  };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (_implementedRoutes.contains(menu.route)) {
          Navigator.of(context).pushNamed(menu.route);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${menu.label.replaceAll('\n', ' ')} — segera hadir'),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(menu.color, Colors.white, 0.35)!,
                    Color.lerp(menu.color, Colors.black, 0.18)!,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: menu.color.withAlpha(110),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.white.withAlpha(90),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(menu.icon, color: Colors.white, size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              menu.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tagihan Baru Sliver
// ─────────────────────────────────────────────────────────────────────────────
class _TagihanBaruSliver extends StatelessWidget {
  const _TagihanBaruSliver({
    required this.isLoading,
    required this.items,
    this.error,
  });

  final bool isLoading;
  final List<TagihanItem> items;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (error != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            'Gagal memuat tagihan.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline_rounded,
                  color: Colors.green, size: 18),
              SizedBox(width: 8),
              Text(
                'Tidak ada tagihan pasar yang belum dibayar.',
                style: TextStyle(
                  fontSize: 13,
                  color: RetribusiColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) => _TagihanCard(item: items[i]),
        childCount: items.length,
      ),
    );
  }
}

class _TagihanCard extends StatelessWidget {
  const _TagihanCard({required this.item});
  final TagihanItem item;

  @override
  Widget build(BuildContext context) {
    final isOverdue = item.isOverdue;
    final statusColor =
        isOverdue ? RetribusiColors.jatuhTempo : RetribusiColors.belumLunas;
    final statusLabel = isOverdue ? 'JATUH TEMPO' : 'BELUM BAYAR';

    return SurfaceCard(
      onTap: () => Navigator.of(context).pushNamed(
        '/tagihan/item-detail',
        arguments: item,
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 56,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: RetribusiColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RetribusiColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  item.dueDateLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: isOverdue
                        ? RetribusiColors.jatuhTempo
                        : RetribusiColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.formattedAmount,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: RetribusiColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              StatusChip(label: statusLabel, color: statusColor),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Kontrak / SIP Sliver
// ─────────────────────────────────────────────────────────────────────────────
class _KontrakSliver extends StatelessWidget {
  const _KontrakSliver({
    required this.isLoading,
    required this.items,
    this.error,
  });

  final bool isLoading;
  final List<KontrakPasarModel> items;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (error != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            'Gagal memuat kontrak.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Text(
            'Belum ada kontrak/SIP lapak pasar.',
            style: TextStyle(
              fontSize: 13,
              color: RetribusiColors.textSecondary,
            ),
          ),
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) => _KontrakCard(kontrak: items[i]),
        childCount: items.length,
      ),
    );
  }
}

class _KontrakCard extends StatelessWidget {
  const _KontrakCard({required this.kontrak});
  final KontrakPasarModel kontrak;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = switch (kontrak.status.toLowerCase()) {
      'approved' => RetribusiColors.lunas,
      'submitted' => RetribusiColors.jatuhTempo,
      'rejected' || 'cancelled' => Colors.grey,
      _ => RetribusiColors.belumLunas,
    };

    final bool isExpired = kontrak.isExpired;

    return SurfaceCard(
      onTap: () => Navigator.of(context).pushNamed(
        '/retribusi-pasar/kontrak',
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: RetribusiColors.categoryPasar.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.assignment_rounded,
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
                  kontrak.marketName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: RetribusiColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${kontrak.stallCode}${kontrak.stallName != null ? ' · ${kontrak.stallName}' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: RetribusiColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                if (kontrak.sipNumber != null)
                  Text(
                    'SIP: ${kontrak.sipNumber}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: RetribusiColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                if (kontrak.sipValidUntil != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 10,
                        color: isExpired
                            ? RetribusiColors.jatuhTempo
                            : RetribusiColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Berlaku s/d ${kontrak.sipValidUntilLabel}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isExpired
                              ? RetribusiColors.jatuhTempo
                              : RetribusiColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(label: kontrak.statusLabel.toUpperCase(), color: statusColor),
              if (isExpired) ...[
                const SizedBox(height: 4),
                StatusChip(label: 'KADALUARSA', color: RetribusiColors.jatuhTempo),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
