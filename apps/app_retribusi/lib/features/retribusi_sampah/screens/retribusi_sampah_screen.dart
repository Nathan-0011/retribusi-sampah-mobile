import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../repositories/retribusi_sampah_repository.dart';

/// Dashboard Retribusi Sampah — sub-modul retribusi kebersihan
///
/// Sections:
///   1. SliverAppBar amber gradient (ringkasan: tagihan baru, langganan aktif)
///   2. Sub-menu: Tarif, Langganan, Tagihan, Pembayaran, Komplain
///   3. Tagihan Baru (dari my-bills kategori SAMPAH)
class RetribusiSampahScreen extends StatefulWidget {
  const RetribusiSampahScreen({super.key});

  @override
  State<RetribusiSampahScreen> createState() => _RetribusiSampahScreenState();
}

class _RetribusiSampahScreenState extends State<RetribusiSampahScreen> {
  final _repo = RetribusiSampahRepository();

  RetribusiSampahSummary? _summary;
  List<TagihanItem> _tagihan = [];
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
      final (summary, billResult) = await (
        _repo.getSummary(),
        _repo.getMySampahBills(limit: 5),
      ).wait;
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _tagihan = billResult.items;
        _tagihanTotal = billResult.total;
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
          color: RetribusiColors.categorySampah,
          child: CustomScrollView(
            slivers: [
              _SampahHeader(
                isLoading: _isLoading,
                tagihanBaru: _isLoading ? null : _tagihanTotal,
                langgananAktif: _isLoading ? null : (_summary?.langgananAktif ?? 0),
              ),
              SliverToBoxAdapter(child: _SubMenu()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Tagihan Baru',
                  actionLabel: 'Lihat Semua',
                  onAction: () => Navigator.of(context).pushNamed('/tagihan'),
                ),
              ),
              _TagihanBaruSliver(
                isLoading: _isLoading,
                error: _error,
                items: _tagihan,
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
class _SampahHeader extends StatelessWidget {
  const _SampahHeader({
    required this.isLoading,
    this.tagihanBaru,
    this.langgananAktif,
  });

  final bool isLoading;
  final int? tagihanBaru;
  final int? langgananAktif;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.categorySampah,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: ClipPath(
          clipper: _SampahWaveClipper(),
          child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFB45309),
                Color(0xFFD97706),
                Color(0xFFF59E0B),
              ],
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
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Retribusi Sampah',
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
                        label: 'Tagihan Baru',
                        value: isLoading ? '--' : '${tagihanBaru ?? 0}',
                        icon: Icons.receipt_long_rounded,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Langganan Aktif',
                        value: isLoading ? '--' : '${langgananAktif ?? 0}',
                        icon: Icons.subscriptions_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
      title: const Text(
        'Retribusi Sampah',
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
// Sub-Menu — 5 menu dalam grid 3 kolom
// ─────────────────────────────────────────────────────────────────────────────
class _SubMenu extends StatelessWidget {
  static const _menus = [
    _MenuData(
      icon: Icons.price_change_rounded,
      label: 'Tarif\nRetribusi',
      color: Color(0xFF10B981),
      route: '/retribusi-sampah/tarif',
    ),
    _MenuData(
      icon: Icons.subscriptions_rounded,
      label: 'Langganan',
      color: Color(0xFF059669),
      route: '/retribusi-sampah/langganan',
    ),
    _MenuData(
      icon: Icons.receipt_long_rounded,
      label: 'Tagihan',
      color: Color(0xFF0EA5E9),
      route: '/retribusi-sampah/tagihan',
    ),
    _MenuData(
      icon: Icons.payments_rounded,
      label: 'Pembayaran',
      color: Color(0xFF8B5CF6),
      route: '/retribusi-sampah/pembayaran',
    ),
    _MenuData(
      icon: Icons.report_problem_outlined,
      label: 'Komplain',
      color: Color(0xFFE5001A),
      route: '/retribusi-sampah/komplain',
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

  static const _activeRoutes = {
    '/retribusi-sampah/tarif',
    '/retribusi-sampah/langganan',
    '/retribusi-sampah/tagihan',
    '/retribusi-sampah/pembayaran',
    '/retribusi-sampah/komplain',
  };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (_activeRoutes.contains(menu.route)) {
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
                'Tidak ada tagihan sampah yang belum dibayar.',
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
// Wave Clipper
// ─────────────────────────────────────────────────────────────────────────────
class _SampahWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final h = size.height;
    final w = size.width;
    path.lineTo(0, h - 36);
    path.quadraticBezierTo(w * 0.25, h + 12, w * 0.5, h - 18);
    path.quadraticBezierTo(w * 0.75, h - 48, w, h - 24);
    path.lineTo(w, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
