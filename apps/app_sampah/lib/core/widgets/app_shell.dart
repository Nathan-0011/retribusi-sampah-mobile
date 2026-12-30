/// APP SHELL - TAPATUPA Sistem Retribusi Sampah Bottom Navigation
///
/// Premium bottom navigation dengan 5 tabs:
/// Beranda | Tagihan | 'SCAN' | Riwayat | Profil
///
/// Fitur:
/// - Scan tab di tengah dengan elevated/floating design
/// - Tema hijau (lingkungan) dengan animasi smooth
/// - Icon Material Design outline style
/// - Optimized untuk field officers (thumb-friendly)

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_routes.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  final Widget child;
  final int currentIndex;

  /// 5-tab configuration dengan Scan di tengah (index 2)
  static const _tabs = [
    _TabItem(
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      route: AppRoutes.home,
      isScan: false,
    ),
    _TabItem(
      label: 'Tagihan',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      route: AppRoutes.tagihan,
      isScan: false,
    ),
    _TabItem(
      label: 'Scan',
      icon: Icons.qr_code_scanner_outlined,
      activeIcon: Icons.qr_code_scanner_rounded,
      route: AppRoutes.scan,
      isScan: true,
    ),
    _TabItem(
      label: 'Komplain',
      icon: Icons.warning_amber_rounded,
      activeIcon: Icons.warning_rounded,
      route: AppRoutes.komplain,
      isScan: false,
    ),
    _TabItem(
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      route: AppRoutes.profil,
      isScan: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: _GrabBottomNavBar(
        currentIndex: currentIndex,
        tabs: _tabs,
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════════════
/// TAPATUPA BOTTOM NAVIGATION BAR
///
/// Premium 5-tab navbar dengan:
/// - Scan button menonjol di tengah (floating style)
/// - Tema hijau (Color(0xFF00B14F))
/// - Smooth animations & shadow
/// - Thumb-friendly untuk field officers
class _TapatupaBottomNavBar extends StatefulWidget {
  const _TapatupaBottomNavBar({
    required this.currentIndex,
    required this.tabs,
  });

  final int currentIndex;
  final List<_TabItem> tabs;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              final isSelected = index == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => context.go(tab.route),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isSelected ? tab.activeIcon : tab.icon,
                          key: ValueKey(isSelected),
                          size: 26,
                          color: isSelected
                              ? const Color(0xFF00B14F)
                              : const Color(0xFF9A9A9A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF00B14F)
                              : const Color(0xFF9A9A9A),
                        ),
                        child: Text(tab.label),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// Old navbar class (deprecated, keeping for reference)
// class _GrabBottomNavBar extends StatelessWidget {
//   ...
// }

class _TabItem {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
    required this.isScan,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
  final bool isScan; // true untuk Scan button di tengah
}
