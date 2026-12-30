import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../models/tarif_sampah_model.dart';
import '../repositories/retribusi_sampah_repository.dart';

/// Form pendaftaran langganan retribusi sampah baru.
/// Route: /retribusi-sampah/langganan/baru
/// Pops with [true] on success.
class LanggananSampahFormScreen extends StatefulWidget {
  const LanggananSampahFormScreen({super.key});

  @override
  State<LanggananSampahFormScreen> createState() =>
      _LanggananSampahFormScreenState();
}

class _LanggananSampahFormScreenState
    extends State<LanggananSampahFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = RetribusiSampahRepository();

  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  List<TarifSampahModel> _tarifZones = [];
  TarifSampahModel? _selectedZone;
  bool _loadingZones = true;
  bool _submitting = false;
  String? _zonesError;

  static const _accent = RetribusiColors.categorySampah;

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadZones() async {
    setState(() {
      _loadingZones = true;
      _zonesError = null;
    });
    try {
      final zones = await _repo.getTarifZones();
      if (!mounted) return;
      setState(() {
        _tarifZones = zones.where((z) => z.isActive).toList();
        _loadingZones = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _zonesError = e.toString();
        _loadingZones = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedZone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih zona tarif terlebih dahulu'),
          backgroundColor: RetribusiColors.jatuhTempo,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await _repo.createLangganan(
        tariffZoneId: _selectedZone!.id,
        address: _addressCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isNotEmpty
            ? _notesCtrl.text.trim()
            : null,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran berhasil diajukan'),
          backgroundColor: RetribusiColors.lunas,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: ${e.toString()}'),
          backgroundColor: RetribusiColors.belumLunas,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [_buildAppBar(context)],
          body: _loadingZones
              ? const Center(
                  child: CircularProgressIndicator(color: _accent))
              : _zonesError != null
                  ? _buildZonesError()
                  : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: _accent,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFFF59E0B)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 8),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Langganan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Isi formulir untuk mengajukan langganan baru',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Daftar Langganan Baru',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }

  Widget _buildZonesError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: RetribusiColors.jatuhTempo),
            const SizedBox(height: 12),
            Text(_zonesError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13,
                    color: RetribusiColors.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadZones,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: _accent, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Alamat ──────────────────────────────────────────────────────
            _FieldLabel(label: 'Alamat Lengkap', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 3,
              decoration: _inputDecoration(
                hint: 'Masukkan alamat lengkap lokasi sampah...',
                icon: Icons.location_on_rounded,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Alamat tidak boleh kosong';
                }
                if (v.trim().length < 10) {
                  return 'Alamat terlalu singkat';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // ── Zona Tarif ───────────────────────────────────────────────
            _FieldLabel(label: 'Zona Tarif', required: true),
            const SizedBox(height: 8),
            DropdownButtonFormField<TarifSampahModel>(
              value: _selectedZone,
              isExpanded: true,
              decoration: _inputDecoration(
                hint: 'Pilih zona tarif...',
                icon: Icons.location_city_rounded,
              ),
              items: _tarifZones
                  .map((z) => DropdownMenuItem(
                        value: z,
                        child: Text(
                          z.namaZona.isNotEmpty ? z.namaZona : z.code,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: RetribusiColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedZone = v),
              validator: (_) {
                if (_selectedZone == null) {
                  return 'Pilih zona tarif terlebih dahulu';
                }
                return null;
              },
            ),

            // Tarif preview
            if (_selectedZone != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _accent.withAlpha(12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _accent.withAlpha(40)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.payments_rounded,
                        size: 20, color: _accent),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tarif yang akan dikenakan',
                          style: TextStyle(
                              fontSize: 11,
                              color: RetribusiColors.textSecondary),
                        ),
                        Text(
                          _selectedZone!.formattedTarif,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _accent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),

            // ── Catatan ──────────────────────────────────────────────────
            const _FieldLabel(label: 'Catatan (Opsional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: _inputDecoration(
                hint: 'Catatan tambahan (opsional)...',
                icon: Icons.notes_rounded,
              ),
            ),
            const SizedBox(height: 32),

            // ── Submit ────────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _accent.withAlpha(100),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Ajukan Pendaftaran',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
          ],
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
      hintStyle: const TextStyle(
          fontSize: 13, color: RetribusiColors.textSecondary),
      prefixIcon: Icon(icon,
          size: 18, color: RetribusiColors.textSecondary),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            BorderSide(color: RetribusiColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: RetribusiColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: RetribusiColors.belumLunas),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: RetribusiColors.belumLunas, width: 2),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false});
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
                color: RetribusiColors.belumLunas,
                fontWeight: FontWeight.w700),
          ),
      ],
    );
  }
}
