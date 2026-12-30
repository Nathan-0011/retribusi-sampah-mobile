import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../models/permohonan_model.dart';
import '../models/sewa_aset_summary.dart';
import '../repositories/permohonan_repository.dart';
import '../repositories/sewa_aset_bill_repository.dart';

/// Dashboard Sewa Aset — sub-modul retribusi sewa aset daerah
/// Sections:
///   1. SliverAppBar merah gradient (ringkasan: aset aktif, tagihan baru, permohonan)
///   2. Sub-menu: Aset, Tarif Aset, Permohonan, Perjanjian, Tagihan, Pembayaran
///   3. Tagihan Baru (dari my-asset-bills?limit=3&status=unpaid)
///   4. Permohonan Baru (dari my-applications?per_page=3)
class SewaAsetScreen extends StatefulWidget {
  const SewaAsetScreen({super.key});

  @override
  State<SewaAsetScreen> createState() => _SewaAsetScreenState();
}

class _SewaAsetScreenState extends State<SewaAsetScreen> {
  final _repo = PermohonanRepository();
  final _billRepo = SewaAsetBillRepository();

  SewaAsetSummary? _summary;
  List<TagihanItem> _tagihan = [];
  List<PermohonanModel> _permohonan = [];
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
      final (summary, billResult, appResult) = await (
        _repo.getSummary(),
        _billRepo.getMyAssetBills(limit: 3, status: 'unpaid'),
        _repo.getMyApplications(perPage: 3),
      ).wait;
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _tagihan = billResult.items;
        _tagihanTotal = billResult.total;
        _permohonan = appResult.items;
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
              _SewaAsetHeader(
                isLoading: _isLoading,
                asetAktif: _summary?.asetAktif,
                tagihanBaru: _isLoading ? null : _tagihanTotal,
                permohonanBaru: _summary?.permohonanBaru,
              ),
              SliverToBoxAdapter(child: _SubMenu()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Tagihan Baru',
                  actionLabel: 'Lihat Semua',
                  onAction: () {},
                ),
              ),
              _TagihanBaruSliver(
                isLoading: _isLoading,
                error: _error,
                items: _tagihan,
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Permohonan Baru',
                  actionLabel: 'Lihat Semua',
                  onAction: () =>
                      Navigator.of(context).pushNamed('/sewa-aset/permohonan'),
                ),
              ),
              _PermohonanBaruSliver(
                isLoading: _isLoading,
                error: _error,
                items: _permohonan,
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
// Hero Header — merah gradient, ringkasan aset aktif
// ─────────────────────────────────────────────────────────────────────────────
class _SewaAsetHeader extends StatelessWidget {
  const _SewaAsetHeader({
    required this.isLoading,
    this.asetAktif,
    this.tagihanBaru,
    this.permohonanBaru,
  });

  final bool isLoading;
  final int? asetAktif;
  final int? tagihanBaru;
  final int? permohonanBaru;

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
                        child: const Icon(Icons.business_rounded,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Sewa Aset Daerah',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Ringkasan stats
                  Row(
                    children: [
                      _StatCard(
                          label: 'Aset Aktif',
                          value: isLoading ? '--' : '${asetAktif ?? 0}',
                          icon: Icons.domain),
                      const SizedBox(width: 12),
                      _StatCard(
                          label: 'Tagihan Baru',
                          value: isLoading ? '--' : '${tagihanBaru ?? 0}',
                          icon: Icons.receipt_long_rounded),
                      const SizedBox(width: 12),
                      _StatCard(
                          label: 'Permohonan',
                          value: isLoading ? '--' : '${permohonanBaru ?? 0}',
                          icon: Icons.assignment_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Sewa Aset',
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
// Sub-Menu — 6 menu dalam 2×3 grid
// ─────────────────────────────────────────────────────────────────────────────
class _SubMenu extends StatelessWidget {
  static const _menus = [
    _MenuData(
        icon: Icons.corporate_fare_rounded,
        label: 'Aset',
        color: Color(0xFFE5001A),
        route: '/sewa-aset/aset'),
    _MenuData(
        icon: Icons.sell_rounded,
        label: 'Tarif Aset',
        color: Color(0xFFF97316),
        route: '/sewa-aset/tarif'),
    _MenuData(
        icon: Icons.note_add_rounded,
        label: 'Permohonan',
        color: Color(0xFF3B82F6),
        route: '/sewa-aset/permohonan'),
    _MenuData(
        icon: Icons.handshake_rounded,
        label: 'Perjanjian',
        color: Color(0xFF8B5CF6),
        route: '/sewa-aset/perjanjian'),
    _MenuData(
        icon: Icons.request_quote_rounded,
        label: 'Tagihan',
        color: Color(0xFF10B981),
        route: '/sewa-aset/tagihan'),
    _MenuData(
        icon: Icons.account_balance_wallet_rounded,
        label: 'Pembayaran',
        color: Color(0xFF0EA5E9),
        route: '/sewa-aset/pembayaran'),
    _MenuData(
        icon: Icons.support_agent_rounded,
        label: 'Komplain',
        color: Color(0xFFE5001A),
        route: '/sewa-aset/komplain'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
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

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Navigasi ke sub-halaman yang sudah ada routenya,
        // sisanya tampilkan snackbar "segera hadir"
        const implementedRoutes = {'/sewa-aset/aset', '/sewa-aset/permohonan', '/sewa-aset/tarif', '/sewa-aset/perjanjian', '/sewa-aset/tagihan', '/sewa-aset/pembayaran', '/sewa-aset/komplain'};
        if (implementedRoutes.contains(menu.route)) {
          Navigator.of(context).pushNamed(menu.route);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${menu.label} — segera hadir'),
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
            // 3D glossy icon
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
                  // Top gloss highlight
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
                    child: Icon(
                      menu.icon,
                      color: Colors.white,
                      size: 22,
                      shadows: const [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              menu.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
                height: 1.2,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tagihan Baru — data dari my-asset-bills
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
    if (items.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Text(
            'Tidak ada tagihan sewa aset yang belum dibayar.',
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
                    fontSize: 11,
                    color: RetribusiColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 11,
                        color: isOverdue
                            ? RetribusiColors.jatuhTempo
                            : RetribusiColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        item.dueDateLabel,
                        style: TextStyle(
                          fontSize: 11,
                          color: isOverdue
                              ? RetribusiColors.jatuhTempo
                              : RetribusiColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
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
// Permohonan Baru — data dari my-applications
// ─────────────────────────────────────────────────────────────────────────────
class _PermohonanBaruSliver extends StatelessWidget {
  const _PermohonanBaruSliver({
    required this.isLoading,
    required this.items,
    this.error,
  });

  final bool isLoading;
  final List<PermohonanModel> items;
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
    if (items.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Text(
            'Belum ada permohonan sewa aset.',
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
        (context, i) => _PermohonanCard(item: items[i]),
        childCount: items.length,
      ),
    );
  }
}

class _PermohonanCard extends StatelessWidget {
  const _PermohonanCard({required this.item});
  final PermohonanModel item;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(item.status);
    final tanggal = _formatDate(item.submittedAt ?? item.createdAt);

    return SurfaceCard(
      onTap: () => Navigator.of(context)
          .pushNamed('/sewa-aset/permohonan/detail', arguments: item),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: RetribusiColors.categoryAset.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.assignment_rounded,
              color: RetribusiColors.categoryAset,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.noSurat,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: RetribusiColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(label: item.statusLabel, color: statusColor),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Aset #${item.assetId}${item.assetName != null ? ' • ${item.assetName}' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: RetribusiColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      item.applicationTypeLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.calendar_today_rounded,
                        size: 11,
                        color: RetribusiColors.textSecondary),
                    const SizedBox(width: 3),
                    Text(
                      tanggal,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _statusColor(String status) => switch (status) {
        'draft'                                        => RetribusiColors.textSecondary,
        'submitted'                                    => RetribusiColors.categoryAset,
        'approved_kasubbid' || 'approved_kabid'        => RetribusiColors.jatuhTempo,
        'approved_kaban' || 'approved'                 => RetribusiColors.lunas,
        'rejected'                                     => RetribusiColors.belumLunas,
        'cancelled'                                    => const Color(0xFF9CA3AF),
        _                                              => RetribusiColors.menunggu,
      };

  String _formatDate(String? iso) {    if (iso == null) return '-';
    try {
      final d = DateTime.parse(iso);
      const bulan = [
        '',
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
      ];
      return '${d.day} ${bulan[d.month]} ${d.year}';
    } catch (_) {
      return iso.substring(0, 10);
    }
  }
}
