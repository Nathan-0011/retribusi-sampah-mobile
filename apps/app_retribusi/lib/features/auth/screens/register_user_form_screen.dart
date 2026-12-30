import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/register_repository.dart';

/// Layar isi data akun — ditampilkan ketika NIK sudah terdaftar di sistem
/// tetapi belum memiliki akun login.
///
/// User hanya perlu mengisi: username, nama tampilan, password, konfirmasi password.
class RegisterUserFormScreen extends StatefulWidget {
  const RegisterUserFormScreen({super.key});

  @override
  State<RegisterUserFormScreen> createState() => _RegisterUserFormScreenState();
}

class _RegisterUserFormScreenState extends State<RegisterUserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  late final int _taxpayerId;
  late final String _fullName;
  late final String _nik;

  final _repo = RegisterRepository();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _taxpayerId = args['taxpayer_id'] as int;
    _fullName = args['full_name'] as String? ?? '';
    _nik = args['nik'] as String? ?? '';
    // Pre-fill display name jika full_name tersedia
    if (_displayNameCtrl.text.isEmpty && _fullName.isNotEmpty) {
      _displayNameCtrl.text = _fullName;
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _displayNameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _repo.register(
        username: _usernameCtrl.text.trim(),
        displayName: _displayNameCtrl.text.trim(),
        password: _passwordCtrl.text,
        confirmPassword: _confirmPasswordCtrl.text,
        taxpayerId: _taxpayerId,
      );

      if (!mounted) return;

      // Navigasi ke sukses — kembali ke login dengan pesan
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/register/success',
        (route) => route.settings.name == '/' || route.settings.name == '/login',
        arguments: {'username': _usernameCtrl.text.trim()},
      );
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: RetribusiColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Buat Akun',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                // ── Info NIK terdaftar ─────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF81C784)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF2E7D32), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NIK Terdaftar',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                            if (_fullName.isNotEmpty)
                              Text(
                                _fullName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Lengkapi Data Akun',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Buat username dan password untuk masuk ke aplikasi.',
                  style: TextStyle(fontSize: 13, color: RetribusiColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 24),
                // ── Username ───────────────────────────────────────────
                _buildTextField(
                  controller: _usernameCtrl,
                  label: 'Username',
                  hint: 'Contoh: john.doe',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.text,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Username tidak boleh kosong';
                    if (v.length < 4) return 'Username minimal 4 karakter';
                    if (!RegExp(r'^[a-z0-9._-]+$').hasMatch(v.toLowerCase())) {
                      return 'Username hanya boleh huruf kecil, angka, titik, underscore, atau strip';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                // ── Nama Tampilan ──────────────────────────────────────
                _buildTextField(
                  controller: _displayNameCtrl,
                  label: 'Nama Tampilan',
                  hint: 'Nama yang ditampilkan di aplikasi',
                  icon: Icons.badge_outlined,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Nama tampilan tidak boleh kosong';
                    if (v.length < 2) return 'Nama tampilan minimal 2 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                // ── Password ───────────────────────────────────────────
                _buildPasswordField(
                  controller: _passwordCtrl,
                  label: 'Password',
                  hint: 'Minimal 8 karakter',
                  obscure: _obscurePassword,
                  onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password tidak boleh kosong';
                    if (v.length < 8) return 'Password minimal 8 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                // ── Konfirmasi Password ────────────────────────────────
                _buildPasswordField(
                  controller: _confirmPasswordCtrl,
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi password Anda',
                  obscure: _obscureConfirmPassword,
                  onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Konfirmasi password tidak boleh kosong';
                    if (v != _passwordCtrl.text) return 'Password tidak cocok';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // ── Error ──────────────────────────────────────────────
                if (_errorMessage != null) ...[
                  _buildErrorBox(_errorMessage!),
                  const SizedBox(height: 20),
                ],
                // ── Tombol Daftar ──────────────────────────────────────
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE9ECEF), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RetribusiColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RetribusiColors.belumLunas, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RetribusiColors.belumLunas, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: RetribusiColors.textSecondary),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE9ECEF), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RetribusiColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RetribusiColors.belumLunas, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RetribusiColors.belumLunas, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildErrorBox(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RetribusiColors.belumLunas.withAlpha(12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RetribusiColors.belumLunas.withAlpha(60)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: RetribusiColors.belumLunas, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: RetribusiColors.belumLunas, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 52,
      child: _isLoading
          ? Container(
              decoration: BoxDecoration(gradient: RetribusiColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
              child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: RetribusiColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: RetribusiColors.primary.withAlpha(70), blurRadius: 14, offset: const Offset(0, 5))],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _submit,
                  borderRadius: BorderRadius.circular(14),
                  child: const Center(
                    child: Text('Daftar', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
    );
  }
}
