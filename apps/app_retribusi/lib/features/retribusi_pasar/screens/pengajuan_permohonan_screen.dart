import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core_network/core_network.dart';

import '../../../core/theme/app_colors.dart';
import '../models/kontrak_pasar_model.dart';
import '../models/pasar_model.dart';
import '../models/periodicity_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman form pengajuan permohonan sewa kios/balairung baru.
class PengajuanPermohonanScreen extends StatefulWidget {
  const PengajuanPermohonanScreen({super.key});

  @override
  State<PengajuanPermohonanScreen> createState() =>
      _PengajuanPermohonanScreenState();
}

class _PengajuanPermohonanScreenState
    extends State<PengajuanPermohonanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = RetribusiPasarRepository();
  final _purposeController = TextEditingController();
  final _durationController = TextEditingController(text: '1');

  // Data
  List<PasarModel> _markets = [];
  List<LapakModel> _stalls = [];
  List<PeriodicityModel> _periodicities = [];
  PasarModel? _selectedMarket;
  LapakModel? _selectedStall;
  PeriodicityModel? _selectedPeriodicity;
  String _applicationType = 'new';
  String? _durationUnit;
  int? _taxpayerId;

  /// Stall IDs that already have a non-terminal application (pending/submitted/approved).
  Set<int> _takenStallIds = {};

  // State
  bool _initLoading = true;
  bool _stallsLoading = false;
  bool _submitting = false;
  String? _initError;

  static const _durationUnits = [
    ('day', 'Hari'),
    ('month', 'Bulan'),
    ('year', 'Tahun'),
  ];

  static const _appTypes = [
    ('new', 'Permohonan Baru', 'Kios/Los Kosong'),
    ('renewal', 'Perpanjangan', 'Kios/Los Sudah Terisi'),
    ('transfer', 'Pengalihan', 'Perubahan Pemilik'),
  ];

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _durationController.dispose();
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
        _repo.getPeriodicities(),
        _repo.getMyKontrak(perPage: 200),
      ]);
      final marketResult = results[0] as ({List<PasarModel> items, int total});
      final taxpayerId = results[1] as int?;
      final periodicities = results[2] as List<PeriodicityModel>;
      final appResult =
          results[3] as ({List<KontrakPasarModel> items, int total});
      // Build set of stall IDs that already have an active application
      const terminalStatuses = {'rejected', 'cancelled'};
      final takenIds = appResult.items
          .where((k) => !terminalStatuses.contains(k.status.toLowerCase()))
          .map((k) => k.stallId)
          .toSet();
      if (!mounted) return;
      setState(() {
        _markets = marketResult.items;
        _taxpayerId = taxpayerId;
        _periodicities = periodicities;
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

  Future<void> _loadStalls(int marketId) async {
    setState(() {
      _stallsLoading = true;
      _selectedStall = null;
      _stalls = [];
    });
    try {
      // Mobile endpoint only accepts ACTIVE|INACTIVE — load all, filter locally
      final result = await _repo.getMarketStalls(
        marketId,
        perPage: 200,
      );
      if (!mounted) return;
      setState(() {
        // Only show VACANT Kios/Balairung stalls without an active application
        _stalls = result.items
            .where((s) =>
                s.isAvailable &&
                s.isKiosOrBalairung &&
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
      _showError('Pilih lapak terlebih dahulu.');
      return;
    }
    if (_taxpayerId == null) {
      _showError('Tidak dapat memuat data wajib retribusi. Coba lagi.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await _repo.submitApplication(
        stallId: _selectedStall!.id,
        taxpayerId: _taxpayerId!,
        applicationType: _applicationType,
        purpose: _purposeController.text.trim().isEmpty
            ? null
            : _purposeController.text.trim(),
        periodicityId: _selectedPeriodicity?.itemId.toString(),
        durationValue: _durationController.text.isNotEmpty
            ? int.tryParse(_durationController.text)
            : null,
        durationUnit: _durationUnit,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permohonan berhasil diajukan!',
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
              'Lapak ini sudah memiliki permohonan yang sedang aktif. Silakan pilih lapak lain.';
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Pengajuan Permohonan',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(
                        m.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (m) {
                setState(() {
                  _selectedMarket = m;
                  _selectedStall = null;
                  _stalls = [];
                });
                if (m != null) _loadStalls(m.id);
              },
              validator: (v) => v == null ? 'Pilih pasar' : null,
            ),
            const SizedBox(height: 20),
            _SectionLabel(label: 'Kios / Balairung', required: true),
            const SizedBox(height: 8),
            if (_stallsLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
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
                      : _stalls.isEmpty
                          ? 'Tidak ada kios/balairung tersedia'
                          : 'Pilih Kios/Balairung',
                  icon: Icons.grid_view_rounded,
                ),
                items: _stalls
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(
                          '${s.code}${s.name != null ? ' — ${s.name}' : ''} (${s.stallTypeLabel})',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    )
                    .toList(),
                onChanged:
                    _stalls.isEmpty ? null : (s) => setState(() => _selectedStall = s),
                validator: (v) => v == null ? 'Pilih kios/balairung yang akan disewa' : null,
              ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Text(
                'Hanya kios/balairung berstatus KOSONG yang dapat dipilih',
                style: TextStyle(fontSize: 11, color: RetribusiColors.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(label: 'Tipe Permohonan', required: true),
            const SizedBox(height: 4),
            ..._appTypes.map(
              (t) => RadioListTile<String>(
                value: t.$1,
                groupValue: _applicationType,
                onChanged: (v) => setState(() => _applicationType = v ?? 'new'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeColor: RetribusiColors.primary,
                title: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      color: RetribusiColors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: t.$2,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(
                        text: ' (${t.$3})',
                        style: const TextStyle(
                          color: RetribusiColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_applicationType == 'transfer')
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: Colors.blue.shade600, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Pengalihan akan diproses oleh petugas. '
                        'Lampirkan keterangan wajib retribusi sebelumnya di kolom peruntukan.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            // ── Perioditas + Durasi ────────────────────────────────────────
            _SectionLabel(label: 'Perioditas Sewa'),
            const SizedBox(height: 4),
            Text(
              'Frekuensi tagihan (bulanan, tahunan, dst.)',
              style: TextStyle(fontSize: 11, color: RetribusiColors.textSecondary),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<PeriodicityModel>(
              value: _selectedPeriodicity,
              isExpanded: true,
              decoration: _inputDecoration(
                hint: _periodicities.isEmpty
                    ? 'Tidak tersedia'
                    : 'Pilih perioditas sewa',
                icon: Icons.repeat_rounded,
              ),
              items: _periodicities
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(
                        p.name,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _periodicities.isEmpty
                  ? null
                  : (p) => setState(() => _selectedPeriodicity = p),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lama Sewa
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel(label: 'Lama Sewa'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          hint: 'Contoh: 1',
                          icon: Icons.access_time_rounded,
                        ),
                        validator: (v) {
                          if (v != null && v.isNotEmpty) {
                            final n = int.tryParse(v);
                            if (n == null || n < 1) {
                              return 'Minimal 1';
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Satuan
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel(label: 'Satuan'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _durationUnit,
                        decoration: _inputDecoration(
                          hint: 'Pilih satuan',
                          icon: Icons.calendar_today_rounded,
                        ),
                        items: _durationUnits
                            .map(
                              (u) => DropdownMenuItem(
                                value: u.$1,
                                child: Text(
                                  u.$2,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _durationUnit = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Info: Nomor SIP auto-generated
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: Colors.grey.shade600, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nomor SIP',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Ditetapkan otomatis saat permohonan disetujui. '
                          'Format: SIP/KODE_PASAR/TAHUN/NO.',
                          style: TextStyle(
                            fontSize: 12,
                            color: RetribusiColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(label: 'Peruntukan / Jenis Usaha'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _purposeController,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              decoration: _inputDecoration(
                hint: 'Contoh: Dagang sayuran, Warung makan, dll.',
                icon: Icons.storefront_rounded,
              ),
            ),
            const SizedBox(height: 12),
            if (_taxpayerId == null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.orange.shade700, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Tidak dapat memuat ID wajib retribusi. Permohonan mungkin gagal.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: (_submitting || _initLoading) ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: RetribusiColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded, size: 18),
            label: Text(
              _submitting ? 'Mengajukan...' : 'Ajukan Permohonan',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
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
      hintStyle: const TextStyle(fontSize: 14, color: Colors.black38),
      prefixIcon: Icon(icon, size: 20, color: RetribusiColors.primary),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide:
            const BorderSide(color: RetribusiColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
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
