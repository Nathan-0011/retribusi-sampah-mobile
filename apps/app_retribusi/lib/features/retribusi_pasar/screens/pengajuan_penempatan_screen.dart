import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core_network/core_network.dart';

import '../../../core/theme/app_colors.dart';
import '../models/pasar_model.dart';
import '../models/stall_tariff_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman form pengajuan permohonan penempatan pelataran (Los/PKL/dsb).
/// Form sesuai dengan halaman "Penempatan Pelataran Baru" pada frontend web.
class PengajuanPenempatanScreen extends StatefulWidget {
  const PengajuanPenempatanScreen({super.key});

  @override
  State<PengajuanPenempatanScreen> createState() =>
      _PengajuanPenempatanScreenState();
}

class _PengajuanPenempatanScreenState
    extends State<PengajuanPenempatanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = RetribusiPasarRepository();
  final _businessController = TextEditingController();
  final _notesController = TextEditingController();

  // Data
  List<PasarModel> _markets = [];
  List<StallTariffModel> _tariffs = [];
  List<LapakModel> _stalls = [];
  PasarModel? _selectedMarket;
  StallTariffModel? _selectedTariff;
  LapakModel? _selectedStall;
  int? _taxpayerId;
  String? _taxpayerNik;
  String? _taxpayerName;

  /// Stall IDs that already have a non-terminal application.
  Set<int> _takenStallIds = {};

  // Loading state
  bool _initLoading = true;
  bool _stallsLoading = false;
  bool _submitting = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _businessController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() {
      _initLoading = true;
      _initError = null;
    });
    try {
      final results = await Future.wait([
        _repo.getMarkets(perPage: 50),
        _repo.getMyTaxpayerId(),
        _repo.getStallTariffs(),
        _repo.getMyTaxpayerProfile(),
        _repo.getMyPklRegistrations(),
      ]);
      final marketResult =
          results[0] as ({List<PasarModel> items, int total});
      final taxpayerId = results[1] as int?;
      final allTariffs = results[2] as List<StallTariffModel>;
      final profile = results[3] as ({String nik, String name})?;
      final existingRegs = results[4] as List<dynamic>;

      // Filter tariffs to non-Kios/Balairung types only
      final pelatranTariffs =
          allTariffs.where((t) => !t.isKiosOrBalairung).toList();

      // Build set of stall IDs that already have an active PKL registration
      final takenIds = existingRegs
          .where((k) {
            final status = (k as dynamic).status?.toString().toLowerCase() ?? '';
            return status != 'rejected' &&
                status != 'cancelled' &&
                status != 'ended';
          })
          .map((k) => (k as dynamic).stallId as int?)
          .whereType<int>()
          .toSet();

      if (!mounted) return;
      setState(() {
        _markets = marketResult.items;
        _taxpayerId = taxpayerId;
        _taxpayerNik = profile?.nik ?? '';
        _taxpayerName = profile?.name ?? '';
        _tariffs = pelatranTariffs;
        _takenStallIds = takenIds;
        _initLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initError = e.toString();
        _initLoading = false;
      });
    }
  }

  Future<void> _loadStalls(int marketId, int tariffId) async {
    setState(() {
      _stallsLoading = true;
      _selectedStall = null;
      _stalls = [];
    });
    try {
      final result = await _repo.getMarketStalls(marketId, perPage: 200);
      if (!mounted) return;
      setState(() {
        // Only show VACANT pelataran stalls matching the selected tariff,
        // without an existing active application
        _stalls = result.items
            .where((s) =>
                s.isAvailable &&
                !s.isKiosOrBalairung &&
                s.stallTariffId == tariffId &&
                !_takenStallIds.contains(s.id))
            .toList();
        _stallsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _stallsLoading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStall == null) {
      _showError('Pilih kode pelataran terlebih dahulu.');
      return;
    }
    if (_taxpayerId == null) {
      _showError('Tidak dapat memuat data wajib retribusi. Coba lagi.');
      return;
    }
    if (_taxpayerNik == null || _taxpayerNik!.isEmpty) {
      _showError('Data NIK wajib retribusi tidak ditemukan. Hubungi petugas.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await _repo.submitPklRegistration(
        marketId: _selectedMarket!.id,
        taxpayerId: _taxpayerId!,
        taxpayerNik: _taxpayerNik!,
        taxpayerName: _taxpayerName ?? '',
        stallTariffId: _selectedTariff!.id,
        businessDescription: _businessController.text.trim(),
        stallId: _selectedStall?.id,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permohonan penempatan pelataran berhasil diajukan!',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: RetribusiColors.lunas,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      String msg = 'Gagal mengajukan permohonan.\n${e.toString()}';
      if (e is ApiException) {
        if (e.statusCode == 422 &&
            e.message.contains('uq_stall_app_active')) {
          msg =
              'Pelataran ini sudah memiliki permohonan aktif. Silakan pilih pelataran lain.';
        } else if (e.statusCode == 422) {
          msg = 'Data tidak valid: ${e.message}';
        } else if (e.statusCode == 403) {
          msg = 'Anda tidak memiliki izin untuk mengajukan permohonan.';
        }
      }
      _showError(msg);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: RetribusiColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: RetribusiColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Pengajuan Penempatan Pelataran',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        body: _buildBody(),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  Widget _buildBody() {
    if (_initLoading) {
      return const Center(
        child: CircularProgressIndicator(color: RetribusiColors.primary),
      );
    }
    if (_initError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            const Text('Gagal memuat data',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _init,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header banner ────────────────────────────────────────────────
          _buildHeader(),

          // ── Form ─────────────────────────────────────────────────────────
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card 1: Lokasi Penempatan
                _buildFormCard(
                  icon: Icons.location_on_rounded,
                  title: 'Lokasi Penempatan',
                  children: [
                    // Pasar
                    _SectionLabel(label: 'Pasar Tradisional', required: true),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<PasarModel>(
                      value: _selectedMarket,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        hint: 'Pilih pasar',
                        icon: Icons.store_mall_directory_rounded,
                      ),
                      items: _markets
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  m.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ))
                          .toList(),
                      onChanged: (m) {
                        setState(() {
                          _selectedMarket = m;
                          _selectedTariff = null;
                          _selectedStall = null;
                          _stalls = [];
                        });
                      },
                      validator: (v) => v == null ? 'Pilih pasar' : null,
                    ),
                    const SizedBox(height: 16),

                    // Tarif / Ukuran
                    _SectionLabel(
                        label: 'Ukuran / Tarif Pelataran', required: true),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<StallTariffModel>(
                      value: _selectedTariff,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        hint: _tariffs.isEmpty
                            ? 'Tidak ada tarif tersedia'
                            : 'Pilih tarif/ukuran pelataran',
                        icon: Icons.straighten_rounded,
                      ),
                      items: _tariffs
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(
                                  t.displayLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ))
                          .toList(),
                      onChanged: _tariffs.isEmpty
                          ? null
                          : (t) {
                              setState(() {
                                _selectedTariff = t;
                                _selectedStall = null;
                                _stalls = [];
                              });
                              if (t != null && _selectedMarket != null) {
                                _loadStalls(_selectedMarket!.id, t.id);
                              }
                            },
                      validator: (v) =>
                          v == null ? 'Pilih tarif pelataran' : null,
                    ),
                    const SizedBox(height: 16),

                    // Kode Pelataran
                    _SectionLabel(label: 'Kode Pelataran', required: true),
                    const SizedBox(height: 8),
                    if (_stallsLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: RetribusiColors.primary,
                            ),
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<LapakModel>(
                        value: _selectedStall,
                        isExpanded: true,
                        decoration: _inputDecoration(
                          hint: _selectedMarket == null
                              ? 'Pilih pasar terlebih dahulu'
                              : _selectedTariff == null
                                  ? 'Pilih tarif terlebih dahulu'
                                  : _stalls.isEmpty
                                      ? 'Tidak ada pelataran kosong tersedia'
                                      : 'Pilih kode pelataran',
                          icon: Icons.grid_view_rounded,
                        ),
                        items: _stalls
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    '${s.code}${s.name != null && s.name!.isNotEmpty ? ' — ${s.name}' : ''}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ))
                            .toList(),
                        onChanged: _stalls.isEmpty
                            ? null
                            : (s) => setState(() => _selectedStall = s),
                        validator: (v) =>
                            v == null ? 'Pilih kode pelataran' : null,
                      ),
                    if (_selectedStall != null) ...[
                      const SizedBox(height: 10),
                      _buildStallInfoChips(_selectedStall!),
                    ],
                  ],
                ),

                // Card 2: Informasi Usaha
                _buildFormCard(
                  icon: Icons.storefront_rounded,
                  title: 'Informasi Usaha',
                  children: [
                    _SectionLabel(label: 'Jenis Usaha', required: true),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _businessController,
                      maxLength: 500,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        hint: 'Contoh: Pedagang Sayuran, Warung Makan, dll.',
                        icon: Icons.storefront_rounded,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Jenis usaha tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    const _SectionLabel(label: 'Catatan (Opsional)'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      maxLength: 2000,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      decoration: _inputDecoration(
                        hint: 'Catatan tambahan untuk petugas (opsional)',
                        icon: Icons.notes_rounded,
                      ),
                    ),
                  ],
                ),

                // Warning: taxpayerId not loaded
                if (_taxpayerId == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.orange.shade700, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Data wajib retribusi tidak dapat dimuat. Permohonan mungkin gagal.',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.orange.shade800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Gradient info banner below AppBar
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [RetribusiColors.primary, Color(0xFF8B0000)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.maps_home_work_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Permohonan Baru',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Isi form di bawah untuk mengajukan penempatan pelataran (PKL / Los)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// White card container for a group of form fields
  Widget _buildFormCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: RetribusiColors.primary, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  /// Info chips shown below the selected stall
  Widget _buildStallInfoChips(LapakModel stall) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _InfoChip(
          icon: Icons.tag_rounded,
          label: stall.code,
        ),
        if (stall.areaM2 != null)
          _InfoChip(
            icon: Icons.square_foot_rounded,
            label: '${stall.areaM2!.toStringAsFixed(1)} m²',
          ),
        _InfoChip(
          icon: Icons.circle,
          label: stall.statusLabel,
          color: stall.isAvailable ? Colors.green : Colors.orange,
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: RetribusiColors.primary,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded, size: 20),
            label: Text(
              _submitting ? 'Mengajukan...' : 'Ajukan Permohonan',
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          const TextStyle(fontSize: 13, color: RetribusiColors.textSecondary),
      prefixIcon: Icon(icon, size: 20, color: RetribusiColors.primary),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: RetribusiColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.color,
  });
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? RetribusiColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: c,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, this.required = false});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: RetribusiColors.textPrimary,
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.red,
            ),
          ),
      ],
    );
  }
}
