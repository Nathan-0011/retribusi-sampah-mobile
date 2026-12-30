import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/quick_action_button.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../cubit/dashboard_cubit.dart';
import '../data/dashboard_repository.dart';
import '../models/tagihan_summary.dart';

/// Layar beranda dashboard — terinspirasi home screen myTelkomsel
/// Sections:
///  1. SliverAppBar gradient merah (greeting + total tagihan)
///  2. Quick action grid (4 aksi)
///  3. Kartu ringkasan per kategori retribusi
///  4. Tagihan terbaru
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dio = ApiClient.instance(tokenStorage: TokenStorage());
    return BlocProvider(
      create: (_) => DashboardCubit(DashboardRepository(dio))..load(),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: CustomScrollView(
          slivers: [
            _HeroHeader(),
            SliverToBoxAdapter(child: _QuickActions()),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(child: _PromoBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Kategori Retribusi',
                actionLabel: 'Lihat Semua',
                onAction: () {},
              ),
            ),
            SliverToBoxAdapter(child: _KategoriRow()),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Tagihan Terbaru',
                actionLabel: 'Lihat Semua',
                onAction: () {},
              ),
            ),
            _TagihanTerbaru(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Header (Sliver) — gradient merah, greeting, jumlah tagihan
// ─────────────────────────────────────────────────────────────────────────────
class _HeroHeader extends StatefulWidget {
  @override
  State<_HeroHeader> createState() => _HeroHeaderState();
}

class _HeroHeaderState extends State<_HeroHeader> {
  String _displayName = '';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final token = await TokenStorage().read();
    if (mounted && token != null && token.displayName.isNotEmpty) {
      setState(() => _displayName = token.displayName);
    }
  }

  String get _initials {
    if (_displayName.isEmpty) return '?';
    final parts = _displayName.trim().split(RegExp(r'[\s._]+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return _displayName.substring(0, _displayName.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      stretch: true,
      backgroundColor: RetribusiColors.primary,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: ClipPath(
          clipper: _HeroWaveClipper(),
          child: Container(
            decoration: const BoxDecoration(gradient: RetribusiColors.heroGradient),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: greeting + notif bell + avatar
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Selamat Datang,',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _displayName.isNotEmpty ? _displayName : '...',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Avatar circle
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withAlpha(180), width: 2),
                          ),
                          child: Center(
                            child: Text(
                              _initials,
                              style: const TextStyle(
                                color: RetribusiColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  // Total tagihan card — data dari backend
                  BlocBuilder<DashboardCubit, DashboardState>(
                    builder: (context, state) {
                      final totalText = state is DashboardLoaded
                          ? state.summary.formattedTotal
                          : (state is DashboardLoading ? '...' : 'Rp 0');
                      final jumlahText = state is DashboardLoaded
                          ? '${state.summary.jumlahBelumLunas} tagihan'
                          : '...';
                      final overdueCount = state is DashboardLoaded
                          ? state.summary.jumlahJatuhTempo
                          : 0;

                      return GradientCard(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0x33FFFFFF),
                            Color(0x1AFFFFFF),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        borderRadius: 16,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Tagihan Belum Lunas',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    totalText,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _PillInfo(
                                          label: jumlahText,
                                          icon: Icons.receipt),
                                      if (overdueCount > 0) ...[
                                        const SizedBox(width: 8),
                                        _PillInfo(
                                          label: '$overdueCount jatuh tempo',
                                          icon: Icons.warning_amber_rounded,
                                          isDanger: true,
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Bayar\nSekarang',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: RetribusiColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
      // Collapsed title bar
      title: const Text(
        'Retribusi Taput',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).pushNamed('/notifikasi'),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Wave clipper — distinctive myTelkomsel curved hero bottom
// ─────────────────────────────────────────────────────────────────────────────
class _HeroWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 36);
    path.quadraticBezierTo(
      size.width * 0.25, size.height + 12,
      size.width * 0.5, size.height - 18,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height - 48,
      size.width, size.height - 24,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Promo Banner — horizontal scroll info cards (mirip myTelkomsel promo)
// ─────────────────────────────────────────────────────────────────────────────
class _PromoBanner extends StatefulWidget {
  @override
  State<_PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<_PromoBanner> {
  late final PageController _pageController;
  late final Timer _timer;
  int _currentPage = 0;

  static const _items = [
    _PromoData(
      title: 'Bayar Tepat Waktu',
      subtitle: 'Hindari denda & sanksi',
      icon: Icons.access_time_filled_rounded,
      gradient: LinearGradient(
        colors: [Color(0xFFE5001A), Color(0xFFFF0055)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _PromoData(
      title: 'Daftar Langganan',
      subtitle: 'Kelola unit usaha Anda',
      icon: Icons.add_business_rounded,
      gradient: LinearGradient(
        colors: [Color(0xFF059669), Color(0xFF34D399)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    _PromoData(
      title: 'Cek Tunggakan',
      subtitle: 'Lunasi sebelum jatuh tempo',
      icon: Icons.warning_amber_rounded,
      gradient: LinearGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      final next = (_currentPage + 1) % _items.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 96,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _items.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _PromoBannerCard(data: _items[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_items.length, (i) {
            final active = i == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? RetribusiColors.primary
                    : RetribusiColors.primary.withAlpha(50),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _PromoData {
  const _PromoData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({required this.data});
  final _PromoData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: data.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: data.gradient.colors.first.withAlpha(60),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillInfo extends StatelessWidget {
  const _PillInfo({
    required this.label,
    required this.icon,
    this.isDanger = false,
  });

  final String label;
  final IconData icon;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDanger
            ? const Color(0x33FF8C00)
            : Colors.white.withAlpha(40),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Actions Grid — 4 tombol di bawah hero
// ─────────────────────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          QuickActionButton(
            icon: Icons.store_mall_directory_rounded,
            label: 'Pasar',
            color: RetribusiColors.categoryPasar,
            onTap: () => Navigator.of(context).pushNamed('/retribusi-pasar'),
          ),
          QuickActionButton(
            icon: Icons.business_rounded,
            label: 'Sewa Aset',
            color: RetribusiColors.categoryAset,
            onTap: () => Navigator.of(context).pushNamed('/sewa-aset'),
          ),
          QuickActionButton(
            icon: Icons.delete_outline_rounded,
            label: 'Sampah',
            color: RetribusiColors.categorySampah,
            onTap: () => Navigator.of(context).pushNamed('/retribusi-sampah'),
          ),
          QuickActionButton(
            icon: Icons.more_horiz_rounded,
            label: 'Lainnya',
            color: RetribusiColors.categoryLainnya,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Kategori Row — horizontal scroll kartu per kategori (data dari backend)
// ─────────────────────────────────────────────────────────────────────────────
class _KategoriRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: CircularProgressIndicator(
                color: RetribusiColors.primary,
                strokeWidth: 2,
              ),
            ),
          );
        }

        if (state is DashboardFailure) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: Text('Gagal memuat kategori'),
            ),
          );
        }

        if (state is! DashboardLoaded) return const SizedBox(height: 130);

        final perKategori = state.summary.perKategori;
        if (perKategori.isEmpty) {
          return const SizedBox(
            height: 130,
            child: Center(
              child: Text(
                'Belum ada data kategori tagihan',
                style: TextStyle(color: Color(0xFF9E9E9E)),
              ),
            ),
          );
        }

        final items = perKategori.entries.map((e) {
          final total = e.value.fold(0, (sum, t) => sum + t.amount);
          return _KategoriData(
            label: _labelForCategory(e.key),
            icon: _iconForCategory(e.key),
            color: _colorForCategory(e.key),
            jumlah: e.value.length,
            nominal: _formatRupiah(total),
          );
        }).toList();

        return SizedBox(
          height: 130,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _KategoriCard(data: items[i]),
          ),
        );
      },
    );
  }
}

class _KategoriData {
  const _KategoriData({
    required this.label,
    required this.icon,
    required this.color,
    required this.jumlah,
    required this.nominal,
  });
  final String label;
  final IconData icon;
  final Color color;
  final int jumlah;
  final String nominal;
}

class _KategoriCard extends StatelessWidget {
  const _KategoriCard({required this.data});
  final _KategoriData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: data.color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, color: data.color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      color: RetribusiColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                data.nominal,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: RetribusiColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${data.jumlah} tagihan',
                style: TextStyle(
                  fontSize: 11,
                  color: data.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tagihan Terbaru List — data dari backend
// ─────────────────────────────────────────────────────────────────────────────
class _TagihanTerbaru extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _TagihanCardSkeleton(),
              childCount: 3,
            ),
          );
        }

        if (state is DashboardFailure) {
          return SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_rounded,
                      color: Colors.grey, size: 40),
                  const SizedBox(height: 8),
                  const Text('Gagal memuat tagihan'),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        context.read<DashboardCubit>().load(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is! DashboardLoaded) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final items = state.summary.terbaru;
        if (items.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              child: Column(
                children: [
                  Icon(Icons.inbox_outlined,
                      color: Color(0xFFBDBDBD), size: 48),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada tagihan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tagihan Anda akan muncul di sini',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFFBDBDBD),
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
      },
    );
  }
}

// Skeleton placeholder saat loading
class _TagihanCardSkeleton extends StatelessWidget {
  const _TagihanCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
              width: 4,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.grey.withAlpha(40),
                borderRadius: BorderRadius.circular(4),
              )),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    height: 12,
                    width: 180,
                    color: Colors.grey.withAlpha(40)),
                const SizedBox(height: 6),
                Container(
                    height: 10,
                    width: 120,
                    color: Colors.grey.withAlpha(30)),
                const SizedBox(height: 6),
                Container(
                    height: 10,
                    width: 100,
                    color: Colors.grey.withAlpha(30)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                  height: 14,
                  width: 80,
                  color: Colors.grey.withAlpha(40)),
              const SizedBox(height: 8),
              Container(
                  height: 20,
                  width: 70,
                  color: Colors.grey.withAlpha(30)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagihanCard extends StatelessWidget {
  const _TagihanCard({required this.item});
  final TagihanItem item;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = switch (item.status) {
      TagihanStatus.paid => ('LUNAS', RetribusiColors.lunas),
      TagihanStatus.overdue => ('JATUH TEMPO', RetribusiColors.jatuhTempo),
      TagihanStatus.unpaid => ('BELUM LUNAS', RetribusiColors.belumLunas),
    };

    return SurfaceCard(
      onTap: () => Navigator.of(context).pushNamed(
        '/tagihan/item-detail',
        arguments: item,
      ),
      child: Row(
        children: [
          // Left accent bar
          Container(
            width: 4,
            height: 52,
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
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.dueDateLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: item.isOverdue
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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
String _labelForCategory(String cat) => switch (cat) {
      'PASAR' => 'Retribusi Pasar',
      'ASET' => 'Sewa Aset',
      'SAMPAH' => 'Retribusi Sampah',
      _ => 'Lainnya',
    };

IconData _iconForCategory(String cat) => switch (cat) {
      'PASAR' => Icons.store_mall_directory_rounded,
      'ASET' => Icons.business_rounded,
      'SAMPAH' => Icons.delete_outline_rounded,
      _ => Icons.more_horiz_rounded,
    };

Color _colorForCategory(String cat) => switch (cat) {
      'PASAR' => RetribusiColors.categoryPasar,
      'ASET' => RetribusiColors.categoryAset,
      'SAMPAH' => RetribusiColors.categorySampah,
      _ => RetribusiColors.categoryLainnya,
    };

String _formatRupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]}.',
      );
  return 'Rp $formatted';
}
