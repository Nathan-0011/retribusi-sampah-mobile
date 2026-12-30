/// KOMPLAIN RECENT LIST - Widget untuk menampilkan komplain terbaru di dashboard
///
/// Mirip dengan _RecentActivityList tapi untuk komplain data

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../komplain/komplain.dart';

// ─── EXPORTED: Complain List Widget ─────────────────────────────────────────
class RecentKomplainList extends StatelessWidget {
  const RecentKomplainList({super.key});

  final List<_KomplainItem> _komplains = const [
    _KomplainItem(
      nomorKomplain: 'KMP-2026-0001',
      subjek: 'Sampah tidak terambil',
      alamat: 'Jl. Merdeka No. 12',
      status: KomplainStatus.baru,
      daysAgo: 2,
    ),
    _KomplainItem(
      nomorKomplain: 'KMP-2026-0002',
      subjek: 'Layanan terlambat',
      alamat: 'Jl. Pahlawan No. 5',
      status: KomplainStatus.diproses,
      daysAgo: 5,
    ),
    _KomplainItem(
      nomorKomplain: 'KMP-2026-0003',
      subjek: 'Kualitas tempat sampah',
      alamat: 'Jl. Sudirman No. 88',
      status: KomplainStatus.selesai,
      daysAgo: 10,
    ),
  ];

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: _komplains
              .map((item) => _KomplainCard(
                    item: item,
                    onTap: () => context.go(AppRoutes.komplain),
                  ))
              .toList(),
        ),
      );
}

class _KomplainItem {
  const _KomplainItem({
    required this.nomorKomplain,
    required this.subjek,
    required this.alamat,
    required this.status,
    required this.daysAgo,
  });
  final String nomorKomplain;
  final String subjek;
  final String alamat;
  final KomplainStatus status;
  final int daysAgo;
}

class _KomplainCard extends StatelessWidget {
  const _KomplainCard({
    required this.item,
    required this.onTap,
  });
  final _KomplainItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusLabel = item.status.label;
    final statusColor = Color(item.status.colorValue);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.grabDivider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar with initial
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.flag_outlined,
                size: 20,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nomor + Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.nomorKomplain,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextHint,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Subjek
                  Text(
                    item.subjek,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.grabTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Alamat
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: AppColors.grabTextHint),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          item.alamat,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grabTextHint,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Days ago
                  Text(
                    '${item.daysAgo} hari yang lalu',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.grabTextSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                size: 20, color: AppColors.grabTextHint),
          ],
        ),
      ),
    );
  }
}

/// Notification Sheet - Bottom sheet menampilkan komplain + aktivitas terbaru
void showNotificationSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pemberitahuan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.grabTextPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grabTextHint,
                  ),
                ),
              ],
            ),
          ),

          // Divider
          const Divider(
            height: 0.5,
            color: AppColors.grabDivider,
            thickness: 0.5,
          ),

          // Content - Tab-like selector
          _NotificationContent(
            parentContext: context,
          ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}

class _NotificationContent extends StatefulWidget {
  const _NotificationContent({
    required this.parentContext,
  });

  final BuildContext parentContext;

  @override
  State<_NotificationContent> createState() => _NotificationContentState();
}

class _NotificationContentState extends State<_NotificationContent> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tab buttons
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(
                    label: 'Komplain',
                    isActive: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTabButton(
                    label: 'Aktivitas',
                    isActive: _selectedTab == 1,
                    onTap: () => setState(() => _selectedTab = 1),
                  ),
                ),
              ],
            ),
          ),

          // Content
          if (_selectedTab == 0)
            _buildKomplainList(context)
          else
            _buildAktivitasList(context),

          const SizedBox(height: 16),
        ],
      );

  Widget _buildTabButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? AppColors.grabGreen : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color:
                  isActive ? AppColors.grabGreen : AppColors.grabTextSecondary,
            ),
          ),
        ),
      );

  Widget _buildKomplainList(BuildContext context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildNotificationItem(
                icon: Icons.flag_outlined,
                iconColor: const Color(0xFF2196F3),
                title: 'Komplain Baru - KMP-2026-0001',
                subtitle: 'Sampah tidak terambil di Jl. Merdeka',
                time: '2 jam yang lalu',
                onTap: () {
                  Navigator.pop(widget.parentContext);
                  widget.parentContext.go(AppRoutes.komplain);
                },
              ),
              _buildNotificationItem(
                icon: Icons.flag_outlined,
                iconColor: const Color(0xFFFFA500),
                title: 'Komplain Diproses - KMP-2026-0002',
                subtitle: 'Layanan terlambat di Jl. Pahlawan',
                time: '5 hari yang lalu',
                onTap: () {
                  Navigator.pop(widget.parentContext);
                  widget.parentContext.go(AppRoutes.komplain);
                },
              ),
            ],
          ),
        ),
      );

  Widget _buildAktivitasList(BuildContext context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildNotificationItem(
                icon: Icons.check_circle_outlined,
                iconColor: const Color(0xFF00B14F),
                title: 'Pembayaran Diterima - Rp 25.000',
                subtitle: 'Budi Santoso - Jl. Merdeka No. 12',
                time: 'Hari ini',
                onTap: () {
                  Navigator.pop(widget.parentContext);
                  widget.parentContext.go(AppRoutes.riwayat);
                },
              ),
              _buildNotificationItem(
                icon: Icons.access_time_rounded,
                iconColor: const Color(0xFFFFA500),
                title: 'Tagihan Jatuh Tempo',
                subtitle: 'Sari Dewi - Jl. Pahlawan No. 5',
                time: 'Kemarin',
                onTap: () {
                  Navigator.pop(widget.parentContext);
                  widget.parentContext.go(AppRoutes.tagihan);
                },
              ),
            ],
          ),
        ),
      );

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String time,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grabDivider),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grabTextPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grabTextSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.grabTextHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
