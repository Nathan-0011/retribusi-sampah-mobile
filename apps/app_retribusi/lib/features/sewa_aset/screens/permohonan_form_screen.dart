import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../models/aset_available_model.dart';
import '../models/catalog_item_model.dart';
import '../models/permohonan_model.dart';
import '../repositories/permohonan_repository.dart';
import 'permohonan_detail_screen.dart';

/// Form multi-step pengajuan permohonan sewa aset oleh masyarakat (MOBILE_RETRIBUSI)
///
/// Langkah 1 — Pilih Aset yang tersedia
/// Langkah 2 — Detail pengajuan (jenis, peruntukan, perioditas, durasi, catatan)
/// Langkah 3 — Konfirmasi & kirim ke backend
///
/// Route: /sewa-aset/permohonan/baru
/// Returns: true jika permohonan berhasil disimpan (untuk trigger reload list)
class PermohonanFormScreen extends StatefulWidget {
  const PermohonanFormScreen({super.key});

  @override
  State<PermohonanFormScreen> createState() => _PermohonanFormScreenState();
}

class _PermohonanFormScreenState extends State<PermohonanFormScreen> {
  final _repo = PermohonanRepository();
  final _pageController = PageController();
  int _currentStep = 0;

  // ── State untuk setiap langkah ────────────────────────────────────────────
  bool _isLoadingCatalog = true;
  String? _catalogError;

  List<AsetAvailable> _asets = [];
  List<CatalogItem> _purposes = [];
  List<CatalogItem> _periodicities = [];

  // Pilihan langkah 1
  AsetAvailable? _selectedAset;

  // Pilihan langkah 2
  String _applicationType = 'new';
  CatalogItem? _selectedPurpose;
  CatalogItem? _selectedPeriodicity;
  int _durationValue = 1;
  String _durationUnit = 'year';
  final _notesCtrl = TextEditingController();

  // State submit langkah 3
  bool _isSubmitting = false;
  PermohonanModel? _createdPermohonan;

  static final _applicationTypes = [
    (value: 'new', label: 'Baru', desc: 'Pengajuan sewa pertama kali'),
    (value: 'renewal', label: 'Perpanjangan', desc: 'Lanjut dari perjanjian yang habis'),
    (value: 'transfer', label: 'Alih Fungsi', desc: 'Ganti peruntukan atau penyewa'),
  ];

  static const _durationUnits = [
    (value: 'day', label: 'Hari'),
    (value: 'month', label: 'Bulan'),
    (value: 'year', label: 'Tahun'),
  ];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _isLoadingCatalog = true;
      _catalogError = null;
    });
    try {
      final results = await Future.wait([
        _repo.getAvailableAssets(),
        _repo.getCatalogPurposes(),
        _repo.getCatalogPeriodicities(),
      ]);
      if (mounted) {
        setState(() {
          _asets = results[0] as List<AsetAvailable>;
          _purposes = results[1] as List<CatalogItem>;
          _periodicities = results[2] as List<CatalogItem>;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _catalogError = e.toString());
    } finally {
      if (mounted) setState(() => _isLoadingCatalog = false);
    }
  }

  void _goToStep(int step) {
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep = step);
  }

  bool get _canProceedStep1 => _selectedAset != null;

  bool get _canProceedStep2 =>
      _durationValue > 0 && _applicationType.isNotEmpty;

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      final created = await _repo.create(
        assetId: _selectedAset!.id,
        applicationType: _applicationType,
        purposeId: _selectedPurpose?.id,
        periodicityId: _selectedPeriodicity?.id,
        durationValue: _durationValue,
        durationUnit: _durationUnit,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) {
        _createdPermohonan = created;
        _showSuccessSheet();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${e.toString()}'),
            backgroundColor: RetribusiColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SuccessSheet(
        assetName: _selectedAset!.name,
        onDone: () {
          Navigator.of(context).pop(); // tutup sheet
          if (_createdPermohonan != null) {
            // Langsung ke detail agar user bisa upload dokumen
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => PermohonanDetailScreen(
                  permohonan: _createdPermohonan!.copyWith(
                    assetName: _selectedAset!.name,
                  ),
                ),
              ),
            );
          } else {
            Navigator.of(context).pop(true); // fallback: kembali ke list
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: Column(
          children: [
            _buildHeader(),
            _StepIndicator(currentStep: _currentStep),
            Expanded(
              child: _isLoadingCatalog
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: RetribusiColors.primary))
                  : _catalogError != null
                      ? _CatalogErrorView(
                          message: _catalogError!,
                          onRetry: _loadCatalog,
                        )
                      : PageView(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _Step1PilihAset(
                              asets: _asets,
                              selected: _selectedAset,
                              onSelect: (a) =>
                                  setState(() => _selectedAset = a),
                            ),
                            _Step2Detail(
                              applicationType: _applicationType,
                              onApplicationTypeChanged: (v) =>
                                  setState(() => _applicationType = v),
                              purposes: _purposes,
                              selectedPurpose: _selectedPurpose,
                              onPurposeChanged: (v) =>
                                  setState(() => _selectedPurpose = v),
                              periodicities: _periodicities,
                              selectedPeriodicity: _selectedPeriodicity,
                              onPeriodicityChanged: (v) =>
                                  setState(() => _selectedPeriodicity = v),
                              durationValue: _durationValue,
                              onDurationValueChanged: (v) =>
                                  setState(() => _durationValue = v),
                              durationUnit: _durationUnit,
                              onDurationUnitChanged: (v) =>
                                  setState(() => _durationUnit = v),
                              notesCtrl: _notesCtrl,
                              applicationTypes: _applicationTypes,
                              durationUnits: _durationUnits,
                            ),
                            _Step3Konfirmasi(
                              aset: _selectedAset,
                              applicationType: _applicationType,
                              applicationTypeLabel: _applicationTypes
                                  .firstWhere(
                                      (t) => t.value == _applicationType)
                                  .label,
                              purpose: _selectedPurpose,
                              periodicity: _selectedPeriodicity,
                              durationValue: _durationValue,
                              durationUnit: _durationUnit,
                              durationUnits: _durationUnits,
                              notes: _notesCtrl.text,
                              isSubmitting: _isSubmitting,
                              onSubmit: _submit,
                            ),
                          ],
                        ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(gradient: RetribusiColors.heroGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 20, 16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded,
                    color: Colors.white),
                onPressed: () {
                  if (_currentStep > 0) {
                    _goToStep(_currentStep - 1);
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Permohonan Sewa Aset',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _stepSubtitle,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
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

  String get _stepSubtitle {
    switch (_currentStep) {
      case 0:
        return 'Langkah 1 dari 3 — Pilih aset yang ingin disewa';
      case 1:
        return 'Langkah 2 dari 3 — Isi detail pengajuan';
      default:
        return 'Langkah 3 dari 3 — Periksa dan kirim';
    }
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: _currentStep < 2
          ? SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (_currentStep == 0 && _canProceedStep1) {
                    _goToStep(1);
                  } else if (_currentStep == 1 && _canProceedStep2) {
                    _goToStep(2);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: (_currentStep == 0 && !_canProceedStep1) ||
                          (_currentStep == 1 && !_canProceedStep2)
                      ? Colors.grey.shade300
                      : RetribusiColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjut',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: (_currentStep == 0 && !_canProceedStep1) ||
                                (_currentStep == 1 && !_canProceedStep2)
                            ? Colors.grey.shade500
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: (_currentStep == 0 && !_canProceedStep1) ||
                              (_currentStep == 1 && !_canProceedStep2)
                          ? Colors.grey.shade500
                          : Colors.white,
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink(), // langkah 3 punya tombol sendiri
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step Indicator — proporsi mengikuti lebar layar
// ─────────────────────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep});
  final int currentStep;

  static const _labels = ['Pilih Aset', 'Detail', 'Konfirmasi'];

  @override
  Widget build(BuildContext context) {
    const inactive = Color(0xFFE5E7EB);
    final primary = RetribusiColors.primary;
    return Container(
      color: primary.withAlpha(8),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: List.generate(3, (i) {
          final isDone = i < currentStep;
          final isActive = i == currentStep;
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    // Left half-connector (invisible spacer for first step)
                    Expanded(
                      child: i == 0
                          ? const SizedBox()
                          : Container(
                              height: 2,
                              color: currentStep >= i ? primary : inactive,
                            ),
                    ),
                    // Circle dot
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isActive ? 28 : 24,
                      height: isActive ? 28 : 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone || isActive ? primary : inactive,
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: primary.withAlpha(80),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white)
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? Colors.white
                                      : const Color(0xFF9CA3AF),
                                ),
                              ),
                      ),
                    ),
                    // Right half-connector (invisible spacer for last step)
                    Expanded(
                      child: i == 2
                          ? const SizedBox()
                          : Container(
                              height: 2,
                              color:
                                  currentStep >= i + 1 ? primary : inactive,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight:
                        isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? primary : const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Langkah 1 — Pilih Aset
// ─────────────────────────────────────────────────────────────────────────────

class _Step1PilihAset extends StatelessWidget {
  const _Step1PilihAset({
    required this.asets,
    required this.selected,
    required this.onSelect,
  });

  final List<AsetAvailable> asets;
  final AsetAvailable? selected;
  final void Function(AsetAvailable) onSelect;

  @override
  Widget build(BuildContext context) {
    if (asets.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.domain_disabled_rounded,
                  size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'Tidak ada aset tersedia saat ini',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Semua aset sedang dalam status tidak tersedia.\nCoba lagi nanti.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        const Text(
          'Pilih aset yang ingin Anda sewa',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: RetribusiColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        ...asets.map((a) => _AsetCard(
              aset: a,
              isSelected: selected?.id == a.id,
              onTap: () => onSelect(a),
            )),
      ],
    );
  }
}

class _AsetCard extends StatelessWidget {
  const _AsetCard({
    required this.aset,
    required this.isSelected,
    required this.onTap,
  });

  final AsetAvailable aset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? RetribusiColors.primary
                : const Color(0xFFE5E7EB),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? RetribusiColors.primary.withAlpha(20)
                  : Colors.black.withAlpha(6),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon aset type
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? RetribusiColors.primary.withAlpha(20)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.domain_rounded,
                color: isSelected
                    ? RetribusiColors.primary
                    : const Color(0xFF9CA3AF),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            // Info aset
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    aset.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? RetribusiColors.primary
                          : RetribusiColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    aset.assetTypeName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: RetribusiColors.textSecondary,
                    ),
                  ),
                  if (aset.location != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 11,
                            color: RetribusiColors.textSecondary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            aset.location!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: RetribusiColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Checkmark
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? RetribusiColors.primary
                    : const Color(0xFFE5E7EB),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Langkah 2 — Detail Pengajuan
// ─────────────────────────────────────────────────────────────────────────────

class _Step2Detail extends StatelessWidget {
  const _Step2Detail({
    required this.applicationType,
    required this.onApplicationTypeChanged,
    required this.purposes,
    required this.selectedPurpose,
    required this.onPurposeChanged,
    required this.periodicities,
    required this.selectedPeriodicity,
    required this.onPeriodicityChanged,
    required this.durationValue,
    required this.onDurationValueChanged,
    required this.durationUnit,
    required this.onDurationUnitChanged,
    required this.notesCtrl,
    required this.applicationTypes,
    required this.durationUnits,
  });

  final String applicationType;
  final void Function(String) onApplicationTypeChanged;
  final List<CatalogItem> purposes;
  final CatalogItem? selectedPurpose;
  final void Function(CatalogItem?) onPurposeChanged;
  final List<CatalogItem> periodicities;
  final CatalogItem? selectedPeriodicity;
  final void Function(CatalogItem?) onPeriodicityChanged;
  final int durationValue;
  final void Function(int) onDurationValueChanged;
  final String durationUnit;
  final void Function(String) onDurationUnitChanged;
  final TextEditingController notesCtrl;
  final List<({String value, String label, String desc})> applicationTypes;
  final List<({String value, String label})> durationUnits;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        // ── Jenis Permohonan ──────────────────────────────────────────────
        _SectionLabel(label: 'Jenis Permohonan', required: true),
        const SizedBox(height: 8),
        ...applicationTypes.map((t) => GestureDetector(
              onTap: () => onApplicationTypeChanged(t.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: applicationType == t.value
                        ? RetribusiColors.primary
                        : const Color(0xFFE5E7EB),
                    width: applicationType == t.value ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      applicationType == t.value
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: applicationType == t.value
                          ? RetribusiColors.primary
                          : const Color(0xFFD1D5DB),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: applicationType == t.value
                                  ? RetribusiColors.primary
                                  : RetribusiColors.textPrimary,
                            ),
                          ),
                          Text(
                            t.desc,
                            style: const TextStyle(
                              fontSize: 11,
                              color: RetribusiColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 16),

        // ── Peruntukan ────────────────────────────────────────────────────
        if (purposes.isNotEmpty) ...[
          _SectionLabel(label: 'Peruntukan Sewa'),
          const SizedBox(height: 8),
          _DropdownField<CatalogItem>(
            hint: 'Pilih peruntukan...',
            value: selectedPurpose,
            items: purposes,
            itemLabel: (p) => p.name,
            onChanged: onPurposeChanged,
          ),
          const SizedBox(height: 16),
        ],

        // ── Perioditas ────────────────────────────────────────────────────
        if (periodicities.isNotEmpty) ...[
          _SectionLabel(label: 'Perioditas Pembayaran'),
          const SizedBox(height: 8),
          _DropdownField<CatalogItem>(
            hint: 'Pilih perioditas...',
            value: selectedPeriodicity,
            items: periodicities,
            itemLabel: (p) => p.name,
            onChanged: onPeriodicityChanged,
          ),
          const SizedBox(height: 16),
        ],

        // ── Durasi Sewa ───────────────────────────────────────────────────
        _SectionLabel(label: 'Durasi Sewa', required: true),
        const SizedBox(height: 8),
        _DurationInput(
          value: durationValue,
          onValueChanged: onDurationValueChanged,
          unit: durationUnit,
          onUnitChanged: onDurationUnitChanged,
          units: durationUnits,
        ),
        const SizedBox(height: 16),

        // ── Catatan ───────────────────────────────────────────────────────
        _SectionLabel(label: 'Catatan (opsional)'),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: notesCtrl,
            maxLines: 3,
            maxLength: 500,
            style: const TextStyle(
                fontSize: 13, color: RetribusiColors.textPrimary),
            decoration: const InputDecoration(
              hintText: 'Tambahkan catatan untuk petugas...',
              hintStyle:
                  TextStyle(color: RetribusiColors.textSecondary, fontSize: 13),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              counterStyle: TextStyle(
                  fontSize: 10, color: RetribusiColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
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
        if (required) ...[
          const SizedBox(width: 4),
          const Text(
            '*',
            style: TextStyle(
                color: RetribusiColors.primary, fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final void Function(T?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(hint,
              style: const TextStyle(
                  color: RetribusiColors.textSecondary, fontSize: 13)),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: RetribusiColors.textSecondary),
          style: const TextStyle(
              fontSize: 13, color: RetribusiColors.textPrimary),
          items: [
            DropdownMenuItem<T>(
              value: null,
              child: Text(
                hint,
                style: const TextStyle(
                    color: RetribusiColors.textSecondary, fontSize: 13),
              ),
            ),
            ...items.map(
              (item) => DropdownMenuItem<T>(
                value: item,
                child: Text(itemLabel(item)),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DurationInput extends StatelessWidget {
  const _DurationInput({
    required this.value,
    required this.onValueChanged,
    required this.unit,
    required this.onUnitChanged,
    required this.units,
  });

  final int value;
  final void Function(int) onValueChanged;
  final String unit;
  final void Function(String) onUnitChanged;
  final List<({String value, String label})> units;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          // Tombol kurang
          _CounterBtn(
            icon: Icons.remove_rounded,
            onTap: () {
              if (value > 1) onValueChanged(value - 1);
            },
          ),
          const SizedBox(width: 12),
          // Nilai
          Expanded(
            child: Center(
              child: Text(
                '$value',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ),
          ),
          // Tombol tambah
          _CounterBtn(
            icon: Icons.add_rounded,
            onTap: () => onValueChanged(value + 1),
          ),
          const SizedBox(width: 16),
          // Unit
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: RetribusiColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: unit,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: RetribusiColors.textPrimary,
                ),
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: RetribusiColors.textSecondary, size: 16),
                items: units
                    .map((u) => DropdownMenuItem(
                          value: u.value,
                          child: Text(u.label),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) onUnitChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterBtn extends StatelessWidget {
  const _CounterBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: RetribusiColors.primary.withAlpha(15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: RetribusiColors.primary, size: 18),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Langkah 3 — Konfirmasi & Submit
// ─────────────────────────────────────────────────────────────────────────────

class _Step3Konfirmasi extends StatelessWidget {
  const _Step3Konfirmasi({
    required this.aset,
    required this.applicationType,
    required this.applicationTypeLabel,
    required this.purpose,
    required this.periodicity,
    required this.durationValue,
    required this.durationUnit,
    required this.durationUnits,
    required this.notes,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final AsetAvailable? aset;
  final String applicationType;
  final String applicationTypeLabel;
  final CatalogItem? purpose;
  final CatalogItem? periodicity;
  final int durationValue;
  final String durationUnit;
  final List<({String value, String label})> durationUnits;
  final String notes;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  String get _durationLabel {
    final unitLabel =
        durationUnits.firstWhere((u) => u.value == durationUnit).label;
    return '$durationValue $unitLabel';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        // Summary card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: RetribusiColors.primary.withAlpha(40), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: RetribusiColors.primary.withAlpha(10),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: RetribusiColors.heroGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.assignment_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Ringkasan Permohonan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: RetribusiColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFF3F4F6), thickness: 1),
              const SizedBox(height: 12),
              _ReviewRow(label: 'Aset', value: aset?.name ?? '-'),
              _ReviewRow(label: 'Jenis', value: applicationTypeLabel),
              _ReviewRow(
                  label: 'Peruntukan', value: purpose?.name ?? 'Tidak dipilih'),
              _ReviewRow(
                  label: 'Perioditas',
                  value: periodicity?.name ?? 'Tidak dipilih'),
              _ReviewRow(label: 'Durasi', value: _durationLabel),
              if (notes.isNotEmpty)
                _ReviewRow(label: 'Catatan', value: notes),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Info note
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFCD34D)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 16, color: Color(0xFFF59E0B)),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Permohonan akan disimpan sebagai Draft. '
                  'Anda dapat melampirkan dokumen sebelum mengajukan ke petugas.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF92400E),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Tombol Simpan Draft
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: RetribusiColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_alt_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Simpan sebagai Draft',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Status awal: DRAFT — dapat diedit sebelum diajukan',
            style: const TextStyle(
                fontSize: 11, color: RetribusiColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: RetribusiColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(
            ':  ',
            style: TextStyle(
                fontSize: 12, color: RetribusiColors.textSecondary),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: RetribusiColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Success Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet({required this.assetName, required this.onDone});
  final String assetName;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, 24 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Color(0xFFF0FDF4),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded,
                color: Color(0xFF16A34A), size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'Permohonan Tersimpan!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: RetribusiColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Permohonan untuk "$assetName" berhasil disimpan.\n'
            'Status saat ini: DRAFT',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: RetribusiColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Lampirkan dokumen pendukung dan klik "Ajukan" untuk\nmengirim ke petugas untuk diproses.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12, color: Color(0xFF6B7280), height: 1.5),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(
                backgroundColor: RetribusiColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Lihat Daftar Permohonan',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error View (catalog gagal load)
// ─────────────────────────────────────────────────────────────────────────────

class _CatalogErrorView extends StatelessWidget {
  const _CatalogErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 40, color: RetribusiColors.textSecondary),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat data form',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, color: RetribusiColors.textSecondary)),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded,
                  color: RetribusiColors.primary),
              label: const Text('Coba Lagi',
                  style: TextStyle(color: RetribusiColors.primary)),
            ),
          ],
        ),
      ),
    );
  }
}
