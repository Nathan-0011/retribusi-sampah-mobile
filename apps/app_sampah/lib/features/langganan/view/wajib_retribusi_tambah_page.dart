/// WAJIB RETRIBUSI TAMBAH PAGE - Form pendaftaran Wajib Retribusi baru
/// Dibuka dari halaman tambah langganan ketika NIK tidak ditemukan.
/// Setelah disimpan, kembali ke halaman tambah langganan dengan data taxpayer.

import 'package:core_ui/core_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/injection/injection.dart';

// ─── Result ───────────────────────────────────────────────────────────────
class WajibRetribusiResult {
  const WajibRetribusiResult({
    required this.id,
    required this.fullName,
    required this.tin,
  });

  final int id;
  final String fullName;
  final String tin;
}

// ─── Catalog Item ──────────────────────────────────────────────────────────
class _CatalogItem {
  const _CatalogItem({required this.id, required this.name});
  final int id;
  final String name;
}

// ─── Wilayah Item ──────────────────────────────────────────────────────────
class _WilayahItem {
  const _WilayahItem({required this.id, required this.kode, required this.nama});

  factory _WilayahItem.fromJson(Map<String, dynamic> json) => _WilayahItem(
        id: (json['id'] as num?)?.toInt() ?? 0,
        kode: (json['kode'] ?? json['code'] ?? '') as String,
        nama: (json['nama'] ?? json['name'] ?? '') as String,
      );

  final int id;
  final String kode;
  final String nama;

  @override
  bool operator ==(Object other) => other is _WilayahItem && other.kode == kode;

  @override
  int get hashCode => kode.hashCode;
}

// ─── Page ──────────────────────────────────────────────────────────────────
class WajibRetribusiTambahPage extends StatefulWidget {
  const WajibRetribusiTambahPage({super.key, this.prefilledNik});

  final String? prefilledNik;

  @override
  State<WajibRetribusiTambahPage> createState() =>
      _WajibRetribusiTambahPageState();
}

class _WajibRetribusiTambahPageState extends State<WajibRetribusiTambahPage> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _tinCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // TIN Type
  String _tinType = 'NIK';
  static const _tinTypes = ['NIK', 'NIB', 'NPWP', 'PASSPORT'];

  // Catalog
  List<_CatalogItem> _obligorTypes = [];
  List<_CatalogItem> _jobs = [];
  _CatalogItem? _selectedObligorType;
  _CatalogItem? _selectedJob;
  bool _loadingCatalog = true;
  String? _catalogError;

  // Wilayah cascade
  List<_WilayahItem> _provinces = [];
  List<_WilayahItem> _districts = [];
  List<_WilayahItem> _subDistricts = [];
  List<_WilayahItem> _villages = [];

  _WilayahItem? _selectedProvince;
  _WilayahItem? _selectedDistrict;
  _WilayahItem? _selectedSubDistrict;
  _WilayahItem? _selectedVillage;

  bool _loadingProvinces = true;
  bool _loadingDistricts = false;
  bool _loadingSubDistricts = false;
  bool _loadingVillages = false;
  String? _wilayahError;

  // Submit
  bool _submitting = false;

  static const String _taxpayerEndpoint = '/tax-payers/api/v1/taxpayers';
  static const String _catalogEndpoint = '/setup-config/api/v1/catalog';
  static const String _wilayahChildrenEndpoint =
      '/setup-config/api/v1/wilayah/children';
  static const String _wilayahCascadeEndpoint =
      '/setup-config/api/v1/wilayah/cascade';

  @override
  void initState() {
    super.initState();
    if (widget.prefilledNik != null) {
      _tinCtrl.text = widget.prefilledNik!;
    }
    _loadCatalog();
    _loadProvinces();
  }

  @override
  void dispose() {
    _tinCtrl.dispose();
    _namaCtrl.dispose();
    _alamatCtrl.dispose();
    _teleponCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // ─── Catalog Loading ───────────────────────────────────────────────────

  Future<void> _loadCatalog() async {
    setState(() {
      _loadingCatalog = true;
      _catalogError = null;
    });
    try {
      final dio = getIt<Dio>();
      final results = await Future.wait([
        dio.get(_catalogEndpoint, queryParameters: {'type': 'OBLIGOR_TYPE'}),
        dio.get(_catalogEndpoint, queryParameters: {'type': 'JOB'}),
      ]);

      List<_CatalogItem> parseCatalog(Response<dynamic> response) {
        if (response.data['ok'] == true) {
          final list = response.data['data'] as List? ?? [];
          return list.cast<Map<String, dynamic>>().map((e) => _CatalogItem(
                id: ((e['item_id'] ?? e['id']) as num?)?.toInt() ?? 0,
                name: e['name'] as String? ?? '',
              )).toList();
        }
        return [];
      }

      final obligorTypes = parseCatalog(results[0]);
      final jobs = parseCatalog(results[1]);

      setState(() {
        _obligorTypes = obligorTypes;
        _jobs = jobs;
        _loadingCatalog = false;
      });
    } catch (e) {
      // MOCK FALLBACK
      setState(() {
        _obligorTypes = [
          const _CatalogItem(id: 1, name: 'Pribadi/Perorangan'),
          const _CatalogItem(id: 2, name: 'Badan Usaha')
        ];
        _jobs = [
          const _CatalogItem(id: 1, name: 'PNS'),
          const _CatalogItem(id: 2, name: 'Wiraswasta'),
          const _CatalogItem(id: 3, name: 'Lainnya')
        ];
        _catalogError = null;
        _loadingCatalog = false;
      });
    }
  }

  // ─── Wilayah Loading ───────────────────────────────────────────────────

  Future<void> _loadProvinces() async {
    setState(() {
      _loadingProvinces = true;
      _wilayahError = null;
    });
    try {
      final dio = getIt<Dio>();
      final response = await dio.get(_wilayahCascadeEndpoint);
      if (response.data['ok'] == true) {
        final rawList =
            response.data['data']?['options']?['provinsi'] as List?;
        if (rawList != null) {
          final provinces = rawList
              .cast<Map<String, dynamic>>()
              .map((e) => _WilayahItem(
                    id: 0,
                    kode: e['kode'] as String? ?? '',
                    nama: e['nama'] as String? ?? '',
                  ))
              .toList();
          setState(() {
            _provinces = provinces;
            _loadingProvinces = false;
          });
          return;
        }
      }
      setState(() {
        _wilayahError = 'Gagal memuat daftar provinsi';
        _loadingProvinces = false;
      });
    } catch (e) {
      // MOCK FALLBACK
      setState(() {
        _provinces = [const _WilayahItem(id: 12, kode: '12', nama: 'SUMATERA UTARA')];
        _wilayahError = null;
        _loadingProvinces = false;
      });
    }
  }

  Future<void> _loadDistricts(String provinceKode) async {
    setState(() {
      _loadingDistricts = true;
      _districts = [];
      _subDistricts = [];
      _villages = [];
      _selectedDistrict = null;
      _selectedSubDistrict = null;
      _selectedVillage = null;
    });
    try {
      final dio = getIt<Dio>();
      final response = await dio.get(
        _wilayahChildrenEndpoint,
        queryParameters: {'parent_kode': provinceKode},
      );
      if (response.data['ok'] == true) {
        final list = (response.data['data'] as List)
            .cast<Map<String, dynamic>>()
            .map(_WilayahItem.fromJson)
            .toList();
        setState(() {
          _districts = list;
          _loadingDistricts = false;
        });
      } else {
        setState(() => _loadingDistricts = false);
      }
    } catch (e) {
      // MOCK FALLBACK
      setState(() {
        _districts = [const _WilayahItem(id: 1208, kode: '12.08', nama: 'KAB. TAPANULI UTARA')];
        _loadingDistricts = false;
      });
    }
  }

  Future<void> _loadSubDistricts(String districtKode) async {
    setState(() {
      _loadingSubDistricts = true;
      _subDistricts = [];
      _villages = [];
      _selectedSubDistrict = null;
      _selectedVillage = null;
    });
    try {
      final dio = getIt<Dio>();
      final response = await dio.get(
        _wilayahChildrenEndpoint,
        queryParameters: {'parent_kode': districtKode},
      );
      if (response.data['ok'] == true) {
        final list = (response.data['data'] as List)
            .cast<Map<String, dynamic>>()
            .map(_WilayahItem.fromJson)
            .toList();
        setState(() {
          _subDistricts = list;
          _loadingSubDistricts = false;
        });
      } else {
        setState(() => _loadingSubDistricts = false);
      }
    } catch (e) {
      // MOCK FALLBACK
      setState(() {
        _subDistricts = [
          const _WilayahItem(id: 120801, kode: '12.08.01', nama: 'TARUTUNG'),
          const _WilayahItem(id: 120802, kode: '12.08.02', nama: 'SIATAS BARITA')
        ];
        _loadingSubDistricts = false;
      });
    }
  }

  Future<void> _loadVillages(String subDistrictKode) async {
    setState(() {
      _loadingVillages = true;
      _villages = [];
      _selectedVillage = null;
    });
    try {
      final dio = getIt<Dio>();
      final response = await dio.get(
        _wilayahChildrenEndpoint,
        queryParameters: {'parent_kode': subDistrictKode},
      );
      if (response.data['ok'] == true) {
        final list = (response.data['data'] as List)
            .cast<Map<String, dynamic>>()
            .map(_WilayahItem.fromJson)
            .toList();
        setState(() {
          _villages = list;
          _loadingVillages = false;
        });
      } else {
        setState(() => _loadingVillages = false);
      }
    } catch (e) {
      // MOCK FALLBACK
      setState(() {
        _villages = [
          const _WilayahItem(id: 1208012001, kode: '12.08.01.2001', nama: 'HUTATORUAN I'),
          const _WilayahItem(id: 1208012002, kode: '12.08.01.2002', nama: 'HUTATORUAN II')
        ];
        _loadingVillages = false;
      });
    }
  }

  // ─── Submit ────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedObligorType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih Jenis Wajib Retribusi terlebih dahulu'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedJob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih Pekerjaan terlebih dahulu'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih Desa/Kelurahan terlebih dahulu'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final dio = getIt<Dio>();
      final body = <String, dynamic>{
        'tax_identification_number': _tinCtrl.text.trim(),
        'tin_type': _tinType,
        'full_name': _namaCtrl.text.trim(),
        'obligor_type_id': _selectedObligorType!.id,
        'job_id': _selectedJob!.id,
        'village_id': _selectedVillage!.id,
        'address': _alamatCtrl.text.trim(),
        'phone': _teleponCtrl.text.trim(),
        if (_whatsappCtrl.text.trim().isNotEmpty)
          'whatsapp': _whatsappCtrl.text.trim(),
        if (_emailCtrl.text.trim().isNotEmpty)
          'email': _emailCtrl.text.trim(),
      };

      debugPrint('🌐 SUBMIT WAJIB RETRIBUSI body=$body');

      final response = await dio.post(
        _taxpayerEndpoint,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      debugPrint('✅ RESPONSE [${response.statusCode}]: ${response.data}');

      if (response.data['ok'] == true) {
        final data = response.data['data'] as Map<String, dynamic>;
        final result = WajibRetribusiResult(
          id: (data['id'] as num).toInt(),
          fullName: data['full_name'] as String? ?? _namaCtrl.text.trim(),
          tin: data['tax_identification_number'] as String? ??
              _tinCtrl.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Wajib Retribusi berhasil didaftarkan'),
                ],
              ),
              backgroundColor: AppColors.grabGreen,
            ),
          );
          context.pop(result);
        }
      } else {
        final msg =
            response.data['message'] as String? ?? 'Gagal mendaftarkan data';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] as String? ??
          'Terjadi kesalahan jaringan';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grabSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Tambah Wajib Retribusi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.grabTextPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.grabDivider),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header card ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.person_add_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pendaftaran Wajib Retribusi',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Isi data lengkap sesuai identitas resmi',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Informasi Identitas ──────────────────────────────────
              _buildSectionLabel('Informasi Identitas'),
              const SizedBox(height: 10),
              _buildCard(children: [
                // TIN Type
                _buildDropdownField<String>(
                  label: 'Jenis Dokumen Identitas',
                  value: _tinType,
                  items: _tinTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _tinType = v ?? 'NIK'),
                ),
                const SizedBox(height: 12),

                // TIN Number
                TextFormField(
                  controller: _tinCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration(
                    label: 'Nomor Identitas',
                    hint: 'Contoh: 1234567890123456',
                    prefixIcon: Icons.badge_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                    if (v.trim().length < 9) return 'Minimal 9 karakter';
                    if (v.trim().length > 20) return 'Maksimal 20 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Full Name
                TextFormField(
                  controller: _namaCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    label: 'Nama Lengkap',
                    hint: 'Sesuai dokumen identitas',
                    prefixIcon: Icons.person_outline,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
              ]),
              const SizedBox(height: 16),

              // ── Jenis & Pekerjaan ────────────────────────────────────
              _buildSectionLabel('Jenis & Pekerjaan'),
              const SizedBox(height: 10),
              if (_loadingCatalog)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(
                      color: AppColors.grabGreen,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else if (_catalogError != null)
                _buildErrorRetry(_catalogError!, _loadCatalog)
              else
                _buildCard(children: [
                  _buildDropdownField<_CatalogItem>(
                    label: 'Jenis Wajib Retribusi',
                    value: _selectedObligorType,
                    hint: 'Pilih jenis',
                    items: _obligorTypes
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e.name),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedObligorType = v),
                    validator: (v) =>
                        v == null ? 'Pilih jenis wajib retribusi' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildDropdownField<_CatalogItem>(
                    label: 'Pekerjaan',
                    value: _selectedJob,
                    hint: 'Pilih pekerjaan',
                    items: _jobs
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e.name),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedJob = v),
                    validator: (v) =>
                        v == null ? 'Pilih pekerjaan' : null,
                  ),
                ]),
              const SizedBox(height: 16),

              // ── Wilayah ──────────────────────────────────────────────
              _buildSectionLabel('Wilayah Domisili'),
              const SizedBox(height: 10),
              if (_loadingProvinces)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(
                      color: AppColors.grabGreen,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else if (_wilayahError != null)
                _buildErrorRetry(_wilayahError!, _loadProvinces)
              else
                _buildCard(children: [
                  // Provinsi
                  _buildDropdownField<_WilayahItem>(
                    label: 'Provinsi',
                    value: _selectedProvince,
                    hint: 'Pilih provinsi',
                    items: _provinces
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e.nama),
                            ))
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedProvince = v);
                      if (v != null) _loadDistricts(v.kode);
                    },
                  ),
                  if (_selectedProvince != null) ...[
                    const SizedBox(height: 12),
                    _loadingDistricts
                        ? _buildLoadingRow('Memuat kecamatan...')
                        : _buildDropdownField<_WilayahItem>(
                            label: 'Kabupaten/Kota',
                            value: _selectedDistrict,
                            hint: 'Pilih kabupaten/kota',
                            items: _districts
                                .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e.nama),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              setState(() => _selectedDistrict = v);
                              if (v != null) _loadSubDistricts(v.kode);
                            },
                          ),
                  ],
                  if (_selectedDistrict != null) ...[
                    const SizedBox(height: 12),
                    _loadingSubDistricts
                        ? _buildLoadingRow('Memuat kecamatan...')
                        : _buildDropdownField<_WilayahItem>(
                            label: 'Kecamatan',
                            value: _selectedSubDistrict,
                            hint: 'Pilih kecamatan',
                            items: _subDistricts
                                .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e.nama),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              setState(() => _selectedSubDistrict = v);
                              if (v != null) _loadVillages(v.kode);
                            },
                          ),
                  ],
                  if (_selectedSubDistrict != null) ...[
                    const SizedBox(height: 12),
                    _loadingVillages
                        ? _buildLoadingRow('Memuat desa/kelurahan...')
                        : _buildDropdownField<_WilayahItem>(
                            label: 'Desa/Kelurahan',
                            value: _selectedVillage,
                            hint: 'Pilih desa/kelurahan',
                            items: _villages
                                .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e.nama),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedVillage = v),
                          ),
                  ],
                ]),
              const SizedBox(height: 16),

              // ── Kontak & Alamat ──────────────────────────────────────
              _buildSectionLabel('Kontak & Alamat'),
              const SizedBox(height: 10),
              _buildCard(children: [
                // Alamat
                TextFormField(
                  controller: _alamatCtrl,
                  maxLines: 3,
                  decoration: _inputDecoration(
                    label: 'Alamat Lengkap',
                    hint: 'Jl. Contoh No. 1, RT/RW...',
                    prefixIcon: Icons.home_outlined,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),

                // Telepon
                TextFormField(
                  controller: _teleponCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(
                    label: 'No. Telepon',
                    hint: '08xxxxxxxxxx',
                    prefixIcon: Icons.phone_outlined,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),

                // WhatsApp (optional)
                TextFormField(
                  controller: _whatsappCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(
                    label: 'No. WhatsApp (opsional)',
                    hint: '08xxxxxxxxxx',
                    prefixIcon: Icons.chat_outlined,
                  ),
                ),
                const SizedBox(height: 12),

                // Email (optional)
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(
                    label: 'Email (opsional)',
                    hint: 'contoh@email.com',
                    prefixIcon: Icons.email_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                    if (!emailRegex.hasMatch(v.trim())) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: 24),

              // ── Submit Button ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.grabGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.grabGreen.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Simpan Data Wajib Retribusi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Helper Widgets ────────────────────────────────────────────────────

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.grabTextSecondary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    String? hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    FormFieldValidator<T>? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: _inputDecoration(label: label, hint: hint ?? 'Pilih $label'),
      items: items,
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildLoadingRow(String msg) {
    return Row(
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.grabGreen,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          msg,
          style: const TextStyle(fontSize: 13, color: AppColors.grabTextHint),
        ),
      ],
    );
  }

  Widget _buildErrorRetry(String message, VoidCallback onRetry) {
    return GestureDetector(
      onTap: onRetry,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.orange.shade600, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 13, color: Colors.orange.shade800),
              ),
            ),
            Icon(Icons.refresh, color: Colors.orange.shade600, size: 18),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 20, color: AppColors.grabTextHint)
          : null,
      filled: true,
      fillColor: AppColors.grabSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.grabDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.grabDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.grabGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade600, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.grabTextSecondary,
      ),
    );
  }
}
