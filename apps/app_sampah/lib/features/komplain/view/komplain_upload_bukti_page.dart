/// KOMPLAIN UPLOAD BUKTI PAGE - Tahap 3: Upload Foto Bukti
///
/// Features:
/// - Ambil foto langsung dari kamera
/// - Pilih foto dari galeri
/// - Preview foto terpilih
/// - Validasi wajib minimal 1 foto bukti untuk menyelesaikan komplain

import 'dart:io';

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../cubit/komplain_cubit.dart';
import '../cubit/komplain_state.dart';
import '../data/komplain_model.dart';
import '../widgets/step_indicator.dart';

class KomplainUploadBuktiPage extends StatefulWidget {
  const KomplainUploadBuktiPage({
    super.key,
    required this.komplain,
  });

  final Komplain komplain;

  @override
  State<KomplainUploadBuktiPage> createState() => _KomplainUploadBuktiPageState();
}

class _KomplainUploadBuktiPageState extends State<KomplainUploadBuktiPage> {
  final List<File> _selectedFiles = [];
  final _imagePicker = ImagePicker();
  late final TextEditingController _catatanController;

  @override
  void initState() {
    super.initState();
    _catatanController = TextEditingController();
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedFiles.add(File(pickedFile.path));
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal ambil foto: $e')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final pickedFiles = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (pickedFiles.isNotEmpty) {
        setState(() {
          _selectedFiles.addAll(
            pickedFiles.map((f) => File(f.path)).toList(),
          );
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal pilih foto: $e')),
      );
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  void _submitBukti() {
    final catatan = _catatanController.text.trim();
    if (catatan.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Catatan penyelesaian minimal 10 karakter!',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<KomplainCubit>().submitResolve(
          komplainId: widget.komplain.id,
          notes: catatan,
          proofImage: _selectedFiles.isNotEmpty ? _selectedFiles.first : null,
        );
  }

  @override
  Widget build(BuildContext context) => BlocListener<KomplainCubit, KomplainState>(
        listenWhen: (previous, current) =>
            current is KomplainUploadBuktiSuccess || current is KomplainUploadBuktiFailure,
        listener: (context, state) {
          if (state is KomplainUploadBuktiSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.grabGreen,
              ),
            );

            // Kembali ke halaman daftar komplain setelah berhasil resolve
            Future.delayed(const Duration(milliseconds: 800), () {
              if (!context.mounted) return;
              // Pop semua halaman detail dan kembali ke list
              Navigator.of(context).popUntil((route) => route.isFirst);
            });
          }

          if (state is KomplainUploadBuktiFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<KomplainCubit, KomplainState>(
          builder: (context, state) {
            final isUploading = state is KomplainUploadBuktiLoading;
            final uploadProgress = (state is KomplainUploadBuktiLoading) ? state.uploadProgress : 0.0;
            final hasSelectedPhotos = _selectedFiles.isNotEmpty;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Content Card
                StepContent(
                  step: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Catatan Penyelesaian',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextHint,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _catatanController,
                        maxLines: 3,
                        maxLength: 2000,
                        decoration: InputDecoration(
                          hintText:
                              'Jelaskan tindakan yang telah dilakukan (min. 10 karakter)...',
                          hintStyle: const TextStyle(
                              fontSize: 12, color: AppColors.grabTextHint),
                          filled: true,
                          fillColor: AppColors.grabSurface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.grabDivider),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.grabDivider),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.grabGreen),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                          counterText: '',
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Foto Bukti Penyelesaian (Opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextHint,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Upload selector / photo grid
                      if (!hasSelectedPhotos)
                        _buildSelectionInterface()
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Foto Terpilih (${_selectedFiles.length})',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.grabTextPrimary,
                                  ),
                                ),
                                const Text(
                                  'Wajib min. 1 foto',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.grabGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildPhotoGrid(),
                            const SizedBox(height: 16),
                            _buildActionButtons(),
                          ],
                        ),

                      // Upload progress
                      if (isUploading) ...[
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: uploadProgress,
                            minHeight: 8,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation(AppColors.grabGreen),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Mengunggah... ${(uploadProgress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grabTextHint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Navigation Buttons Row
                Row(
                  children: [
                    // Kembali button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isUploading
                            ? null
                            : () {
                                context.read<KomplainCubit>().updateStep(2);
                              },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.grabGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          '← Kembali',
                          style: TextStyle(
                            color: AppColors.grabGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Selesai button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isUploading ? null : _submitBukti,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.grabGreen, // Selalu hijau karena foto opsional
                          foregroundColor: Colors.white,
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isUploading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : const Text(
                                'Kirim & Selesai ✓',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );

  Widget _buildSelectionInterface() => Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.grabSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grabDivider, width: 1.5),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 48,
                  color: AppColors.grabGreen,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unggah Foto Bukti Kerja',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.grabTextPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Silakan pilih foto dari galeri atau ambil foto\nlangsung menggunakan kamera HP Anda.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.grabTextHint,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    // Option 1: Camera
                    Expanded(
                      child: InkWell(
                        onTap: _pickFromCamera,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.grabGreenLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.grabGreen.withValues(alpha: 0.3)),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.camera_alt_rounded, color: AppColors.grabGreen, size: 24),
                              SizedBox(height: 6),
                              Text(
                                'Ambil Foto',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.grabGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Option 2: Gallery
                    Expanded(
                      child: InkWell(
                        onTap: _pickFromGallery,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.grabDivider),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.photo_library_rounded, color: AppColors.grabTextHint, size: 24),
                              SizedBox(height: 6),
                              Text(
                                'Pilih Galeri',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.grabTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );

  Widget _buildActionButtons() => Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.camera_alt_outlined,
              label: 'Kamera',
              onPressed: _pickFromCamera,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              icon: Icons.photo_library_outlined,
              label: 'Galeri',
              onPressed: _pickFromGallery,
            ),
          ),
        ],
      );

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) =>
      ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.grabGreen,
          side: const BorderSide(color: AppColors.grabGreen),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      );

  Widget _buildPhotoGrid() => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: _selectedFiles.length,
        itemBuilder: (context, index) {
          final file = _selectedFiles[index];
          return Stack(
            children: [
              // Photo
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.grabDivider,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    file,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Delete button
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => _removeFile(index),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
