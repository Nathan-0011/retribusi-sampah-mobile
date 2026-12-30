/// HOME PAGE - Dashboard Petugas Sampah Taput
///
/// Design: Modern, Clean, Mobile-first

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Ambil nama petugas dari state auth, fallback jika belum loaded
    final authState = context.read<AuthCubit>().state;
    String userName = 'Petugas';
    if (authState is AuthSuccess) {
      userName = 'Petugas';
    }
    context.read<HomeCubit>().loadDashboard(userName);
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.grabGreen),
              );
            }

              if (state is HomeFailure) {
                return _buildErrorState(state.message);
              }

              if (state is HomeLoaded) {
                return RefreshIndicator(
                  color: AppColors.grabGreen,
                  onRefresh: context.read<HomeCubit>().refresh,
                  child: CustomScrollView(
                    slivers: [
                      // ── Header Bertumpuk Tanpa Celah ──────────────────────
                      SliverToBoxAdapter(
                        child: _HeaderAndStatCard(state: state),
                      ),

                    // ── Quick Actions ──────────────────────────
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: _SectionHeader(title: 'Layanan'),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _QuickActionsGrid(),
                      ),
                    ),

                    // ── Recent Activity ────────────────────────
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: _SectionHeader(
                          title: 'Aktivitas Terbaru',
                          actionLabel: 'Lihat semua',
                        ),
                      ),

                      // ── Aktivitas Terbaru (White Card) ────────────────────────────────
                      SliverToBoxAdapter(
                        child: Transform.translate(
                          offset: const Offset(0, -10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Aktivitas Terbaru',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.grabTextPrimary,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () =>
                                          context.go(AppRoutes.riwayat),
                                      child: const Text(
                                        'Lihat semua',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.grabGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _RecentActivityList(activities: state.activities),
                            ],
                          ),
                        ),
                      ),

                      // ── Banner Bawah ───────────────────────────────────
                      SliverToBoxAdapter(
                        child: Transform.translate(
                          offset: const Offset(0, 0),
                          child: const Padding(
                            padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
                            child: _BottomBanner(),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEEE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.wifi_off_rounded,
                size: 36, color: Color(0xFFE82C2C)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gagal memuat data',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.grabTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: context.read<HomeCubit>().loadDashboard,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text(AppStrings.retryButton),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.grabGreen,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Grab-style Custom App Bar ─────────────────────────────────────────────────

class _GrabAppBar extends StatelessWidget {
  const _GrabAppBar({required this.userName});
  final String userName;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: AppColors.grabDivider,
      expandedHeight: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(color: Colors.white),
      ),
      title: Row(
        children: [
          // Grab-style logo badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.grabGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.recycling_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 64, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.grabTextSecondary),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.read<HomeCubit>().refresh(),
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.grabGreen),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
}

// ─── Header & Stat Card Overlap ───────────────────────────────────────────────

class _HeaderAndStatCard extends StatelessWidget {
  const _HeaderAndStatCard({required this.state});
  final HomeLoaded state;

  void _showNotificationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.notifications_active_rounded,
                      color: AppColors.grabGreen, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Notifikasi Terbaru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.grabTextPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(color: AppColors.grabDivider),
            Expanded(
              child: state.complaints.isEmpty
                  ? const Center(
                      child: Text('Tidak ada komplain baru',
                          style: TextStyle(color: AppColors.grabTextHint)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: state.complaints.length,
                      itemBuilder: (context, index) {
                        final komplain = state.complaints[index];
                        return _buildNotificationItem(
                          context: context,
                          icon: Icons.report_problem_rounded,
                          iconColor: Colors.orange,
                          title: 'Komplain Baru: ${komplain.nomorKomplain}',
                          description: komplain.deskripsi,
                          time: DateFormat('dd MMM yyyy, HH:mm')
                              .format(komplain.tanggalKomplain),
                          onTap: () {
                            Navigator.pop(context);
                            context.go(AppRoutes.komplain);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

  Widget _buildNotificationItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required String time,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grabDivider),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.grabTextPrimary)),
                    const SizedBox(height: 4),
                    Text(description,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.grabTextSecondary,
                            height: 1.4)),
                    const SizedBox(height: 6),
                    Text(time,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grabTextHint)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.grabTextHint),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    return Column(
      children: [
        // Green Header
        Container(
          width: double.infinity,
          height: 160 + statusBarHeight,
          decoration: const BoxDecoration(
            color: AppColors.grabGreen,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          padding: EdgeInsets.fromLTRB(20, statusBarHeight + 16, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_greeting()},',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.userName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Petugas Retribusi Sampah',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              // Notification Icon
              GestureDetector(
                onTap: () => _showNotificationBottomSheet(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_rounded,
                          color: Colors.white, size: 24),
                      if (state.complaints.isNotEmpty)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${state.complaints.length}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // White Card Overlapping (Using Transform to pull it UP without leaving gap)
        Transform.translate(
          offset: const Offset(0, -50),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Text(
                          'Ringkasan Hari',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.grabTextPrimary),
                        ),
                        Text(
                          ' Ini',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.grabTextSecondary),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: AppColors.grabGreenLight,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.local_shipping_rounded,
                          size: 16, color: AppColors.grabGreen),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                      .format(DateTime.now()),
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.grabTextHint),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StatItem(
                      value: state.totalTagihan.toString(),
                      label: 'Total Tagihan',
                      subLabel: 'Data real',
                      icon: Icons.receipt_long_rounded,
                      color: const Color(0xFF1565C0),
                    ),
                    _StatItem(
                      value: state.tagihanJatuhTempo.toString(),
                      label: 'Belum Bayar',
                      subLabel: 'Belum lunas',
                      icon: Icons.timer_outlined,
                      color: const Color(0xFFE65100),
                    ),
                    _StatItem(
                      value: state.totalSudahTerbayar.toString(),
                      label: 'Sudah Terbayar',
                      subLabel: 'Lunas',
                      icon: Icons.check_circle_outline_rounded,
                      color: const Color(0xFF2E7D32),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 19) return 'Selamat Sore';
    return 'Selamat Malam';
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.subLabel,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final String subLabel;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.grabTextSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          subLabel,
          style: const TextStyle(fontSize: 8, color: AppColors.grabTextHint),
        ),
      ],
    );
  }
}

// ─── Quick Actions Grid ─────────────────────────────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  _QuickActionsGrid();

  final _actions = const [
    _ActionData(
      icon: Icons.receipt_long_rounded,
      label: 'Tagihan',
      color: Color(0xFF00B14F),
      bgColor: Color(0xFFE8F8EE),
      route: AppRoutes.tagihan,
    ),
    _ActionData(
      icon: Icons.payments_rounded,
      label: 'Pembayaran',
      color: Color(0xFF2196F3),
      bgColor: Color(0xFFE3F2FD),
      route: AppRoutes.pembayaran,
    ),
    _ActionData(
      icon: Icons.history_rounded,
      label: 'Riwayat',
      color: Color(0xFFFF8C00),
      bgColor: Color(0xFFFFF3E0),
      route: AppRoutes.tagihan,
    ),
    _ActionData(
      icon: Icons.bar_chart_rounded,
      label: 'Laporan',
      color: Color(0xFF9C27B0),
      bgColor: Color(0xFFF3E5F5),
      route: AppRoutes.home,
    ),
    _ActionData(
      icon: Icons.map_outlined,
      label: 'Zona Tarif',
      color: Color(0xFF00ACC1),
      bgColor: Color(0xFFE0F7FA),
      route: AppRoutes.zonaTarif,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      children: _actions
          .map((action) => _QuickActionItem(action: action))
          .toList(),
    );
  }
}

class _ActionData {
  const _ActionData({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.route,
  });
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final String route;
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({required this.action});
  final _ActionData action;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(action.route),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: action.bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(action.icon, color: action.color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            action.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grabTextPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Section Header ─────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.actionLabel});
  final String title;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.grabTextPrimary,
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: () => context.go(AppRoutes.tagihan),
            child: Text(
              actionLabel!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.grabGreen,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Recent Activity Placeholder ────────────────────────────────────────────────

class _RecentActivityList extends StatelessWidget {
  _RecentActivityList();

  final _activities = [
    _ActivityItem(
      name: 'Budi Santoso',
      address: 'Jl. Merdeka No. 12',
      amount: 25000,
      status: 'Jatuh Tempo',
      statusColor: const Color(0xFFFF8C00),
      daysLeft: 2,
    ),
    _ActivityItem(
      name: 'Sari Dewi',
      address: 'Jl. Pahlawan No. 5',
      amount: 30000,
      status: 'Belum Lunas',
      statusColor: const Color(0xFFE82C2C),
      daysLeft: 7,
    ),
    _ActivityItem(
      name: 'Ahmad Fauzi',
      address: 'Jl. Sudirman No. 88',
      amount: 20000,
      status: 'Lunas',
      statusColor: const Color(0xFF00B14F),
      daysLeft: 0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _activities
            .map((item) => _ActivityCard(item: item))
            .toList(),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(
      {required this.label,
      required this.subtitle,
      required this.icon,
      required this.color,
      required this.bgColor,
      required this.route});
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String route;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.item});
  final _MenuItem item;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context.go(item.route),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: item.bgColor,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              item.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.grabTextPrimary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                color: AppColors.grabTextHint,
                height: 1.2,
              ),
            ),
          ],
        ),
      );
}

// ─── Recent Activity List (White Card) ──────────────────────────────────────

class _RecentActivityList extends StatelessWidget {
  const _RecentActivityList({required this.activities});
  final List<ActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(
          child: Text('Belum ada aktivitas terbaru',
              style: TextStyle(color: AppColors.grabTextHint)),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(
          activities.length > 3 ? 3 : activities.length,
          (index) {
            final item = activities[index];
            final isLast =
                index == (activities.length > 3 ? 2 : activities.length - 1);
            return Column(
              children: [
                _ActivityCard(item: item),
                if (!isLast)
                  const Divider(
                      color: AppColors.grabDivider,
                      height: 1,
                      thickness: 1,
                      indent: 70,
                      endIndent: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.item});
  final ActivityItem item;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: item.bgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.grabTextPrimary)),
                  const SizedBox(height: 4),
                  Text(item.subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.grabTextHint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (item.amount.isNotEmpty)
                  Text(
                    item.amount,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: item.color),
                  ),
                if (item.amount.isNotEmpty) const SizedBox(height: 4),
                Text(item.time,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grabTextHint)),
              ],
            ),
          ],
        ),
      );
}

// ─── Bottom Banner ──────────────────────────────────────────────────────────

class _BottomBanner extends StatelessWidget {
  const _BottomBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.grabGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.grabGreen.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.local_shipping_rounded,
              size: 100,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Retribusi Sampah untuk\nTaput Bersih & Nyaman',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Dengan retribusi tepat waktu,\nlingkungan kita lebih sehat.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go(AppRoutes.scan),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.grabGreen,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                ),
                child: const Text(
                  'Mulai Bertugas',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
