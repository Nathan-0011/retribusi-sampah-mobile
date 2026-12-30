import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final FocusNode _emailFocus;
  late final FocusNode _passwordFocus;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _handleLogin(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.grabGreen,
      // Mencegah keyboard mendorong Scaffold secara otomatis agar background hijau tetap terlihat
      resizeToAvoidBottomInset: false,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            context.go(AppRoutes.home);
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.message)),
                  ],
                ),
                backgroundColor: const Color(0xFFE82C2C),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        child: Stack(
          children: [
            // ── Background Hijau (Tetap di belakang) ─────────────
            Container(
              width: double.infinity,
              height: size.height,
              color: AppColors.grabGreen,
            ),

            // ── Konten Scrollable ──────────────────────────────
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      // Branding Section (Header Hijau)
                      SizedBox(
                        height: size.height * 0.28,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.12),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.recycling_rounded,
                                size: 40,
                                color: AppColors.grabGreen,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'TAPATUPA',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Petugas Retribusi TAPATUPA',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Form Section (Card Putih)
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          minHeight: size.height * 0.72,
                        ),
                        padding:
                            EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 20),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(40),
                            topRight: Radius.circular(40),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selamat Datang!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.grabTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Masuk Ke akun anda !',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.grabTextSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),

                          // Login Button
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) {
                              final isLoading = state is AuthLoading;
                              return SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: FilledButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => _handleLogin(context),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.grabGreen,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'MASUK',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 28),

                          // Divider
                          Row(
                            children: [
                              const Expanded(
                                  child: Divider(
                                      color: AppColors.grabDivider,
                                      thickness: 1)),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'atau',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.grabTextHint,
                                  ),
                                ),
                              ),
                              const Expanded(
                                  child: Divider(
                                      color: AppColors.grabDivider,
                                      thickness: 1)),
                            ],
                          ),
                          const SizedBox(height: 20),

                            // Forgot Password
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    _showForgotPasswordFlow(context),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.grabGreen,
                                  padding: EdgeInsets.zero,
                                ),
                                child: const Text(
                                  AppStrings.forgotPassword,
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Login Button
                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final isLoading = state is AuthLoading;
                                return SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: FilledButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => _handleLogin(context),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.grabGreen,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 2,
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text(
                                            'MASUK',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 16),

                            const SizedBox(height: 32),
                            const Center(
                              child: Text(
                                '© 2026 TAPATUPA\nAplikasi Petugas Retribusi Sampah Kabupaten Tapanuli Utara',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grabTextHint,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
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
    );
  }

  // ── Forgot Password Flow (GUI Only) ──────────────────────────────────────────

  void _showForgotPasswordFlow(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ForgotPasswordFlow(),
    );
  }
}

// ── Forgot Password Step-by-Step UI ──────────────────────────────────────────

class _ForgotPasswordFlow extends StatefulWidget {
  const _ForgotPasswordFlow();

  @override
  State<_ForgotPasswordFlow> createState() => _ForgotPasswordFlowState();
}

class _ForgotPasswordFlowState extends State<_ForgotPasswordFlow> {
  int _currentStep = 0; // 0: Input Email/Phone, 1: OTP, 2: New Password

  void _nextStep() {
    setState(() => _currentStep++);
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(
          top: 24,
          left: 24,
          right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildStepContent(),
        ),
      );

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _StepInput(
          title: 'Lupa Kata Sandi',
          subtitle:
              'Masukkan email atau nomor telepon Anda untuk menerima kode OTP',
          label: 'Email / No. Telepon',
          hint: 'Contoh: 08123456789',
          buttonLabel: 'Kirim Kode OTP',
          onPressed: _nextStep,
        );
      case 1:
        return _StepInput(
          title: 'Verifikasi OTP',
          subtitle:
              'Masukkan 6 digit kode yang telah dikirimkan ke email/nomor Anda',
          label: 'Kode OTP',
          hint: '123456',
          buttonLabel: 'Verifikasi',
          onPressed: _nextStep,
          isOtp: true,
        );
      case 2:
        return _StepInput(
          title: 'Kata Sandi Baru',
          subtitle: 'Buat kata sandi baru yang kuat dan mudah Anda ingat',
          label: 'Kata Sandi Baru',
          hint: '••••••••',
          buttonLabel: 'Perbarui Kata Sandi',
          isPassword: true,
          onPressed: () {
            Navigator.pop(context);
            _showSuccessDialog();
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.grabGreen, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Berhasil!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kata sandi Anda telah berhasil diperbarui. Silakan masuk kembali.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grabTextSecondary),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.grabGreen,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepInput extends StatelessWidget {
  const _StepInput({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.hint,
    required this.buttonLabel,
    required this.onPressed,
    this.isOtp = false,
    this.isPassword = false,
  });

  final String title;
  final String subtitle;
  final String label;
  final String hint;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool isOtp;
  final bool isPassword;

  @override
  Widget build(BuildContext context) => Column(
        key: ValueKey(title),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.grabDivider,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text(title,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.grabTextPrimary)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.grabTextSecondary)),
          const SizedBox(height: 24),
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grabTextPrimary)),
          const SizedBox(height: 8),
          TextField(
            obscureText: isPassword,
            keyboardType: isOtp ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: AppColors.grabSurface,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grabDivider)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.grabDivider)),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.grabGreen,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: Text(buttonLabel,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      );
}

// ─── Shared Grab-style Input Field ────────────────────────────────────────────

class _GrabTextField extends StatelessWidget {
  const _GrabTextField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.grabTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.grabTextPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.grabSurface,
            prefixIcon:
                Icon(prefixIcon, size: 20, color: AppColors.grabTextHint),
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.grabDivider),
            ),
          ),
          onSubmitted: onSubmitted != null ? (_) => onSubmitted!() : null,
        ),
      ],
    );
  }
}
