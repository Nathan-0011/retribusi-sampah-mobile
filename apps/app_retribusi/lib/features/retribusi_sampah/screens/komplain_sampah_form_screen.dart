import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../models/langganan_sampah_model.dart';
import '../repositories/sampah_complaint_repository.dart';

/// Layar form ajukan komplain / pengaduan retribusi sampah.
/// Route: /retribusi-sampah/komplain/baru
/// Returns: true (Navigator.pop) jika komplain berhasil diajukan.
class KomplainSampahFormScreen extends StatefulWidget {
  const KomplainSampahFormScreen({super.key});

  @override
  State<KomplainSampahFormScreen> createState() =>
      _KomplainSampahFormScreenState();
}

class _KomplainSampahFormScreenState extends State<KomplainSampahFormScreen> {
  static const _primaryColor = Color(0xFF16A34A);

  final _formKey = GlobalKey<FormState>();
  final _repo = SampahComplaintRepository();

  final _subjectController = TextEditingController();
  final _descController = TextEditingController();

  PlatformFile? _pickedFile;
  bool _isSubmitting = false;
  bool _isUploading = false;

  // Subscription selection
  List<LanggananSampahModel> _subscriptions = [];
  LanggananSampahModel? _selectedSubscription;
  bool _loadingSubscriptions = true;
  String? _subscriptionsError;

  @override
  void initState() {
    super.initState();
    _loadSubscriptions();
  }

  Future<void> _loadSubscriptions() async {
    try {
      final list = await _repo.getMySubscriptions();
      if (!mounted) return;
      setState(() {
        _subscriptions = list;
        _selectedSubscription = list.length == 1 ? list.first : null;
        _loadingSubscriptions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _subscriptionsError = 'Gagal memuat daftar langganan';
        _loadingSubscriptions = false;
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
      withData: true, // agar bytes tersedia untuk preview gambar
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _pickedFile = result.files.first);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubscription == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih langganan sampah yang terkait'),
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
        referenceType: 'SUBSCRIPTION',
        referenceId: _selectedSubscription!.id,
        attachmentUrl: attachmentUrl,
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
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
          backgroundColor: _primaryColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Ajukan Komplain Sampah',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700),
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
                _buildSubscriptionPicker(),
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
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _primaryColor.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: _primaryColor, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Isi form di bawah untuk melaporkan masalah terkait layanan '
              'retribusi sampah Anda. Pengaduan akan ditinjau dalam 1–3 hari kerja.',
              style: TextStyle(fontSize: 12, color: Color(0xFF166534)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Langganan Sampah Terkait',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        if (_loadingSubscriptions)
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
        else if (_subscriptionsError != null)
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
                Text(_subscriptionsError!,
                    style: const TextStyle(
                        color: Color(0xFFEF4444), fontSize: 13)),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _loadingSubscriptions = true;
                      _subscriptionsError = null;
                    });
                    _loadSubscriptions();
                  },
                  child: const Text('Coba lagi',
                      style: TextStyle(
                          color: _primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          )
        else if (_subscriptions.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD1D5DB)),
            ),
            child: const Text(
              'Tidak ada langganan sampah aktif.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
            ),
          )
        else
          DropdownButtonFormField<LanggananSampahModel>(
            value: _selectedSubscription,
            isExpanded: true,
            decoration: _inputDecoration(
              hint: 'Pilih langganan sampah...',
              prefix: const Icon(Icons.recycling_rounded,
                  size: 18, color: Color(0xFF9CA3AF)),
            ),
            items: _subscriptions.map((s) {
              return DropdownMenuItem<LanggananSampahModel>(
                value: s,
                child: Text(
                  '${s.subscriptionNo} — ${s.address}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedSubscription = v),
            validator: (_) =>
                _selectedSubscription == null ? 'Pilih langganan sampah' : null,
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
            hint: 'Contoh: Sampah tidak diangkut selama 3 hari',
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
                'Jelaskan masalah yang Anda alami secara detail, termasuk waktu '
                'kejadian, lokasi, dan dampak yang dirasakan...',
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
    final isImage = _pickedFile != null &&
        ['jpg', 'jpeg', 'png']
            .contains(_pickedFile!.extension?.toLowerCase() ?? '');
    final isPdf = _pickedFile != null &&
        (_pickedFile!.extension?.toLowerCase() == 'pdf');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Lampiran Bukti',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Opsional',
                style: TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Format: JPG, PNG, atau PDF. Maks 10MB.',
          style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
        ),
        const SizedBox(height: 8),

        // Preview gambar jika file dipilih dan bertipe gambar
        if (isImage && _pickedFile!.bytes != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Image.memory(
                  _pickedFile!.bytes!,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => setState(() => _pickedFile = null),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(150),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 16, color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withAlpha(160),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.image_rounded,
                            color: Colors.white, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _pickedFile!.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.swap_horiz_rounded, size: 16),
            label: const Text('Ganti Foto'),
            style: TextButton.styleFrom(
              foregroundColor: _primaryColor,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
          ),
        ] else ...[
          GestureDetector(
            onTap: _pickFile,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: isPdf
                    ? const Color(0xFFF0FDF4)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isPdf ? _primaryColor : const Color(0xFFD1D5DB),
                  width: isPdf ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isPdf
                          ? _primaryColor.withAlpha(20)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isPdf
                          ? Icons.picture_as_pdf_rounded
                          : Icons.add_photo_alternate_rounded,
                      color: isPdf
                          ? _primaryColor
                          : const Color(0xFF6B7280),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPdf
                              ? _pickedFile!.name
                              : 'Tambahkan foto atau dokumen bukti',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isPdf
                                ? FontWeight.w500
                                : FontWeight.w400,
                            color: isPdf
                                ? const Color(0xFF374151)
                                : const Color(0xFF9CA3AF),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (!isPdf) ...[
                          const SizedBox(height: 2),
                          const Text(
                            'Ketuk untuk memilih dari galeri atau file',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFFBBBBBB),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isPdf)
                    GestureDetector(
                      onTap: () => setState(() => _pickedFile = null),
                      child: const Icon(Icons.close_rounded,
                          size: 18, color: Color(0xFF9CA3AF)),
                    )
                  else
                    const Icon(Icons.chevron_right_rounded,
                        color: Color(0xFF9CA3AF), size: 20),
                ],
              ),
            ),
          ),
        ],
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
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _primaryColor.withAlpha(80),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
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
        borderSide: const BorderSide(color: _primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }
}
