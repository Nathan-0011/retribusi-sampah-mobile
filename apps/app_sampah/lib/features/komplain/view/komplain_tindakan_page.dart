
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/komplain_cubit.dart';
import '../cubit/komplain_state.dart';
import '../data/komplain_model.dart';
import '../widgets/step_indicator.dart';

class KomplainTindakanPage extends StatefulWidget {
  const KomplainTindakanPage({
    super.key,
    required this.komplain,
  });

  final Komplain komplain;

  @override
  State<KomplainTindakanPage> createState() => _KomplainTindakanPageState();
}

class _KomplainTindakanPageState extends State<KomplainTindakanPage> {
  late final TextEditingController _penjelasanController;

  @override
  void initState() {
    super.initState();
    _penjelasanController = TextEditingController();
  }

  @override
  void dispose() {
    _penjelasanController.dispose();
    super.dispose();
  }

  void _submitTindakan() {
    if (_penjelasanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Penjelasan pengerjaan tidak boleh kosong'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<KomplainCubit>().submitTindakan(
          komplainId: widget.komplain.id,
          komentar: _penjelasanController.text.trim(), // Duplikat teks ke komentar agar lolos validasi wajib backend
          penjelasanTindakan: _penjelasanController.text.trim(),
          catatan: '-', // Isian catatan default aman
        );
  }

  @override
  Widget build(BuildContext context) => BlocListener<KomplainCubit, KomplainState>(
        listenWhen: (previous, current) =>
            current is KomplainTindakanSuccess || current is KomplainTindakanFailure,
        listener: (context, state) {
          if (state is KomplainTindakanSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.grabGreen,
              ),
            );

            // Move to step 3
            Future.delayed(const Duration(milliseconds: 500), () {
              if (!context.mounted) return;
              context.read<KomplainCubit>().updateStep(3);
            });
          }

          if (state is KomplainTindakanFailure) {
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
            final isSubmitting = state is KomplainTindakanSubmitting;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Content
                StepContent(
                  step: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Isi Tindakan Pengerjaan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextHint,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Single Penjelasan Pengerjaan field
                      _buildTextField(
                        controller: _penjelasanController,
                        label: 'Penjelasan Pengerjaan *',
                        hint: 'Tuliskan secara detail pengerjaan atau tindakan yang telah dilakukan di lapangan...',
                        maxLines: 8,
                        enabled: !isSubmitting,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Buttons
                Row(
                  children: [
                    // Kembali button
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: isSubmitting
                              ? null
                              : () {
                                  context.read<KomplainCubit>().updateStep(1);
                                },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.grabGreen,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            '← Kembali',
                            style: TextStyle(
                              color: AppColors.grabGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Lanjut button
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isSubmitting ? null : _submitTindakan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.grabGreen,
                            disabledBackgroundColor: AppColors.grabGreen.withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Lanjut Upload Bukti →',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required int maxLines,
    required bool enabled,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.grabTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            minLines: maxLines > 1 ? maxLines - 2 : 1,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.grabTextHint,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.grabDivider,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.grabGreen,
                  width: 1.5,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.grabDivider,
                ),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.grabTextPrimary,
            ),
          ),
        ],
      );
}
