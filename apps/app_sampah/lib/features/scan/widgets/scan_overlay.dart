import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class ScanOverlay extends StatelessWidget {
  const ScanOverlay({super.key});

  static const double _scanBoxSize = 260;
  static const double _scanBoxRadius = 24;
  static const double _borderWidth = 4;
  static const Color _borderColor = Color(0xFF00B14F); // Brand Green

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          // 🔴 OVERLAY: Luar kotak blur 30% (gelap), dalam kotak transparan (clear camera)
          CustomPaint(
            painter: ScanBoxPainter(
              boxSize: _scanBoxSize,
              borderRadius: _scanBoxRadius,
              overlayOpacity: 0.3, // 30% opacity blur effect
            ),
            size: Size.infinite,
          ),
          // 🟢 GREEN BORDER - Border kotak scan area
          Center(
            child: Container(
              width: _scanBoxSize,
              height: _scanBoxSize,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _borderColor,
                  width: _borderWidth,
                ),
                borderRadius: BorderRadius.circular(_scanBoxRadius),
              ),
            ),
          ),
          // ⭐ CORNER INDICATORS - Dekorasi sudut profesional
          Center(
            child: SizedBox(
              width: _scanBoxSize + 30,
              height: _scanBoxSize + 30,
              child: Stack(
                children: [
                  _buildCorner(Alignment.topLeft),
                  _buildCorner(Alignment.topRight),
                  _buildCorner(Alignment.bottomLeft),
                  _buildCorner(Alignment.bottomRight),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _buildCorner(Alignment alignment) => Align(
        alignment: alignment,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            border: Border(
              top: alignment == Alignment.topLeft ||
                      alignment == Alignment.topRight
                  ? const BorderSide(color: Colors.white, width: _borderWidth)
                  : BorderSide.none,
              bottom: alignment == Alignment.bottomLeft ||
                      alignment == Alignment.bottomRight
                  ? const BorderSide(color: Colors.white, width: _borderWidth)
                  : BorderSide.none,
              left: alignment == Alignment.topLeft ||
                      alignment == Alignment.bottomLeft
                  ? const BorderSide(color: Colors.white, width: _borderWidth)
                  : BorderSide.none,
              right: alignment == Alignment.topRight ||
                      alignment == Alignment.bottomRight
                  ? const BorderSide(color: Colors.white, width: _borderWidth)
                  : BorderSide.none,
            ),
          ),
        ),
      );
}

/// Custom Painter untuk membuat overlay effect:
/// - Luar kotak: blur/dark (30% opacity)
/// - Dalam kotak: transparan (camera clear)
class ScanBoxPainter extends CustomPainter {
  final double boxSize;
  final double borderRadius;
  final double overlayOpacity;

  ScanBoxPainter({
    required this.boxSize,
    required this.borderRadius,
    required this.overlayOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: overlayOpacity)
      ..style = PaintingStyle.fill;

    // Buat path untuk area yang akan di-overlay (luar kotak)
    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Kurangi hole di tengah untuk scan box (transparency)
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final boxHalfSize = boxSize / 2;

    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - boxHalfSize,
          centerY - boxHalfSize,
          boxSize,
          boxSize,
        ),
        Radius.circular(borderRadius),
      ),
    );

    // Set fill rule untuk membuat hole (evenOdd = transparan di tengah)
    path.fillType = ui.PathFillType.evenOdd;

    // Draw path dengan overlay opacity
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(ScanBoxPainter oldDelegate) => false;
}
