import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../data/register_repository.dart';

/// Layar pendaftaran lengkap — ditampilkan ketika NIK belum terdaftar di sistem.
///
/// Bagian 1: Data wajib retribusi (nama lengkap, tipe wajib pajak, wilayah, alamat, no. hp, dll)
/// Bagian 2: Data akun login (username, nama tampilan, password)
class RegisterTaxpayerFormScreen extends StatefulWidget {
  const RegisterTaxpayerFormScreen({super.key});

  @override
  State<RegisterTaxpayerFormScreen> createState() => _RegisterTaxpayerFormScreenState();
}

class _RegisterTaxpayerFormScreenState extends State<RegisterTaxpayerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // ── Taxpayer controllers ───────────────────────────────────────────────────
  final _fullNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // ── User controllers ──────────────────────────────────────────────────────
  final _usernameCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  // ── Route args ────────────────────────────────────────────────────────────
  late final String _nik;

  // ── Reference data state ──────────────────────────────────────────────────
  List<DropdownItem> _obligorTypes = [];
  DropdownItem? _selectedObligorType;
  bool _loadingObligorTypes = true;

  List<DropdownItem> _provinces = [];
  DropdownItem? _selectedProvince;
  bool _loadingProvinces = true;

  List<DropdownItem> _districts = [];
  DropdownItem? _selectedDistrict;
  bool _loadingDistricts = false;

  List<DropdownItem> _subDistricts = [];
  DropdownItem? _selectedSubDistrict;
  bool _loadingSubDistricts = false;

  List<DropdownItem> _villages = [];
  DropdownItem? _selectedVillage;
  bool _loadingVillages = false;

  final _repo = RegisterRepository();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _nik = args['nik'] as String? ?? '';
    _loadReferenceData();
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    _usernameCtrl.dispose();
    _displayNameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReferenceData() async {
    try {
      final results = await Future.wait([
        _repo.getObligorTypes(),
        _repo.getProvinces(),
      ]);
      if (!mounted) return;
      setState(() {
        _obligorTypes = results[0];
        _loadingObligorTypes = false;
        _provinces = results[1];
        _loadingProvinces = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingObligorTypes = false;
        _loadingProvinces = false;
      });
    }
  }

  Future<void> _onProvinceChanged(DropdownItem? value) async {
    if (value == null) return;
    setState(() {
      _selectedProvince = value;
      _selectedDistrict = null;
      _selectedSubDistrict = null;
      _selectedVillage = null;
      _districts = [];
      _subDistricts = [];
      _villages = [];
      _loadingDistricts = true;
    });
    try {
      final districts = await _repo.getDistricts(value.id);
      if (!mounted) return;
      setState(() {
        _districts = districts;
        _loadingDistricts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingDistricts = false);
    }
  }

  Future<void> _onDistrictChanged(DropdownItem? value) async {
    if (value == null) return;
    setState(() {
      _selectedDistrict = value;
      _selectedSubDistrict = null;
      _selectedVillage = null;
      _subDistricts = [];
      _villages = [];
      _loadingSubDistricts = true;
    });
    try {
      final subDistricts = await _repo.getSubDistricts(value.id);
      if (!mounted) return;
      setState(() {
        _subDistricts = subDistricts;
        _loadingSubDistricts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingSubDistricts = false);
    }
  }

  Future<void> _onSubDistrictChanged(DropdownItem? value) async {
    if (value == null) return;
    setState(() {
      _selectedSubDistrict = value;
      _selectedVillage = null;
      _villages = [];
      _loadingVillages = true;
    });
    try {
      final villages = await _repo.getVillages(value.id);
      if (!mounted) return;
      setState(() {
        _villages = villages;
        _loadingVillages = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingVillages = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedObligorType == null) {
      setState(() => _errorMessage = 'Pilih tipe wajib retribusi terlebih dahulu.');
      return;
    }
    if (_selectedVillage == null) {
      setState(() => _errorMessage = 'Pilih wilayah sampai tingkat desa/kelurahan.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final taxpayerData = <String, dynamic>{
        'nik': _nik,
        'full_name': _fullNameCtrl.text.trim(),
        'obligor_type_id': _selectedObligorType!.id,
        'village_id': _selectedVillage!.id,
        'address': _addressCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        if (_whatsappCtrl.text.isNotEmpty) 'whatsapp': _whatsappCtrl.text.trim(),
        if (_emailCtrl.text.isNotEmpty) 'email': _emailCtrl.text.trim(),
      };

      await _repo.register(
        username: _usernameCtrl.text.trim(),
        displayName: _displayNameCtrl.text.trim(),
        password: _passwordCtrl.text,
        confirmPassword: _confirmPasswordCtrl.text,
        taxpayerData: taxpayerData,
      );

      if (!mounted) return;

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
          'Daftar Akun Baru',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(28),
            children: [
              // ── Info NIK ───────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFCC02)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFFE65100), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'NIK $_nik belum terdaftar. Lengkapi data di bawah untuk mendaftar.',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFBF360C), height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ════════════════════════════════════════════════════════
              //  SECTION 1: DATA WAJIB RETRIBUSI
              // ════════════════════════════════════════════════════════
              _buildSectionHeader(
                icon: Icons.person_search_rounded,
                title: 'Data Wajib Retribusi',
                subtitle: 'Lengkapi data identitas Anda',
              ),
              const SizedBox(height: 16),

              // Nama Lengkap
              _buildTextField(
                controller: _fullNameCtrl,
                label: 'Nama Lengkap',
                hint: 'Sesuai KTP',
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nama lengkap tidak boleh kosong';
                  if (v.length < 2) return 'Nama lengkap minimal 2 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Tipe Wajib Retribusi
              _buildDropdown<DropdownItem>(
                label: 'Tipe Wajib Retribusi',
                hint: _loadingObligorTypes ? 'Memuat...' : 'Pilih tipe',
                icon: Icons.category_outlined,
                value: _selectedObligorType,
                items: _obligorTypes,
                enabled: !_loadingObligorTypes && _obligorTypes.isNotEmpty,
                onChanged: (v) => setState(() => _selectedObligorType = v),
              ),
              const SizedBox(height: 14),

              // ── Cascading wilayah ──────────────────────────────────
              _buildDropdown<DropdownItem>(
                label: 'Provinsi',
                hint: _loadingProvinces ? 'Memuat...' : 'Pilih provinsi',
                icon: Icons.map_outlined,
                value: _selectedProvince,
                items: _provinces,
                enabled: !_loadingProvinces && _provinces.isNotEmpty,
                onChanged: _onProvinceChanged,
              ),
              const SizedBox(height: 14),

              _buildDropdown<DropdownItem>(
                label: 'Kabupaten/Kota',
                hint: _loadingDistricts ? 'Memuat...' : (_selectedProvince == null ? 'Pilih provinsi dahulu' : 'Pilih kabupaten/kota'),
                icon: Icons.location_city_outlined,
                value: _selectedDistrict,
                items: _districts,
                enabled: !_loadingDistricts && _districts.isNotEmpty,
                onChanged: _onDistrictChanged,
              ),
              const SizedBox(height: 14),

              _buildDropdown<DropdownItem>(
                label: 'Kecamatan',
                hint: _loadingSubDistricts ? 'Memuat...' : (_selectedDistrict == null ? 'Pilih kabupaten/kota dahulu' : 'Pilih kecamatan'),
                icon: Icons.account_balance_outlined,
                value: _selectedSubDistrict,
                items: _subDistricts,
                enabled: !_loadingSubDistricts && _subDistricts.isNotEmpty,
                onChanged: _onSubDistrictChanged,
              ),
              const SizedBox(height: 14),

              _buildDropdown<DropdownItem>(
                label: 'Desa/Kelurahan',
                hint: _loadingVillages ? 'Memuat...' : (_selectedSubDistrict == null ? 'Pilih kecamatan dahulu' : 'Pilih desa/kelurahan'),
                icon: Icons.home_work_outlined,
                value: _selectedVillage,
                items: _villages,
                enabled: !_loadingVillages && _villages.isNotEmpty,
                onChanged: (v) => setState(() => _selectedVillage = v),
              ),
              const SizedBox(height: 14),

              // Alamat
              TextFormField(
                controller: _addressCtrl,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration(
                  label: 'Alamat',
                  hint: 'Alamat lengkap sesuai KTP',
                  icon: Icons.location_on_outlined,
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Alamat tidak boleh kosong';
                  if (v.length < 5) return 'Alamat terlalu singkat';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // No. HP
              _buildTextField(
                controller: _phoneCtrl,
                label: 'Nomor HP',
                hint: 'Contoh: 08123456789',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nomor HP tidak boleh kosong';
                  if (v.length < 9 || v.length > 15) return 'Nomor HP tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // WhatsApp (opsional)
              _buildTextField(
                controller: _whatsappCtrl,
                label: 'Nomor WhatsApp (Opsional)',
                hint: 'Kosongkan jika sama dengan No. HP',
                icon: Icons.chat_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v != null && v.isNotEmpty && (v.length < 9 || v.length > 15)) {
                    return 'Nomor WhatsApp tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Email (opsional)
              _buildTextField(
                controller: _emailCtrl,
                label: 'Email (Opsional)',
                hint: 'contoh@email.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v != null && v.isNotEmpty && !RegExp(r'^[\w.-]+@[\w.-]+\.\w+$').hasMatch(v)) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // ════════════════════════════════════════════════════════
              //  SECTION 2: DATA AKUN LOGIN
              // ════════════════════════════════════════════════════════
              _buildSectionHeader(
                icon: Icons.account_circle_outlined,
                title: 'Data Akun Login',
                subtitle: 'Buat akun untuk masuk ke aplikasi',
              ),
              const SizedBox(height: 16),

              // Username
              _buildTextField(
                controller: _usernameCtrl,
                label: 'Username',
                hint: 'Contoh: john.doe',
                icon: Icons.alternate_email_rounded,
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

              // Nama tampilan
              _buildTextField(
                controller: _displayNameCtrl,
                label: 'Nama Tampilan',
                hint: 'Nama yang tampil di aplikasi',
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Nama tampilan tidak boleh kosong';
                  if (v.length < 2) return 'Nama tampilan minimal 2 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Password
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

              // Konfirmasi password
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
              const SizedBox(height: 24),

              // ── Error ──────────────────────────────────────────────
              if (_errorMessage != null) ...[
                _buildErrorBox(_errorMessage!),
                const SizedBox(height: 20),
              ],

              // ── Tombol Daftar ──────────────────────────────────────
              _buildSubmitButton(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Widget Helpers ─────────────────────────────────────────────────────────

  Widget _buildSectionHeader({required IconData icon, required String title, required String subtitle}) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: RetribusiColors.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: RetribusiColors.textPrimary)),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: RetribusiColors.textSecondary)),
          ],
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({required String label, required String hint, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      alignLabelWithHint: true,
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      decoration: _inputDecoration(label: label, hint: hint, icon: icon),
      validator: validator,
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required String hint,
    required IconData icon,
    required T? value,
    required List<T> items,
    required bool enabled,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      hint: Text(hint, style: const TextStyle(fontSize: 14, color: RetribusiColors.textSecondary)),
      decoration: _inputDecoration(label: label, hint: '', icon: icon).copyWith(hintText: null),
      items: enabled
          ? items.map((item) => DropdownMenuItem<T>(value: item, child: Text(item.toString(), overflow: TextOverflow.ellipsis))).toList()
          : [],
      onChanged: enabled ? onChanged : null,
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
                    child: Text('Daftar Sekarang', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
    );
  }
}
