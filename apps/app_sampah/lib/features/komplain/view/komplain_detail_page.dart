
import 'package:cached_network_image/cached_network_image.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_shell.dart';
import '../cubit/komplain_cubit.dart';
import '../cubit/komplain_state.dart';
import '../data/komplain_model.dart';
import '../widgets/step_indicator.dart';
import 'komplain_tindakan_page.dart';
import 'komplain_upload_bukti_page.dart';

class KomplainDetailPage extends StatefulWidget {
  const KomplainDetailPage({
    super.key,
    required this.komplainId,
  });

  final String komplainId;

  @override
  State<KomplainDetailPage> createState() => _KomplainDetailPageState();
}

class _KomplainDetailPageState extends State<KomplainDetailPage> {
  int _currentStep = 1;
  Komplain? _komplain;

  @override
  void initState() {
    super.initState();
    context.read<KomplainCubit>().fetchKomplainDetail(widget.komplainId);
  }

  @override
  Widget build(BuildContext context) => BlocListener<KomplainCubit, KomplainState>(
        listener: (context, state) {
          if (state is KomplainDetailLoaded) {
            setState(() {
              _komplain = state.komplain;
              _currentStep = state.currentStep;
            });
          }

          if (state is KomplainCompletionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.grabGreen,
              ),
            );
            context.pop();
          }

          if (state is KomplainDetailFailure) {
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
            // Loader jika data utama komplain belum dimuat
            if (_komplain == null) {
              if (state is KomplainDetailLoading) {
                return AppShell(
                  currentIndex: 3,
                  child: Scaffold(
                    appBar: AppBar(
                      backgroundColor: AppColors.grabGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                      title: const Text('Detail Komplain', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    body: const Center(
                      child: CircularProgressIndicator(color: AppColors.grabGreen),
                    ),
                  ),
                );
              }

              if (state is KomplainDetailFailure) {
                return AppShell(
                  currentIndex: 3,
                  child: Scaffold(
                    appBar: AppBar(
                      backgroundColor: AppColors.grabGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                      title: const Text('Detail Komplain', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    body: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(state.message),
                        ],
                      ),
                    ),
                  ),
                );
              }

              // Fallback loader
              return AppShell(
                currentIndex: 3,
                child: Scaffold(
                  appBar: AppBar(
                    backgroundColor: AppColors.grabGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    title: const Text('Detail Komplain', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                  body: const Center(
                    child: CircularProgressIndicator(color: AppColors.grabGreen),
                  ),
                ),
              );
            }

            // Tampilan Utama Premium dengan Bottom Navigation Bar
            return AppShell(
              currentIndex: 3,
              child: Scaffold(
                backgroundColor: AppColors.grabSurface,
                appBar: AppBar(
                  backgroundColor: AppColors.grabGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                  titleSpacing: 0,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Komplain #${_komplain!.nomorKomplain}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
                      ),
                      const Text(
                        'Proses dan selesaikan aduan warga',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Step indicator
                      StepIndicator(
                        currentStep: _currentStep,
                        onStepTapped: (step) {
                          setState(() {
                            _currentStep = step;
                          });
                          context.read<KomplainCubit>().updateStep(step);
                        },
                      ),

                      const SizedBox(height: 12),

                      // Content berdasarkan step
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _buildStepContent(
                          context: context,
                          step: _currentStep,
                          komplain: _komplain!,
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _buildStepContent({
    required BuildContext context,
    required int step,
    required Komplain komplain,
  }) {
    switch (step) {
      case 1:
        return _buildDetailStep(komplain);
      case 2:
        return KomplainTindakanPage(komplain: komplain);
      case 3:
        return KomplainUploadBuktiPage(komplain: komplain);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDetailStep(Komplain komplain) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info card
          StepContent(
            step: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Nomor Komplain', komplain.nomorKomplain),
                const SizedBox(height: 12),
                _buildInfoRow('Nama Pelapor', komplain.namaPelapor),
                const SizedBox(height: 12),
                _buildInfoRow('Alamat', komplain.alamat),
                const SizedBox(height: 12),
                _buildInfoRow(
                  'Tanggal Komplain',
                  DateFormat('d MMMM yyyy HH:mm', 'id_ID').format(komplain.tanggalKomplain),
                ),
                const SizedBox(height: 12),
                _buildInfoRow('Subjek', komplain.subjek),
                const SizedBox(height: 12),
                _buildDeskripsiRow('Deskripsi', komplain.deskripsi),
                const SizedBox(height: 12),
                _buildStatusRow('Status', komplain.status),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Foto lampiran
          if (komplain.fotoLampiran.isNotEmpty) ...[
            const Text(
              'Foto Lampiran dari Masyarakat',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.grabTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _buildPhotoGallery(komplain.fotoLampiran),
            const SizedBox(height: 16),
          ],

          // Action button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _currentStep = 2;
                });
                context.read<KomplainCubit>().updateStep(2);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.grabGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Mulai Tindak Lanjut →',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      );

  Widget _buildInfoRow(String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grabTextHint,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.grabTextPrimary,
              ),
            ),
          ),
        ],
      );

  Widget _buildDeskripsiRow(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grabTextHint,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.grabTextPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      );

  Widget _buildStatusRow(String label, KomplainStatus status) => Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grabTextHint,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Color(status.colorValue).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(status.colorValue),
              ),
            ),
          ),
        ],
      );

  Widget _buildPhotoGallery(List<String> photos) => SizedBox(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: photos.length,
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.only(right: index < photos.length - 1 ? 10 : 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: photos[index],
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported_rounded),
                ),
              ),
            ),
          ),
        ),
      );
}
