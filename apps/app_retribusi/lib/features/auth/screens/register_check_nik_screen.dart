import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../data/register_repository.dart';

/// Layar pertama registrasi — masyarakat memasukkan NIK untuk dicek.
///
/// Hasil cek:
///   - NIK terdaftar, belum punya akun → lanjut ke [RegisterUserFormScreen]
///   - NIK belum terdaftar → lanjut ke [RegisterTaxpayerFormScreen]
///   - NIK terdaftar, sudah punya akun → tampilkan pesan error
class RegisterCheckNikScreen extends StatefulWidget {
  const RegisterCheckNikScreen({super.key});

  @override
  State<RegisterCheckNikScreen> createState() => _RegisterCheckNikScreenState();
}

class _RegisterCheckNikScreenState extends State<RegisterCheckNikScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  final _repo = RegisterRepository();

  @override
  void dispose() {
    _nikCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkNik() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _repo.checkNik(_nikCtrl.text.trim());

      if (!mounted) return;

      if (result.hasAccount) {
        setState(() {
          _errorMessage = result.message ?? 'NIK ini sudah memiliki akun. Silakan login.';
        });
        return;
      }

      if (result.found) {
        // NIK terdaftar, belum punya akun → isi data user saja
        Navigator.of(context).pushNamed(
          '/register/user-form',
          arguments: {
            'taxpayer_id': result.taxpayerId,
            'full_name': result.fullName,
            'nik': _nikCtrl.text.trim(),
          },
        );
      } else {
        // NIK belum terdaftar → isi data wajib retribusi + user
        Navigator.of(context).pushNamed(
          '/register/taxpayer-form',
          arguments: {'nik': _nikCtrl.text.trim()},
        );
      }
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
          'Daftar Akun',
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
                const SizedBox(height: 16),
                // ── Ikon dan judul ─────────────────────────────────────
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: RetribusiColors.primaryGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.fingerprint_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Cek NIK Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Masukkan NIK (Nomor Induk Kependudukan) Anda untuk memulai pendaftaran.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: RetribusiColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                // ── Input NIK ──────────────────────────────────────────
                TextFormField(
                  controller: _nikCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'NIK (16 digit)',
                    hintText: 'Contoh: 1234567890123456',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    counterText: '',
                    filled: true,
                    fillColor: const Color(0xFFF8F9FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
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
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'NIK tidak boleh kosong';
                    if (v.length != 16) return 'NIK harus tepat 16 digit';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // ── Error message ──────────────────────────────────────
                if (_errorMessage != null) ...[
                  Container(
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
                            _errorMessage!,
                            style: const TextStyle(
                              color: RetribusiColors.belumLunas,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                // ── Tombol Cek NIK ─────────────────────────────────────
                SizedBox(
                  height: 52,
                  child: _isLoading
                      ? Container(
                          decoration: BoxDecoration(
                            gradient: RetribusiColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            ),
                          ),
                        )
                      : DecoratedBox(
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
                              onTap: _checkNik,
                              borderRadius: BorderRadius.circular(14),
                              child: const Center(
                                child: Text(
                                  'Cek NIK',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                // ── Kembali ke login ───────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Sudah punya akun? ',
                      style: TextStyle(fontSize: 13, color: RetribusiColors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: RetribusiColors.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: RetribusiColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
