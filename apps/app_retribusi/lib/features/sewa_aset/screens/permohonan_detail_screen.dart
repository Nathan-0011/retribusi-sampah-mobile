import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/catalog_item_model.dart';
import '../models/permohonan_document_model.dart';
import '../models/permohonan_model.dart';
import '../repositories/permohonan_repository.dart';

/// Detail satu permohonan + aksi: Ajukan / Batalkan
/// Route: /sewa-aset/permohonan/detail
/// Arguments: PermohonanModel
class PermohonanDetailScreen extends StatefulWidget {
  const PermohonanDetailScreen({super.key, required this.permohonan});

  final PermohonanModel permohonan;

  @override
  State<PermohonanDetailScreen> createState() =>
      _PermohonanDetailScreenState();
}

class _PermohonanDetailScreenState extends State<PermohonanDetailScreen> {
  final _repo = PermohonanRepository();

  late PermohonanModel _permohonan;
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _permohonan = widget.permohonan;
    // Reload to get full detail including documents
    _reloadDetail();
  }

  Future<void> _reloadDetail() async {
    setState(() => _isLoadingDetail = true);
    try {
      final updated = await _repo.getDetail(_permohonan.id);
      if (mounted) setState(() => _permohonan = updated);
    } catch (_) {
      // Non-fatal — show whatever we have
    } finally {
      if (mounted) setState(() => _isLoadingDetail = false);
    }
  }

  // ── Aksi: Ajukan ──────────────────────────────────────────────────────────
  Future<void> _submit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ajukan Permohonan?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        content: const Text(
          'Permohonan akan dikirim ke petugas untuk diproses.\n'
          'Pastikan semua dokumen pendukung sudah dilampirkan.',
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
                style: TextStyle(color: RetribusiColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: RetribusiColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Ajukan',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await _repo.submit(_permohonan.id);
      // Reload detail
      final updated = await _repo.getDetail(_permohonan.id);
      if (mounted) {
        setState(() {
          _permohonan = updated;
          _changed = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permohonan berhasil diajukan!'),
            backgroundColor: Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
          ),
        );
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Aksi: Batalkan ────────────────────────────────────────────────────────
  Future<void> _cancel() async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Batalkan Permohonan?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Berikan alasan pembatalan:',
              style:
                  TextStyle(fontSize: 13, color: RetribusiColors.textSecondary),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'Contoh: Tidak jadi karena...',
                hintStyle: const TextStyle(
                    fontSize: 13, color: RetribusiColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali',
                style: TextStyle(color: RetribusiColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonCtrl.text.trim().isEmpty) return;
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: RetribusiColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Batalkan',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirmed != true || reasonCtrl.text.trim().isEmpty) {
      reasonCtrl.dispose();
      return;
    }

    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();

    setState(() => _isLoading = true);
    try {
      await _repo.cancel(_permohonan.id, reason: reason);
      final updated = await _repo.getDetail(_permohonan.id);
      if (mounted) {
        setState(() {
          _permohonan = updated;
          _changed = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permohonan dibatalkan.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      // Route sudah dipop oleh tombol back/browser back.
      // Jangan panggil Navigator.pop() lagi di callback ini agar tidak double-pop.
      onPopInvokedWithResult: (_, __) {},
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: RetribusiColors.surface,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StatusCard(permohonan: _permohonan),
                      const SizedBox(height: 16),
                      _InfoCard(permohonan: _permohonan),
                      const SizedBox(height: 16),
                      _DocumentsCard(
                        permohonan: _permohonan,
                        isLoadingDetail: _isLoadingDetail,
                        repo: _repo,
                        onChanged: () async {
                          await _reloadDetail();
                          _changed = true;
                        },
                      ),
                      const SizedBox(height: 16),
                      _TimelineCard(permohonan: _permohonan),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildActions(),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: RetribusiColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(_changed ? true : null),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Permohonan',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16),
          ),
          Text(
            _permohonan.noSurat,
            style:
                const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    if (!_permohonan.canSubmit && !_permohonan.canCancel) {
      return const SizedBox.shrink();
    }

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
      child: _isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: CircularProgressIndicator(
                    color: RetribusiColors.primary),
              ),
            )
          : Row(
              children: [
                // Batalkan
                if (_permohonan.canCancel)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: RetribusiColors.primary,
                        side: const BorderSide(
                            color: RetribusiColors.primary),
                        padding:
                            const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Batalkan',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                if (_permohonan.canCancel && _permohonan.canSubmit)
                  const SizedBox(width: 12),
                // Ajukan
                if (_permohonan.canSubmit)
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: RetribusiColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding:
                            const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Ajukan ke Petugas',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Documents Card — upload / delete dokumen (hanya saat DRAFT)
// ─────────────────────────────────────────────────────────────────────────────

class _DocumentsCard extends StatelessWidget {
  const _DocumentsCard({
    required this.permohonan,
    required this.isLoadingDetail,
    required this.repo,
    required this.onChanged,
  });

  final PermohonanModel permohonan;
  final bool isLoadingDetail;
  final PermohonanRepository repo;
  final VoidCallback onChanged;

  bool get _isDraft => permohonan.status == 'draft';

  @override
  Widget build(BuildContext context) {
    final docs = permohonan.documents ?? [];

    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.attach_file_rounded,
                  size: 16, color: RetribusiColors.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Dokumen Kelengkapan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
              ),
              if (_isDraft)
                GestureDetector(
                  onTap: () => _showUploadSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: RetribusiColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded,
                            size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Tambah',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF3F4F6), thickness: 1, height: 1),
          const SizedBox(height: 10),

          // ── List documents ───────────────────────────────────────────────
          if (isLoadingDetail)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: RetribusiColors.primary,
                  ),
                ),
              ),
            )
          else if (docs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(
                    _isDraft
                        ? Icons.upload_file_rounded
                        : Icons.folder_off_rounded,
                    size: 28,
                    color: RetribusiColors.textSecondary.withAlpha(80),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isDraft
                          ? 'Belum ada dokumen. Tap "Tambah" untuk mengunggah.'
                          : 'Tidak ada dokumen yang dilampirkan.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: RetribusiColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ...docs.map((doc) => _DocumentTile(
                  doc: doc,
                  canDelete: _isDraft,
                  onDelete: () => _confirmDelete(context, doc),
                )),
        ],
      ),
    );
  }

  Future<void> _showUploadSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UploadDocumentSheet(
        repo: repo,
        applicationId: permohonan.id,
        onUploaded: onChanged,
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, PermohonanDocument doc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Dokumen?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        content: Text(
          'Dokumen "${doc.displayFileName}" akan dihapus.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
                style: TextStyle(color: RetribusiColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: RetribusiColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await repo.deleteDocument(
          applicationId: permohonan.id, documentId: doc.id);
      onChanged();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal hapus: ${e.toString()}'),
          backgroundColor: RetribusiColors.primary,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }
}

// ── Document tile ─────────────────────────────────────────────────────────────

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.doc,
    required this.canDelete,
    required this.onDelete,
  });
  final PermohonanDocument doc;
  final bool canDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isPdf = doc.isPdf;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isPdf
                  ? const Color(0xFFFEF2F2)
                  : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isPdf
                  ? Icons.picture_as_pdf_rounded
                  : Icons.image_rounded,
              size: 18,
              color: isPdf
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.displayFileName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: RetribusiColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (doc.notes != null && doc.notes!.isNotEmpty)
                  Text(
                    doc.notes!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: RetribusiColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (canDelete)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  size: 18, color: RetribusiColors.jatuhTempo),
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
        ],
      ),
    );
  }
}

// ── Upload bottom sheet ────────────────────────────────────────────────────────

class _UploadDocumentSheet extends StatefulWidget {
  const _UploadDocumentSheet({
    required this.repo,
    required this.applicationId,
    required this.onUploaded,
  });
  final PermohonanRepository repo;
  final int applicationId;
  final VoidCallback onUploaded;

  @override
  State<_UploadDocumentSheet> createState() => _UploadDocumentSheetState();
}

class _UploadDocumentSheetState extends State<_UploadDocumentSheet> {
  List<CatalogItem> _docTypes = [];
  bool _isLoadingTypes = true;
  bool _isUploading = false;
  String? _error;

  CatalogItem? _selectedType;
  PlatformFile? _pickedFile;
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDocTypes();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDocTypes() async {
    try {
      final types = await widget.repo.getCatalogDocumentTypes();
      if (mounted) {
        setState(() {
          _docTypes = types;
          _isLoadingTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoadingTypes = false;
        });
      }
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: false,
      withReadStream: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _pickedFile = result.files.first);
    }
  }

  Future<void> _upload() async {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Pilih jenis dokumen terlebih dahulu.'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    if (_pickedFile == null || _pickedFile!.path == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Pilih file yang akan diunggah.'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    setState(() => _isUploading = true);
    try {
      await widget.repo.addDocument(
        applicationId: widget.applicationId,
        documentTypeId: _selectedType!.id,
        filePath: _pickedFile!.path!,
        fileName: _pickedFile!.name,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      widget.onUploaded();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Upload gagal: ${e.toString()}'),
          backgroundColor: RetribusiColors.primary,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text(
            'Unggah Dokumen',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: RetribusiColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Format: PDF, JPG, JPEG, PNG — maks. 10 MB',
            style:
                TextStyle(fontSize: 12, color: RetribusiColors.textSecondary),
          ),
          const SizedBox(height: 20),

          // Jenis dokumen
          const Text(
            'Jenis Dokumen *',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textPrimary),
          ),
          const SizedBox(height: 6),
          if (_isLoadingTypes)
            const LinearProgressIndicator(color: RetribusiColors.primary)
          else if (_error != null)
            Text('Gagal memuat: $_error',
                style: const TextStyle(
                    fontSize: 12, color: RetribusiColors.jatuhTempo))
          else
            DropdownButtonFormField<CatalogItem>(
              value: _selectedType,
              hint: const Text('Pilih jenis dokumen…',
                  style: TextStyle(
                      fontSize: 13, color: RetribusiColors.textSecondary)),
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
              ),
              items: _docTypes
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.name,
                            style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v),
            ),
          const SizedBox(height: 16),

          // Pilih file
          const Text(
            'File *',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textPrimary),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickFile,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _pickedFile != null
                    ? RetribusiColors.primary.withAlpha(8)
                    : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _pickedFile != null
                      ? RetribusiColors.primary.withAlpha(80)
                      : const Color(0xFFE5E7EB),
                  width: _pickedFile != null ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _pickedFile != null
                        ? Icons.check_circle_rounded
                        : Icons.upload_file_rounded,
                    size: 20,
                    color: _pickedFile != null
                        ? RetribusiColors.primary
                        : RetribusiColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _pickedFile != null
                          ? _pickedFile!.name
                          : 'Tap untuk memilih file…',
                      style: TextStyle(
                        fontSize: 13,
                        color: _pickedFile != null
                            ? RetribusiColors.textPrimary
                            : RetribusiColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_pickedFile != null)
                    Text(
                      '${(_pickedFile!.size / 1024).toStringAsFixed(0)} KB',
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Catatan (opsional)
          const Text(
            'Catatan (opsional)',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textPrimary),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _notesCtrl,
            maxLines: 2,
            maxLength: 300,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Contoh: KTP asli pemohon',
              hintStyle: const TextStyle(
                  color: RetribusiColors.textSecondary, fontSize: 13),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Upload button
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isUploading ? null : _upload,
              style: ElevatedButton.styleFrom(
                backgroundColor: RetribusiColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_upload_rounded, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Unggah ke Server',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Card — hero status besar di atas
// ─────────────────────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.permohonan});
  final PermohonanModel permohonan;

  @override
  Widget build(BuildContext context) {
    final (statusColor, bgColor, icon) = switch (permohonan.status) {
      'draft' => (
          const Color(0xFF6B7280),
          const Color(0xFFF9FAFB),
          Icons.drafts_rounded,
        ),
      'submitted' => (
          const Color(0xFF2563EB),
          const Color(0xFFEFF6FF),
          Icons.send_rounded,
        ),
      'approved_kasubbid' || 'approved_kabid' => (
          const Color(0xFFF59E0B),
          const Color(0xFFFFFBEB),
          Icons.hourglass_empty_rounded,
        ),
      'approved' => (
          const Color(0xFF16A34A),
          const Color(0xFFF0FDF4),
          Icons.check_circle_outline_rounded,
        ),
      'rejected' => (
          RetribusiColors.primary,
          const Color(0xFFFFF1F2),
          Icons.cancel_outlined,
        ),
      'cancelled' => (
          const Color(0xFF9CA3AF),
          const Color(0xFFF9FAFB),
          Icons.do_not_disturb_on_outlined,
        ),
      _ => (
          const Color(0xFF6B7280),
          const Color(0xFFF9FAFB),
          Icons.info_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withAlpha(50)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permohonan.statusLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _statusDesc(permohonan.status),
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor.withAlpha(180),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusDesc(String status) {
    switch (status) {
      case 'draft':
        return 'Permohonan tersimpan sebagai draft.\nLampirkan dokumen lalu klik "Ajukan ke Petugas".';
      case 'submitted':
        return 'Sudah dikirim ke petugas.\nMenunggu verifikasi awal.';
      case 'approved_kasubbid':
        return 'Disetujui Kepala Sub Bidang.\nMenunggu persetujuan Kepala Bidang.';
      case 'approved_kabid':
        return 'Disetujui Kepala Bidang.\nMenunggu persetujuan Kepala Badan.';
      case 'approved':
        return 'Permohonan disetujui!\nPerjanjian sewa akan segera disiapkan.';
      case 'rejected':
        return 'Permohonan ditolak.\nSilakan hubungi petugas untuk informasi lebih lanjut.';
      case 'cancelled':
        return 'Permohonan dibatalkan.';
      default:
        return '';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info Card — detail semua field
// ─────────────────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.permohonan});
  final PermohonanModel permohonan;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined,
                  size: 16, color: RetribusiColors.primary),
              const SizedBox(width: 8),
              const Text(
                'Detail Permohonan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(
              color: Color(0xFFF3F4F6), thickness: 1, height: 1),
          const SizedBox(height: 14),
          _InfoRow(
              label: 'No. Surat', value: permohonan.noSurat),
          _InfoRow(
              label: 'ID Aset', value: '#${permohonan.assetId}'),
          _InfoRow(
              label: 'Jenis',
              value: permohonan.applicationTypeLabel),
          if (permohonan.purposeName != null)
            _InfoRow(
                label: 'Peruntukan',
                value: permohonan.purposeName!),
          _InfoRow(
              label: 'Durasi', value: permohonan.durationLabel),
          if (permohonan.notes != null && permohonan.notes!.isNotEmpty)
            _InfoRow(label: 'Catatan', value: permohonan.notes!),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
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
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Timeline Card — riwayat perubahan status
// ─────────────────────────────────────────────────────────────────────────────

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.permohonan});
  final PermohonanModel permohonan;

  @override
  Widget build(BuildContext context) {
    final steps = [
      _TimelineStep(
        label: 'Draft Dibuat',
        timestamp: permohonan.createdAt,
        isDone: true,
        isActive: permohonan.status == 'draft',
      ),
      _TimelineStep(
        label: 'Diajukan',
        timestamp: permohonan.submittedAt,
        isDone: permohonan.submittedAt != null,
        isActive: permohonan.status == 'submitted',
      ),
      _TimelineStep(
        label: 'Proses Verifikasi',
        timestamp: null,
        isDone: ['approved_kasubbid', 'approved_kabid', 'approved']
            .contains(permohonan.status),
        isActive: ['approved_kasubbid', 'approved_kabid']
            .contains(permohonan.status),
      ),
      _TimelineStep(
        label: 'Disetujui',
        timestamp: permohonan.approvedAt,
        isDone: permohonan.isApproved,
        isActive: permohonan.isApproved,
      ),
    ];

    return SurfaceCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timeline_rounded,
                  size: 16, color: RetribusiColors.primary),
              const SizedBox(width: 8),
              const Text(
                'Riwayat Status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: RetribusiColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(
              color: Color(0xFFF3F4F6), thickness: 1, height: 1),
          const SizedBox(height: 14),
          ...steps.asMap().entries.map((entry) {
            final i = entry.key;
            final step = entry.value;
            return _TimelineItem(
              step: step,
              isLast: i == steps.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

class _TimelineStep {
  const _TimelineStep({
    required this.label,
    required this.timestamp,
    required this.isDone,
    required this.isActive,
  });
  final String label;
  final String? timestamp;
  final bool isDone;
  final bool isActive;
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.step, required this.isLast});
  final _TimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    const successColor = Color(0xFF16A34A);
    const submittedColor = Color(0xFF2563EB);
    const warningColor = Color(0xFFF59E0B);

    final label = step.label.toLowerCase();

    final activeColor = label.contains('diajukan')
        ? submittedColor
        : label.contains('proses')
            ? warningColor
            : label.contains('disetujui')
                ? successColor
                : RetribusiColors.primary;

    final dotColor = step.isActive
        ? activeColor
        : step.isDone
            ? successColor
            : const Color(0xFFE5E7EB);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dot + line
        SizedBox(
          width: 24,
          child: Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
                child: step.isDone
                    ? const Icon(Icons.check_rounded,
                        size: 12, color: Colors.white)
                    : step.isActive
                        ? const Icon(Icons.circle, size: 8, color: Colors.white)
                        : null,
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 28,
                  color: step.isDone
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFE5E7EB),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: step.isActive
                        ? activeColor
                        : step.isDone
                            ? RetribusiColors.textPrimary
                            : RetribusiColors.textSecondary,
                  ),
                ),
                if (step.timestamp != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      _formatTimestamp(step.timestamp!),
                      style: const TextStyle(
                        fontSize: 11,
                        color: RetribusiColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(String raw) {
    // raw: "2026-04-16 07:23:42.822431+00" → "16 Apr 2026, 07:23"
    try {
      final dt = DateTime.parse(raw.replaceFirst(' ', 'T'));
      final local = dt.toLocal();
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
      ];
      final h = local.hour.toString().padLeft(2, '0');
      final m = local.minute.toString().padLeft(2, '0');
      return '${local.day} ${months[local.month]} ${local.year}, $h:$m';
    } catch (_) {
      return raw;
    }
  }
}
