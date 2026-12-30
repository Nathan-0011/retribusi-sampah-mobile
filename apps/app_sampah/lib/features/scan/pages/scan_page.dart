import 'package:flutter/material.dart';
import '../widgets/scan_overlay.dart';
import '../widgets/scan_animation.dart';
import '../widgets/scan_buttons.dart';

class ScanPage extends StatelessWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Colors.black, // Dark background for camera feel
      body: Stack(
        children: [
          // 1. Camera Background Mock
          // In real implementation, this would be the CameraPreview widget
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Opacity(
                opacity: 0.2,
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 200,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),

          // 2. Scan Overlay (Transparent hole + Borders)
          const ScanOverlay(),

          // 3. Animated Scan Line
          const ScanAnimation(),

          // 4. Header with Guidance
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                const Spacer(),
                _buildGuidance(),
                const SizedBox(height: 40),
                // 5. Action Buttons
                const ScanButtons(),
              ],
            ),
          ),
        ],
      ),
    );

  Widget _buildHeader(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scan Pembayaran Retribusi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  'Scan QR pelanggan untuk validasi pembayaran',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

  Widget _buildGuidance() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
      ),
      child: const Column(
        children: [
          Text(
            'Arahkan QR Code pelanggan ke dalam kotak scan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Pastikan kode terlihat jelas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
}
