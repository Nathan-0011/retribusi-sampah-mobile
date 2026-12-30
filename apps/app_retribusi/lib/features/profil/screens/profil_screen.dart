import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_card.dart';
import '../../dashboard/data/dashboard_repository.dart';
import '../../dashboard/models/tagihan_summary.dart';

/// Layar profil pengguna — avatar, info akun, menu pengaturan
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String _displayName = '';
  DashboardSummary? _summary;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final token = await TokenStorage().read();
    if (mounted && token != null && token.displayName.isNotEmpty) {
      setState(() => _displayName = token.displayName);
    }
    try {
      final Dio dio = ApiClient.instance(tokenStorage: TokenStorage());
      final repo = DashboardRepository(dio);
      final result = await repo.fetchMyBillsWithMeta();
      if (mounted) {
        setState(() => _summary = DashboardSummary(result.bills));
      }
    } catch (_) {
      // stats tetap '-' jika gagal
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _ProfileHeader(displayName: _displayName),
          ),
          SliverToBoxAdapter(
            child: _StatRow(summary: _summary),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Akun & Pengaturan',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: RetribusiColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _SettingsMenu()),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.displayName});
  final String displayName;

  String get _initials {
    if (displayName.isEmpty) return '?';
    final parts = displayName.trim().split(RegExp(r'[\s._]+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName
        .substring(0, displayName.length.clamp(0, 2))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final nameText = displayName.isNotEmpty ? displayName : '...';
    // Header height: gradient zone + overlap
    const headerZone = 160.0;
    const avatarRadius = 44.0;
    const avatarDiameter = avatarRadius * 2;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // Gradient background
        Container(
          height: headerZone,
          decoration: const BoxDecoration(
            gradient: RetribusiColors.heroGradient,
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profil Saya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Centered avatar — overlaps header/body boundary
        Positioned(
          top: headerZone - avatarRadius,
          child: Column(
            children: [
              // Avatar ring
              Container(
                width: avatarDiameter,
                height: avatarDiameter,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: RetribusiColors.primary.withAlpha(50),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  gradient: const LinearGradient(
                    colors: [RetribusiColors.gradientStart, RetribusiColors.gradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(
                    _initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                nameText,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: RetribusiColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: RetribusiColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_rounded,
                        color: RetribusiColors.primary, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Terverifikasi',
                      style: TextStyle(
                        color: RetribusiColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Spacer so the Stack has enough height
        SizedBox(height: headerZone + avatarDiameter + 60),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.summary});
  final DashboardSummary? summary;

  @override
  Widget build(BuildContext context) {
    final total = summary?.tagihan.length;
    final paid = summary?.tagihan.where((t) => t.isPaid).length;
    final unpaid = summary?.jumlahBelumLunas;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          _StatBox(
            label: 'Total Tagihan',
            value: total != null ? '$total' : '...',
            icon: Icons.receipt_long,
          ),
          const SizedBox(width: 12),
          _StatBox(
            label: 'Sudah Bayar',
            value: paid != null ? '$paid' : '...',
            icon: Icons.check_circle,
          ),
          const SizedBox(width: 12),
          _StatBox(
            label: 'Belum Bayar',
            value: unpaid != null ? '$unpaid' : '...',
            icon: Icons.pending,
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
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
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: RetribusiColors.primary, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: RetribusiColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: RetribusiColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsMenu extends StatelessWidget {
  static const _items = [
    _MenuItem(icon: Icons.person_outline, label: 'Data Pribadi', sub: 'Kelola informasi akun'),
    _MenuItem(icon: Icons.notifications_outlined, label: 'Notifikasi', sub: 'Atur preferensi notifikasi'),
    _MenuItem(icon: Icons.lock_outline, label: 'Keamanan', sub: 'Ubah password & PIN'),
    _MenuItem(icon: Icons.help_outline_rounded, label: 'Bantuan', sub: 'FAQ & hubungi kami'),
    _MenuItem(icon: Icons.description_outlined, label: 'Syarat & Ketentuan', sub: null),
    _MenuItem(icon: Icons.info_outline_rounded, label: 'Tentang Aplikasi', sub: 'Versi 1.0.0'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
        children: [
          ..._items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Column(
              children: [
                _MenuTile(item: item),
                if (i < _items.length - 1)
                  const Divider(
                    indent: 60,
                    height: 1,
                  ),
              ],
            );
          }),
          const Divider(height: 1),
          // Logout
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: RetribusiColors.belumLunas.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: RetribusiColors.belumLunas,
                size: 20,
              ),
            ),
            title: const Text(
              'Keluar',
              style: TextStyle(
                color: RetribusiColors.belumLunas,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: RetribusiColors.belumLunas,
            ),
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text('Keluar',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  content: const Text('Apakah Anda yakin ingin keluar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: RetribusiColors.primary),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil('/login', (r) => false);
                      },
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.sub,
  });
  final IconData icon;
  final String label;
  final String? sub;
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});
  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: RetribusiColors.primary.withAlpha(15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(item.icon, color: RetribusiColors.primary, size: 20),
      ),
      title: Text(
        item.label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: item.sub != null
          ? Text(
              item.sub!,
              style: const TextStyle(
                  fontSize: 12, color: RetribusiColors.textSecondary),
            )
          : null,
      trailing: const Icon(Icons.chevron_right,
          color: RetribusiColors.textSecondary, size: 20),
      onTap: () {
        if (item.label == 'Notifikasi') {
          Navigator.of(context).pushNamed('/notifikasi');
        }
      },
    );
  }
}
