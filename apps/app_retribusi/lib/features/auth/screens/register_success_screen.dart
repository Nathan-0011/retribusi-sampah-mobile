import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Layar sukses registrasi — ditampilkan setelah pendaftaran berhasil.
class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final username = args?['username'] as String? ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Ikon sukses ───────────────────────────────────────────
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32), size: 60),
              ),
              const SizedBox(height: 32),
              const Text(
                'Pendaftaran Berhasil!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: RetribusiColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (username.isNotEmpty) ...[
                Text(
                  'Akun dengan username "$username" berhasil dibuat.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: RetribusiColors.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const Text(
                'Silakan masuk menggunakan username dan password yang telah Anda daftarkan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: RetribusiColors.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 48),
              // ── Tombol masuk ──────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RetribusiColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: RetribusiColors.primary.withAlpha(70),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                        '/login',
                        (route) => false,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      child: const Center(
                        child: Text(
                          'Masuk ke Akun',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
