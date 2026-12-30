import 'package:flutter/material.dart';

class ScanButtons extends StatelessWidget {
  const ScanButtons({super.key});

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            icon: Icons.flash_on_rounded,
            label: 'Nyalakan Flash',
            onTap: () {},
          ),
          _ActionButton(
            icon: Icons.keyboard_rounded,
            label: 'Input Manual',
            onTap: () {},
            isPrimary: true,
          ),
          _ActionButton(
            icon: Icons.flip_camera_ios_rounded,
            label: 'Putar Kamera',
            onTap: () {},
          ),
        ],
      ),
    );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isPrimary ? const Color(0xFF00B14F) : Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
}
