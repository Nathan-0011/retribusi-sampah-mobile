/// PROFIL PAGE - Redesigned Premium User Profile Screen
///
/// Gaya modern, clean, professional, dan enterprise government app.
/// Tema warna hijau (AppColors.grabGreen & grabGreenLight)
/// Desain presisi tinggi (high-fidelity) yang elegan.

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_shell.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../cubit/profil_cubit.dart';
import '../cubit/profil_state.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfilCubit>().loadProfil();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 2,
      child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        body: BlocBuilder<ProfilCubit, ProfilState>(
          builder: (context, state) {
            if (state is ProfilLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.grabGreen),
              );
            }

              if (state is ProfilFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: AppColors.belumLunas,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: context.read<ProfilCubit>().loadProfil,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text(AppStrings.retryButton),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.grabGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is ProfilLoaded) {
                return _ProfilContent(state: state);
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

// ─── Profile Content

class _ProfilContent extends StatefulWidget {
  const _ProfilContent({required this.state});
  final ProfilLoaded state;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── SliverAppBar with green gradient header ─────────
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          backgroundColor: AppColors.grabGreen,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          flexibleSpace: FlexibleSpaceBar(
            background: _ProfileHeader(state: state),
            collapseMode: CollapseMode.pin,
          ),
          title: const Text(
            AppStrings.profilTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          titleSpacing: 16,
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: Colors.white, size: 22),
              onPressed: () {},
            ),
            const SizedBox(width: 8),
          ],
        ),

        // ── Content ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Account Info Card
                _InfoCard(state: state),
                const SizedBox(height: 16),

                // Settings Menu
                _SettingsSection(),
                const SizedBox(height: 16),

                // App Info
                _AppInfoCard(),
                const SizedBox(height: 16),

                // Logout Button
                _LogoutButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfilContentState extends State<_ProfilContent> {
  bool _isEditMode = false;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.state.email);
    _phoneController = TextEditingController(text: widget.state.phone);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.grabGreen, AppColors.grabGreenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 44),

            // Avatar
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      state.name.isNotEmpty
                          ? state.name[0].toUpperCase()
                          : 'P',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.grabGreen,
                      ),
                    ),
                  ),
                ),
              ),
              // Abstract transparent circles for modern pattern
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                top: 80,
                left: -60,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),

              // Profile Header Content
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Row top buttons (Edit & Back)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            AppStrings.profilTitle,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Material(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            child: IconButton(
                              icon: Icon(
                                _isEditMode
                                    ? Icons.check_circle_rounded
                                    : Icons.edit_note_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (_isEditMode) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                            'Profil berhasil diperbarui'),
                                        backgroundColor: AppColors.grabGreen,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    );
                                  }
                                  _isEditMode = !_isEditMode;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Avatar
                    _ProfileAvatar(
                      state: widget.state,
                      onTap: () => _showPicker(context),
                    ),
                    const SizedBox(height: 16),

                    // Name & Title
                    Text(
                      widget.state.name.isNotEmpty
                          ? widget.state.name
                          : 'Petugas Sampah Terpadu',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Role Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'Petugas Retribusi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Secondary Info Row (ID, Wilayah, Status)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildHeaderBadge(
                            icon: Icons.badge_outlined,
                            text: 'ID: PTS-79402',
                          ),
                          const SizedBox(width: 8),
                          _buildHeaderBadge(
                            icon: Icons.location_on_outlined,
                            text: 'Kec. Tarutung',
                          ),
                          const SizedBox(width: 8),
                          _buildHeaderBadge(
                            icon: Icons.circle,
                            text: 'Aktif',
                            isStatus: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── Body Content ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Informasi Akun Section
                _buildSectionHeader('Informasi Akun'),
                const SizedBox(height: 8),
                _AccountInfoCard(
                  state: widget.state,
                  isEditMode: _isEditMode,
                  emailController: _emailController,
                  phoneController: _phoneController,
                ),
                const SizedBox(height: 20),

                // 2. Pengaturan Section
                _buildSectionHeader('Pengaturan Aplikasi'),
                const SizedBox(height: 8),
                _PengaturanCard(state: widget.state),
                const SizedBox(height: 32),

                // 3. Logout Button
                const _LogoutButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.grabTextSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildHeaderBadge({
    required IconData icon,
    required String text,
    bool isStatus = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isStatus ? 8 : 12,
            color: isStatus ? AppColors.grabGreen : AppColors.grabGreenDark,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.grabGreenDark,
            ),
          ),
        ],
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.grabDivider,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
              const Text(
                'Unggah Foto Profil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.grabTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pilih media untuk memperbarui foto petugas',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.grabTextHint,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _PickerOption(
                    icon: Icons.photo_camera_outlined,
                    label: 'Kamera',
                    onTap: () => Navigator.pop(ctx),
                  ),
                  _PickerOption(
                    icon: Icons.photo_library_outlined,
                    label: 'Galeri',
                    onTap: () => Navigator.pop(ctx),
                  ),
                  _PickerOption(
                    icon: Icons.delete_outline_rounded,
                    label: 'Hapus',
                    onTap: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Custom Wave Clipper ────────────────────────────────────────────────────────

class HeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);

    final firstControlPoint = Offset(size.width / 4, size.height);
    final firstEndPoint = Offset(size.width / 2, size.height - 20);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    final secondControlPoint = Offset(size.width * 3 / 4, size.height - 40);
    final secondEndPoint = Offset(size.width, size.height - 10);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ─── Avatar Widget──

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.state, required this.onTap});
  final ProfilLoaded state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabDivider),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  state.name.isNotEmpty ? state.name[0].toUpperCase() : 'P',
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: AppColors.grabGreen,
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              size: 16,
              color: AppColors.grabGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerOption extends StatelessWidget {
  const _PickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.grabGreenLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.grabGreen.withValues(alpha: 0.15),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: AppColors.grabGreen, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.grabTextPrimary,
              ),
            ),
          ],
        ),
      );
}

// ─── 1. Informasi Akun Card ──────────────────────────────────────────────────────

class _AccountInfoCard extends StatelessWidget {
  const _AccountInfoCard({
    required this.state,
    required this.isEditMode,
    required this.emailController,
    required this.phoneController,
  });
  final ProfilLoaded state;
  final bool isEditMode;
  final TextEditingController emailController;
  final TextEditingController phoneController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, isFirst ? 16 : 12, 16, isLast ? 16 : 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.grabGreenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.person_outline_rounded,
                size: 18, color: AppColors.grabGreen),
          ),
          title: const Text(
            'Data Pribadi',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextPrimary,
            ),
          ),
          children: [
            const Divider(
                color: AppColors.grabDivider,
                height: 1,
                indent: 16,
                endIndent: 16),
            _buildInfoRow(
              icon: Icons.email_outlined,
              label: 'Alamat Email',
              value: state.email,
              isEditMode: isEditMode,
              controller: emailController,
            ),
            const Divider(color: AppColors.grabDivider, height: 1, indent: 56),
            _buildInfoRow(
              icon: Icons.phone_android_outlined,
              label: 'Nomor WhatsApp',
              value: state.phone.isNotEmpty ? state.phone : '-',
              isEditMode: isEditMode,
              controller: phoneController,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isEditMode,
    TextEditingController? controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.grabGreenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.grabGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.grabTextHint,
                  ),
                ),
                const SizedBox(height: 2),
                if (isEditMode && controller != null)
                  TextField(
                    controller: controller,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.grabTextPrimary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                      border: InputBorder.none,
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: AppColors.grabGreen),
                      ),
                    ),
                  )
                else
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.grabTextPrimary,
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

// ─── 2. Menu Pengaturan Card ─────────────────────────────────────────────────────

class _SettingsItem {
  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.iconColor,
  });
  final IconData icon;
  final String label;
  final Color iconColor;
}

class _SettingsSection extends StatelessWidget {
  _SettingsSection();

  final _items = [
    _SettingsItem(
      icon: Icons.notifications_outlined,
      label: 'Notifikasi',
      iconColor: const Color(0xFF2196F3),
    ),
    _SettingsItem(
      icon: Icons.security_rounded,
      label: 'Keamanan & Privasi',
      iconColor: const Color(0xFF9C27B0),
    ),
    _SettingsItem(
      icon: Icons.help_outline_rounded,
      label: 'Bantuan & Dukungan',
      iconColor: const Color(0xFFFF8C00),
    ),
    _SettingsItem(
      icon: Icons.info_outline_rounded,
      label: 'Tentang Aplikasi',
      iconColor: AppColors.grabGreen,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppColors.grabDivider),
      ),
      child: Column(
        children: [
          _buildSettingsTile(
            context: context,
            icon: Icons.shield_outlined,
            title: 'Keamanan & Privasi',
            subtitle: 'Ubah password dan autentikasi',
            iconColor: Colors.deepPurple,
            onTap: () => _showSecurityDialog(context),
          ),
          const Divider(color: AppColors.grabDivider, height: 1, indent: 56),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.help_outline_rounded,
                    size: 18, color: Colors.orange),
              ),
              title: const Text(
                'Bantuan & Dukungan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grabTextPrimary,
                ),
              ),
              subtitle: const Text(
                'FAQ & panduan sistem TAPATUPA',
                style: TextStyle(fontSize: 11, color: AppColors.grabTextHint),
              ),
              children: const [
                _FAQItem(
                  question: 'Bagaimana cara scan QR warga?',
                  answer:
                      'Buka menu SCAN di navbar bawah, arahkan kamera ke kartu barcode retribusi warga hingga bergetar dan data tagihan meluncur naik.',
                ),
                _FAQItem(
                  question: 'Masyarakat menolak bayar tunai?',
                  answer:
                      'Jelaskan bahwa pembayaran juga bisa dilakukan mandiri secara non-tunai melalui QRIS Taput atau Virtual Account Bank Sumut.',
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.grabDivider, height: 1, indent: 56),
          _buildSettingsTile(
            context: context,
            icon: Icons.policy_outlined,
            title: 'Kebijakan Privasi',
            subtitle: 'Ketentuan penggunaan data',
            iconColor: Colors.teal,
            onTap: () => _showPrivacyPolicy(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.grabTextPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: AppColors.grabTextHint),
      ),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppColors.grabTextHint, size: 20),
      onTap: onTap,
    );
  }

  void _showSecurityDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.grabDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.shield_outlined,
                      color: Colors.deepPurple, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keamanan Akun',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.grabTextPrimary,
                        ),
                      ),
                      Text(
                        'Perbarui kata sandi Anda',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              obscureText: true,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                labelText: 'Sandi Lama',
                labelStyle: const TextStyle(
                    color: AppColors.grabTextHint, fontSize: 13),
                prefixIcon: const Icon(Icons.lock_outline,
                    color: AppColors.grabTextHint, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grabDivider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grabDivider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.deepPurple),
                ),
                filled: true,
                fillColor: AppColors.grabGreenLight.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                labelText: 'Sandi Baru',
                labelStyle: const TextStyle(
                    color: AppColors.grabTextHint, fontSize: 13),
                prefixIcon: const Icon(Icons.lock_reset,
                    color: AppColors.grabTextHint, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grabDivider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grabDivider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.deepPurple),
                ),
                filled: true,
                fillColor: AppColors.grabGreenLight.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sandi berhasil diperbarui!'),
                      backgroundColor: Colors.deepPurple,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Simpan Perubahan',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.grabDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                const Row(
                  children: [
                    Icon(Icons.policy, color: Colors.teal, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'Kebijakan Privasi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.grabTextPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.teal.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person, color: Colors.teal),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Data Pengguna Saat Ini',
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.grabTextHint),
                            ),
                            Text(
                              state.name.isNotEmpty
                                  ? state.name
                                  : 'Petugas Sampah',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                            Text(
                              state.email,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grabTextSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: const Text(
                      'Dengan menggunakan aplikasi ini, data Anda yang tercantum di atas akan digunakan untuk keperluan operasional sistem retribusi TAPATUPA.\n\n1. Pengumpulan Data: Kami mengumpulkan data aktivitas Anda saat melakukan penagihan dan pemindaian QR.\n\n2. Penggunaan Data: Data digunakan murni untuk rekapitulasi Pendapatan Asli Daerah (PAD) Kabupaten Tapanuli Utara.\n\n3. Keamanan: Seluruh data dilindungi menggunakan enkripsi standar.',
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: AppColors.grabTextSecondary),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.teal,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Saya Mengerti',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── App Info Card ──────────────────────────────────────────────────────────────

class _AppInfoCard extends StatelessWidget {
  _AppInfoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.grabGreenLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Text(
            question,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.grabTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.grabTextSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          const Divider(color: AppColors.grabDivider, height: 1),
        ],
      ),
    );
  }
}

// ─── 3. Logout Button  ──────────────────────────────────────────────────

class _LogoutButton extends StatelessWidget {
  _LogoutButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout_rounded,
            size: 20, color: Color(0xFFE82C2C)),
        label: const Text(
          'Keluar dari Akun',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Color(0xFFE82C2C),
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE82C2C), width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grabDivider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            const Icon(
              Icons.logout_rounded,
              size: 56,
              color: Color(0xFFE82C2C),
            ),
            const SizedBox(height: 16),
            const Text(
              'Keluar dari Aplikasi?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.grabTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Anda akan keluar dari sesi masuk saat ini.\nMasukkan sandi petugas kembali untuk bertugas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.grabTextSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: AppColors.grabDivider, width: 1.5),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.grabTextSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      context.read<AuthCubit>().logout().then((_) {
                        if (context.mounted) {
                          context.go(AppRoutes.login);
                        }
                      });
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE82C2C),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Keluar',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
