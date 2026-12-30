import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import '../core/theme/app_colors.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/models/tagihan_summary.dart';

/// Shell scaffold dengan bottom navigation bar 5 tab — gaya myTelkomsel
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key, required this.child, required this.currentIndex});

  final Widget child;
  final int currentIndex;

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        _navigate('/beranda');
        break;
      case 1:
        _navigate('/tagihan');
        break;
      case 2:
        // Tombol bayar: tampilkan QR code, bukan navigasi
        _showQrBayarSheet(context);
        break;
      case 3:
        _navigate('/riwayat');
        break;
      case 4:
        _navigate('/profil');
        break;
    }
  }

  void _navigate(String path) {
    // handled by GoRouter in app.dart — use Navigator.pushReplacementNamed
    // or triggered from the routing layer
    Navigator.of(context).pushNamedAndRemoveUntil(path, (r) => false);
  }

  void _showQrBayarSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _QrBayarSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetribusiColors.surface,
      body: widget.child,
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFEEEEEE), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 16,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                iconOutlined: Icons.home_outlined,
                label: 'Beranda',
                isSelected: widget.currentIndex == 0,
                onTap: () => _onTabTapped(0),
              ),
              _NavItem(
                icon: Icons.receipt_long_rounded,
                iconOutlined: Icons.receipt_long_outlined,
                label: 'Tagihan',
                isSelected: widget.currentIndex == 1,
                onTap: () => _onTabTapped(1),
              ),
              _NavItem(
                icon: Icons.qr_code_scanner_rounded,
                iconOutlined: Icons.qr_code_scanner_outlined,
                label: 'Bayar',
                isSelected: widget.currentIndex == 2,
                onTap: () => _onTabTapped(2),
                isPrimary: true,
              ),
              _NavItem(
                icon: Icons.history_rounded,
                iconOutlined: Icons.history_outlined,
                label: 'Riwayat',
                isSelected: widget.currentIndex == 3,
                onTap: () => _onTabTapped(3),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                iconOutlined: Icons.person_outline_rounded,
                label: 'Profil',
                isSelected: widget.currentIndex == 4,
                onTap: () => _onTabTapped(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.iconOutlined,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final IconData iconOutlined;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: RetribusiColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: RetribusiColors.primary.withAlpha(90),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: RetribusiColors.primary,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? icon : iconOutlined,
              color: isSelected
                  ? RetribusiColors.primary
                  : const Color(0xFFADB5BD),
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? RetribusiColors.primary
                    : const Color(0xFFADB5BD),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// QR Code Member Bottom Sheet — identitas wajib retribusi
// ─────────────────────────────────────────────────────────────────────────────

class _QrBayarSheet extends StatefulWidget {
  const _QrBayarSheet();

  @override
  State<_QrBayarSheet> createState() => _QrBayarSheetState();
}

class _QrBayarSheetState extends State<_QrBayarSheet> {
  String _fullName = '';
  String _taxIdentificationNumber = '';
  List<TagihanItem> _tagihan = [];
  String? _selectedTagihanId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final tokenStorage = TokenStorage();
    final token = await tokenStorage.read();
    final fallbackName = token?.displayName ?? '';

    final dio = ApiClient.instance(tokenStorage: tokenStorage);
    final repo = DashboardRepository(dio);

    TaxpayerProfile? profile;
    List<TagihanItem> bills = [];

    try {
      // Fetch bills + taxpayer_id dari meta sekaligus
      final result = await repo.fetchMyBillsWithMeta();
      bills = result.bills;

      // Gunakan taxpayer_id dari meta untuk fetch profil wajib pajak
      if (result.taxpayerId != null) {
        profile = await repo.fetchTaxpayerById(result.taxpayerId!);
      }
    } catch (e) {
      debugPrint('[QrSheet] _loadData error: $e');
    }

    if (!mounted) return;
    setState(() {
      _fullName = (profile?.fullName.isNotEmpty == true)
          ? profile!.fullName
          : fallbackName;
      _taxIdentificationNumber = profile?.taxIdentificationNumber ?? '';
      _tagihan = bills.where((t) => !t.isPaid).toList();
      _isLoading = false;
    });
  }

  String get _qrData =>
      '{"type":"MEMBER_ID","name":"$_fullName",'
      '"tax_id":"$_taxIdentificationNumber","tenant":"pemda-taput",'
      '"ts":${DateTime.now().millisecondsSinceEpoch}}';

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      maxChildSize: 0.95,
      minChildSize: 0.65,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              _SheetHandle(),
              // ── Header ─────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: RetribusiColors.textPrimary),
                    ),
                    Expanded(
                      child: Text(
                        'QR Code Wajib Retribusi/Pajak',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded,
                          color: Color(0xFF6C757D)),
                    ),
                  ],
                ),
              ),
              // ── Scrollable body ─────────────────────────────────────────
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: RetribusiColors.primary))
                    : SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            // QR Code
                            Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 40),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: const Color(0xFFE9ECEF), width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(12),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: QrImageView(
                                data: _qrData,
                                version: QrVersions.auto,
                                size: 220,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: RetribusiColors.primary,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Deskripsi
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                'Tunjukkan QR Code ke petugas saat membayar retribusi secara tunai untuk verifikasi identitas wajib retribusi/pajak.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF495057),
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const Divider(
                                height: 32, indent: 24, endIndent: 24),
                            // ── Info wajib pajak ───────────────────────
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color:
                                      RetribusiColors.primary.withAlpha(8),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: RetribusiColors.primary
                                          .withAlpha(25)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient:
                                            RetribusiColors.primaryGradient,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                          Icons.person_rounded,
                                          color: Colors.white,
                                          size: 22),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _fullName.isNotEmpty
                                                ? _fullName
                                                : '-',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                              color:
                                                  RetribusiColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _taxIdentificationNumber.isNotEmpty
                                                ? 'NPWRD: $_taxIdentificationNumber'
                                                : 'ID Wajib Pajak: -',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF6C757D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(
                                height: 32, indent: 24, endIndent: 24),
                            // ── Pilih Tagihan yang akan dibayar ────────────────────
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(24, 0, 24, 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Pilih Tagihan',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: RetribusiColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${_tagihan.length} tagihan belum lunas',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6C757D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_tagihan.isEmpty)
                              const Padding(
                                padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
                                child: Text(
                                  'Tidak ada tagihan yang perlu dibayar.',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6C757D)),
                                ),
                              )
                            else
                              ..._tagihan.map((tagihan) => _TagihanTile(
                                    tagihan: tagihan,
                                    isSelected:
                                        _selectedTagihanId == tagihan.id,
                                    onTap: () => setState(
                                        () => _selectedTagihanId = tagihan.id),
                                  )),
                            const SizedBox(height: 24),
                            // ── BAYAR button ───────────────────────────────
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _selectedTagihanId == null
                                      ? null
                                      : () {
                                          final selected = _tagihan
                                              .firstWhere((t) =>
                                                  t.id == _selectedTagihanId);
                                          Navigator.of(context).pop();
                                          Navigator.of(context).pushNamed(
                                            '/bayar/metode',
                                            arguments: selected,
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: RetribusiColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        const Color(0xFFE9ECEF),
                                    disabledForegroundColor:
                                        const Color(0xFF9EA7AD),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'BAYAR',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Tagihan tile (selectable) ───────────────────────────────────────────────

class _TagihanTile extends StatelessWidget {
  const _TagihanTile({
    required this.tagihan,
    required this.isSelected,
    required this.onTap,
  });

  final TagihanItem tagihan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? RetribusiColors.primary
        : const Color(0xFFE9ECEF);
    final bgColor = isSelected
        ? RetribusiColors.primary.withAlpha(8)
        : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Radio indicator
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? RetribusiColors.primary
                      : const Color(0xFFADB5BD),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: RetribusiColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tagihan.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: RetribusiColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (tagihan.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      tagihan.description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6C757D),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    tagihan.dueDateLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: tagihan.isOverdue
                          ? const Color(0xFFDC3545)
                          : const Color(0xFF6C757D),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Amount
            Text(
              tagihan.formattedAmount,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: RetribusiColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFDEE2E6),
          borderRadius: BorderRadius.circular(2),
        ),
      );
}
