import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../models/perjanjian_model.dart';
import '../repositories/sewa_aset_complaint_repository.dart';

/// Layar form ajukan komplain / pengaduan sewa aset.
/// Route: /sewa-aset/komplain/baru
/// Returns: true (Navigator.pop) jika komplain berhasil diajukan.
class KomplainFormScreen extends StatefulWidget {
  const KomplainFormScreen({super.key});

  @override
  State<KomplainFormScreen> createState() => _KomplainFormScreenState();
}

class _KomplainFormScreenState extends State<KomplainFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = SewaAsetComplaintRepository();

  final _subjectController = TextEditingController();
  final _descController = TextEditingController();

  PlatformFile? _pickedFile;
  bool _isSubmitting = false;
  bool _isUploading = false;

  // Agreement selection
  List<PerjanjianModel> _agreements = [];
  PerjanjianModel? _selectedAgreement;
  bool _loadingAgreements = true;
  String? _agreementsError;

  @override
  void initState() {
    super.initState();
    _loadAgreements();
  }

  Future<void> _loadAgreements() async {
    try {
      final list = await _repo.getMyAgreements();
      if (!mounted) return;
      setState(() {
        _agreements = list;
        _selectedAgreement = list.length == 1 ? list.first : null;
        _loadingAgreements = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _agreementsError = 'Gagal memuat daftar perjanjian';
        _loadingAgreements = false;
      });
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _pickedFile = result.files.first);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAgreement == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih perjanjian sewa yang terkait'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      // Upload lampiran terlebih dahulu jika ada
      String? attachmentUrl;
      if (_pickedFile != null) {
        setState(() => _isUploading = true);
        attachmentUrl = await _repo.uploadAttachment(_pickedFile!);
        setState(() => _isUploading = false);
      }

      await _repo.submitComplaint(
        subject: _subjectController.text.trim(),
        description: _descController.text.trim(),
        referenceType: 'agreement',
        referenceId: _selectedAgreement!.id,
        attachmentUrl: attachmentUrl,
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: Color(0xFF10B981), size: 28),
              SizedBox(width: 10),
              Text('Berhasil'),
            ],
          ),
          content: const Text(
            'Komplain Anda telah berhasil diajukan.\n'
            'Tim kami akan segera meninjau pengaduan ini.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // tutup dialog
                Navigator.of(context).pop(true); // kembali ke list, refresh
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengajukan komplain: $e'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() {
        _isSubmitting = false;
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: const Color(0xFFE5001A),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Ajukan Komplain',
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(),
                const SizedBox(height: 20),
                _buildAgreementPicker(),
                const SizedBox(height: 16),
                _buildSubjectField(),
                const SizedBox(height: 16),
                _buildDescriptionField(),
                const SizedBox(height: 16),
                _buildAttachmentPicker(),
                const SizedBox(height: 28),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFB74D).withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFF97316), size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Isi form di bawah untuk melaporkan masalah terkait sewa aset Anda. '
              'Pengaduan akan ditinjau dalam 1–3 hari kerja.',
              style: TextStyle(fontSize: 12, color: Color(0xFF92400E)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgreementPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Perjanjian Sewa Terkait',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        if (_loadingAgreements)
          Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD1D5DB)),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_agreementsError != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Color(0xFFEF4444), size: 18),
                const SizedBox(width: 8),
                Text(_agreementsError!,
                    style: const TextStyle(
                        color: Color(0xFFEF4444), fontSize: 13)),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _loadingAgreements = true;
                      _agreementsError = null;
                    });
                    _loadAgreements();
                  },
                  child: const Text('Coba lagi',
                      style: TextStyle(
                          color: Color(0xFFE5001A),
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          )
        else if (_agreements.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD1D5DB)),
            ),
            child: const Text(
              'Tidak ada perjanjian sewa aktif.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
            ),
          )
        else
          DropdownButtonFormField<PerjanjianModel>(
            value: _selectedAgreement,
            isExpanded: true,
            decoration: _inputDecoration(
              hint: 'Pilih perjanjian sewa...',
              prefix: const Icon(Icons.description_outlined,
                  size: 18, color: Color(0xFF9CA3AF)),
            ),
            items: _agreements.map((a) {
              return DropdownMenuItem<PerjanjianModel>(
                value: a,
                child: Text(
                  '${a.agreementNumber} — ${a.assetName ?? 'Aset'}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedAgreement = v),
            validator: (_) =>
                _selectedAgreement == null ? 'Pilih perjanjian sewa' : null,
          ),
      ],
    );
  }

  Widget _buildSubjectField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subjek Pengaduan',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _subjectController,
          maxLength: 255,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration(
            hint: 'Contoh: Kerusakan fasilitas pada aset yang disewa',
            prefix: const Icon(Icons.title_rounded,
                size: 18, color: Color(0xFF9CA3AF)),
          ),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.isEmpty) return 'Subjek wajib diisi';
            if (text.length < 5) return 'Subjek minimal 5 karakter';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deskripsi Pengaduan',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descController,
          maxLength: 2000,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration(
            hint:
                'Jelaskan masalah yang Anda alami secara detail, termasuk waktu kejadian, '
                'lokasi aset, dan dampak yang dirasakan...',
          ),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.isEmpty) return 'Deskripsi wajib diisi';
            if (text.length < 10) return 'Deskripsi minimal 10 karakter';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAttachmentPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lampiran Bukti (Opsional)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Format: JPG, PNG, atau PDF. Maks 10MB.',
          style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFile,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: _pickedFile != null
                  ? const Color(0xFFF0FDF4)
                  : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _pickedFile != null
                    ? const Color(0xFF10B981)
                    : const Color(0xFFD1D5DB),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _pickedFile != null
                      ? Icons.insert_drive_file_rounded
                      : Icons.attach_file_rounded,
                  color: _pickedFile != null
                      ? const Color(0xFF10B981)
                      : const Color(0xFF9CA3AF),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _pickedFile != null
                        ? _pickedFile!.name
                        : 'Ketuk untuk memilih file...',
                    style: TextStyle(
                      fontSize: 13,
                      color: _pickedFile != null
                          ? const Color(0xFF374151)
                          : const Color(0xFF9CA3AF),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_pickedFile != null)
                  GestureDetector(
                    onTap: () => setState(() => _pickedFile = null),
                    child: const Icon(Icons.close_rounded,
                        size: 18, color: Color(0xFF9CA3AF)),
                  ),
              ],
            ),
          ),
        ),
        if (_pickedFile != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Catatan: file dipilih namun tidak diunggah ke server saat ini.',
              style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
            ),
          ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final busy = _isSubmitting || _isUploading;
    final label = _isUploading
        ? 'Mengupload lampiran...'
        : _isSubmitting
            ? 'Mengirim...'
            : 'Ajukan Komplain';
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: busy ? null : _submit,
        icon: busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.send_rounded, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE5001A),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE5001A).withAlpha(80),
          disabledForegroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
      prefixIcon: prefix,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color(0xFFE5001A), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }
}
