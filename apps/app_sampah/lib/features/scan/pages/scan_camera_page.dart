/// SCAN CAMERA PAGE - Halaman utama scanning QR code
///
/// Features:
/// - Camera feed (atau mock untuk dev)
/// - QR scan overlay dengan frame di tengah
/// - Flash toggle
/// - Back button
/// - Manual input option

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';
import '../widgets/scan_overlay.dart';

class ScanCameraPage extends StatefulWidget {
  const ScanCameraPage({super.key});

  @override
  State<ScanCameraPage> createState() => _ScanCameraPageState();
}

class _ScanCameraPageState extends State<ScanCameraPage> {
  late TextEditingController _manualInputController;

  @override
  void initState() {
    super.initState();
    _manualInputController = TextEditingController();

    // Initialize camera on page load
    Future.microtask(() {
      if (!mounted) return;
      context.read<ScanCubit>().initializeCamera();
    });
  }

  @override
  void dispose() {
    _manualInputController.dispose();
    super.dispose();
  }

  void _showManualInputDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Input Manual - ID Pelanggan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Jika scan gagal, masukkan nomor ID pelanggan secara manual',
              style: TextStyle(fontSize: 12, color: AppColors.grabTextHint),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _manualInputController,
              decoration: InputDecoration(
                hintText: 'Contoh: CUST-001',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final customerId = _manualInputController.text.trim();
              if (customerId.isNotEmpty) {
                context.read<ScanCubit>().manualInputCustomerId(customerId);
                Navigator.pop(context);
              }
            },
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 2, // Scan button index
        child: Scaffold(
          backgroundColor: Colors.black,
          body: BlocListener<ScanCubit, ScanState>(
            listenWhen: (previous, current) => current is ScanSuccess,
            listener: (context, state) {
              if (state is ScanSuccess) {
                // Navigate to payment detail page
                context.go(
                  '${AppRoutes.scan}/detail',
                  extra: state.billing,
                );
              }
            },
            child: BlocBuilder<ScanCubit, ScanState>(
              builder: (context, state) {
                // Show initializing state
                if (state is ScanCameraInitializing) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation(AppColors.grabGreen),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Inisialisasi Kamera...',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                        ),
                      ],
                    ),
                  );
                }

                // Show camera ready state
                if (state is ScanCameraReady) {
                  return _buildCameraScreen(context, state);
                }

                // Show scanning state
                if (state is ScanProcessing) {
                  return _buildScanningState();
                }

                // Show error state
                if (state is ScanFailure) {
                  return _buildErrorState(context, state);
                }

                // Default
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(AppColors.grabGreen),
                  ),
                );
              },
            ),
          ),
        ),
      );

  Widget _buildCameraScreen(BuildContext context, ScanCameraReady state) {
    final isFlashOn = state.isFlashOn;

    return Stack(
      children: [
        // Real active hardware camera scanner
        MobileScanner(
          controller: MobileScannerController(
            torchEnabled: isFlashOn,
            facing: CameraFacing.back,
            detectionSpeed: DetectionSpeed.normal,
          ),
          onDetect: (capture) {
            final barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final code = barcodes.first.rawValue;
              if (code != null && code.isNotEmpty) {
                context.read<ScanCubit>().processQRCode(code);
              }
            }
          },
        ),

        // QR Scan Overlay
        const Positioned.fill(
          child: ScanOverlay(),
        ),

        // Top bar - Back + Title
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              Text(
                'Scan Pembayaran',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 40), // Placeholder untuk balance
            ],
          ),
        ),

        // Bottom bar - Flash + Manual Input
        Positioned(
          bottom: 24,
          left: 16,
          right: 16,
          child: Row(
            children: [
              // Flash button
              GestureDetector(
                onTap: () => context.read<ScanCubit>().toggleFlash(),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isFlashOn
                        ? AppColors.grabGreen
                        : Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isFlashOn
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Manual input button
              Expanded(
                child: GestureDetector(
                  onTap: _showManualInputDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Input Manual',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScanningState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(AppColors.grabGreen),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Memproses QR Code...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      );

  Widget _buildErrorState(BuildContext context, ScanFailure state) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFE82C2C).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 36,
                  color: Color(0xFFE82C2C),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Scan Gagal',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  if (state.retryable)
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.read<ScanCubit>().retryScan(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.grabGreen,
                        ),
                        child: const Text('Coba Lagi'),
                      ),
                    )
                  else
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            context.read<ScanCubit>().resetToScan(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.grabGreen,
                        ),
                        child: const Text('Kembali'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}
