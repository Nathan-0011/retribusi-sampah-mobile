/// LANGGANAN TAMBAH PAGE - Form pendaftaran langganan baru oleh Petugas Retribusi Sampah
/// Updated: NIK lookup + cascade wilayah (Provinsi -> Kab/Kota -> Kecamatan -> Desa/Kel)

import 'package:core_ui/core_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/injection/injection.dart';
import '../../../core/constants/app_routes.dart';
import '../cubit/langganan_cubit.dart';
import '../data/langganan_repository.dart';
import 'wajib_retribusi_tambah_page.dart';

// ─── Zona Tarif ────────────────────────────────────────────────────────────
class _ZonaTarifOption {
  const _ZonaTarifOption({
    required this.id,
    required this.code,
    required this.name,
    required this.tariffAmount,
  });

  factory _ZonaTarifOption.fromJson(Map<String, dynamic> json) =>
      _ZonaTarifOption(
        id: (json['id'] as num).toInt(),
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
        tariffAmount: ((json['tariff_amount'] ?? 0) as num).toDouble(),
      );

  final int id;
  final String code;
  final String name;
  final double tariffAmount;

  @override
  bool operator ==(Object other) =>
      other is _ZonaTarifOption && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

// ─── Wilayah Item ──────────────────────────────────────────────────────────
class _WilayahItem {
  const _WilayahItem({
    required this.id,
    required this.kode,
    required this.nama,
  });

  factory _WilayahItem.fromJson(Map<String, dynamic> json) => _WilayahItem(
        id: (json['id'] as num?)?.toInt() ?? 0,
        kode: (json['kode'] ?? json['code'] ?? '') as String,
        nama: (json['nama'] ?? json['name'] ?? '') as String,
      );

  final int id;
  final String kode;
  final String nama;

  @override
  bool operator ==(Object other) =>
      other is _WilayahItem && other.kode == kode;

  @override
  int get hashCode => kode.hashCode;
}

// ─── Taxpayer Result ───────────────────────────────────────────────────────
class _TaxpayerResult {
  const _TaxpayerResult({
    required this.id,
    required this.fullName,
    required this.tin,
    this.address,
    this.villageId,
  });

  final int id;
  final String fullName;
  final String tin;
  final String? address;
  final int? villageId;
}

// ─── Page ──────────────────────────────────────────────────────────────────
class LanggananTambahPage extends StatefulWidget {
  const LanggananTambahPage({super.key});

  @override
  State<LanggananTambahPage> createState() => _LanggananTambahPageState();
}

class _LanggananTambahPageState extends State<LanggananTambahPage> {
  final _formKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  // Zona Tarif
  List<_ZonaTarifOption> _zonaList = [];
  _ZonaTarifOption? _selectedZona;
  bool _loadingZona = true;
  String? _zonaError;

  // NIK Lookup
  bool _lookingUpNik = false;
  _TaxpayerResult? _foundTaxpayer;
  String? _nikLookupError;
  String _lastSearchedNik = '';

  // Alamat pengangkutan
  bool _sameAsWajibAddress = false;
  bool _autoFillingWilayah = false;

  // Cascade Wilayah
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

  static const String _zonaTarifEndpoint =
      '/garbage-collection/api/v1/mobile/garbage/tariff-zones';
  static const String _taxpayerEndpoint = '/tax-payers/api/v1/taxpayers';
  static const String _wilayahChildrenEndpoint =
      '/setup-config/api/v1/wilayah/children';
  static const String _wilayahCascadeEndpoint =
      '/setup-config/api/v1/wilayah/cascade';

  @override
  void initState() {
    super.initState();
    _loadZonaTarif();
    _loadProvinces();
  }

  @override
  void dispose() {
    _nikCtrl.dispose();
    _alamatCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  // ─── Data Loading ──────────────────────────────────────────────────────

  Future<void> _loadZonaTarif() async {
    setState(() {
      _loadingZona = true;
      _zonaError = null;
    });
    try {
      final dio = getIt<Dio>();
      final response = await dio.get(
        _zonaTarifEndpoint,
        queryParameters: {'page': 1, 'per_page': 50},
      );
      if (response.data['ok'] == true) {
        final list = (response.data['data'] as List)
            .cast<Map<String, dynamic>>()
            .map(_ZonaTarifOption.fromJson)
            .toList();
        setState(() {
          _zonaList = list;
          _loadingZona = false;
        });
      } else {
        setState(() {
          _zonaError = 'Gagal memuat zona tarif';
          _loadingZona = false;
        });
      }
    } catch (e) {
      setState(() {
        _zonaError = 'Gagal memuat zona tarif. Ketuk untuk mencoba lagi.';
        _loadingZona = false;
      });
    }
  }

  /// Auto-fills all wilayah dropdowns by calling the cascade API with desa_id.
  /// The cascade endpoint supports pre-selection via query params.
  Future<void> _autoFillWilayahFromVillageId(int villageId) async {
    if (!mounted) return;
    setState(() => _autoFillingWilayah = true);
    try {
      final dio = getIt<Dio>();

      // Step 1: look up the village by its DB id to get its hierarchical kode
      final villageRes = await dio.get(
        '/setup-config/api/v1/wilayah/$villageId',
      );
      if (!mounted) return;

      final vData = villageRes.data['data'] as Map<String, dynamic>?;
      final villageKode =
          (vData?['kode'] ?? vData?['code']) as String?;

      if (villageKode == null || !villageKode.contains('.')) {
        setState(() => _autoFillingWilayah = false);
        return;
      }

      // Kode format: "12.02.01.1001"
      // Split on '.' but only the first 3 segments for parent kodes
      final dotParts = villageKode.split('.');
      if (dotParts.length < 3) {
        setState(() => _autoFillingWilayah = false);
        return;
      }

      final provKode = dotParts[0]; // "12"
      final kabKode = '${dotParts[0]}.${dotParts[1]}'; // "12.02"
      final kecKode =
          '${dotParts[0]}.${dotParts[1]}.${dotParts[2]}'; // "12.02.01"

      // Step 2: load districts, sub-districts, and villages in parallel
      final results = await Future.wait([
        dio.get(_wilayahChildrenEndpoint,
            queryParameters: {'parent_kode': provKode}),
        dio.get(_wilayahChildrenEndpoint,
            queryParameters: {'parent_kode': kabKode}),
        dio.get(_wilayahChildrenEndpoint,
            queryParameters: {'parent_kode': kecKode}),
      ]);
      if (!mounted) return;

      final districts = (results[0].data['data'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(_WilayahItem.fromJson)
          .toList();
      final subDistricts = (results[1].data['data'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(_WilayahItem.fromJson)
          .toList();
      final villages = (results[2].data['data'] as List? ?? [])
          .cast<Map<String, dynamic>>()
          .map(_WilayahItem.fromJson)
          .toList();

      final selProvince =
          _provinces.where((e) => e.kode == provKode).firstOrNull;
      final selDistrict =
          districts.where((e) => e.kode == kabKode).firstOrNull;
      final selSubDistrict =
          subDistricts.where((e) => e.kode == kecKode).firstOrNull;
      final selVillage =
          villages.where((e) => e.id == villageId).firstOrNull;

      setState(() {
        _districts = districts;
        _subDistricts = subDistricts;
        _villages = villages;
        _selectedProvince = selProvince;
        _selectedDistrict = selDistrict;
        _selectedSubDistrict = selSubDistrict;
        _selectedVillage = selVillage;
        _autoFillingWilayah = false;
      });
    } catch (_) {
      if (mounted) setState(() => _autoFillingWilayah = false);
    }
  }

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

  // ─── NIK Lookup ────────────────────────────────────────────────────────

  Future<void> _lookupNik() async {
    final nik = _nikCtrl.text.trim();
    if (nik.isEmpty) return;
    if (nik == _lastSearchedNik && _foundTaxpayer != null) return;

    setState(() {
      _lookingUpNik = true;
      _nikLookupError = null;
      _foundTaxpayer = null;
    });

    try {
      final dio = getIt<Dio>();
      final response = await dio.get(
        _taxpayerEndpoint,
        queryParameters: {'search': nik, 'per_page': 5},
      );
      _lastSearchedNik = nik;

      if (response.data['ok'] == true) {
        final dataList = response.data['data'] as List? ?? [];
        // Prioritize exact NIK match
        final exactMatch = dataList
            .cast<Map<String, dynamic>>()
            .where((e) =>
                (e['tax_identification_number'] as String? ?? '') == nik)
            .toList();
        final matched = exactMatch.isNotEmpty
            ? exactMatch.first
            : (dataList.isNotEmpty
                ? dataList.first as Map<String, dynamic>
                : null);

        if (matched != null) {
          setState(() {
            _foundTaxpayer = _TaxpayerResult(
              id: (matched['id'] as num).toInt(),
              fullName: matched['full_name'] as String? ?? '-',
              tin: matched['tax_identification_number'] as String? ?? nik,
              address: matched['address'] as String?,
              villageId: (matched['village_id'] as num?)?.toInt(),
            );
            _lookingUpNik = false;
            _nikLookupError = null;
            // Reset same-address when taxpayer changes
            _sameAsWajibAddress = false;
          });
        } else {
          setState(() {
            _nikLookupError =
                'NIK tidak ditemukan. Wajib Retribusi belum terdaftar.';
            _lookingUpNik = false;
          });
        }
      } else {
        setState(() {
          _nikLookupError = 'Gagal mencari data. Coba lagi.';
          _lookingUpNik = false;
        });
      }
    } catch (e) {
      setState(() {
        _nikLookupError = 'Gagal menghubungi server. Coba lagi.';
        _lookingUpNik = false;
      });
    }
  }

  // ─── Submit ────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final cubit = context.read<LanggananCubit>();
      final catatanText = _catatanCtrl.text.trim();
      final villageId = _selectedVillage?.kode;

      await cubit.createLangganan(
        taxpayerId: _foundTaxpayer!.id,
        address: _alamatCtrl.text.trim(),
        tariffCode: _selectedZona!.code,
        notes: catatanText.isNotEmpty ? catatanText : null,
        villageId: villageId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: 8),
                Text('Langganan berhasil didaftarkan'),
              ],
            ),
            backgroundColor: AppColors.grabGreen,
          ),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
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
    final currencyFmt =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return BlocProvider(
      create: (_) => LanggananCubit(
        repository: LanggananRepository(dio: getIt()),
      ),
      child: Builder(builder: (ctx) {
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
              'Tambah Langganan',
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
                  // ── Header card ─────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.grabGreen, Color(0xFF00913F)],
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
                            Icons.person_add_alt_1_rounded,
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
                                'Pendaftaran Langganan Baru',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Isi data wajib retribusi dengan lengkap dan benar',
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
                  const SizedBox(height: 20),

                  // ── Section 1: Data Wajib Retribusi ──────────────────
                  _buildSectionCard(
                    title: 'Data Wajib Retribusi',
                    children: [
                      _buildLabel('NIK Wajib Retribusi'),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nikCtrl,
                              decoration: _inputDecoration(
                                hint: 'Masukkan 16 digit NIK',
                                suffixIcon: _nikCtrl.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear,
                                            size: 18),
                                        onPressed: () {
                                          _nikCtrl.clear();
                                          setState(() {
                                            _foundTaxpayer = null;
                                            _nikLookupError = null;
                                            _lastSearchedNik = '';
                                            if (_sameAsWajibAddress) {
                                              _sameAsWajibAddress = false;
                                              _alamatCtrl.clear();
                                            }
                                          });
                                        },
                                      )
                                    : null,
                              ),
                              keyboardType: TextInputType.number,
                              maxLength: 16,
                              onChanged: (_) {
                                if (_foundTaxpayer != null ||
                                    _nikLookupError != null) {
                                  setState(() {
                                    _foundTaxpayer = null;
                                    _nikLookupError = null;
                                    if (_sameAsWajibAddress) {
                                      _sameAsWajibAddress = false;
                                      _alamatCtrl.clear();
                                    }
                                  });
                                }
                              },
                              onFieldSubmitted: (_) => _lookupNik(),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'NIK Wajib Retribusi wajib diisi';
                                }
                                if (_foundTaxpayer == null) {
                                  return 'Cari NIK terlebih dahulu';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed:
                                    _lookingUpNik ? null : _lookupNik,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.grabGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                  disabledBackgroundColor:
                                      AppColors.grabGreen.withOpacity(0.5),
                                ),
                                child: _lookingUpNik
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Cari',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Found taxpayer card
                      if (_foundTaxpayer != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.grabGreen.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color:
                                    AppColors.grabGreen.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.grabGreen
                                      .withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: AppColors.grabGreen,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _foundTaxpayer!.fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppColors.grabTextPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'NIK: ${_foundTaxpayer!.tin}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.grabTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.grabGreen,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ],

                      // NIK not found card
                      if (_nikLookupError != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: Colors.orange.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded,
                                      color: Colors.orange.shade600,
                                      size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _nikLookupError!,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.orange.shade800,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Wajib Retribusi dengan NIK tersebut belum terdaftar '
                                'dalam sistem.',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange.shade700),
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () async {
                                  final result = await context.push<WajibRetribusiResult>(
                                    AppRoutes.wajibRetribusiTambah,
                                    extra: _nikCtrl.text.trim(),
                                  );
                                  if (result != null && mounted) {
                                    setState(() {
                                      _nikCtrl.text = result.tin;
                                      _foundTaxpayer = _TaxpayerResult(
                                        id: result.id,
                                        fullName: result.fullName,
                                        tin: result.tin,
                                      );
                                      _nikLookupError = null;
                                      _lastSearchedNik = result.tin;
                                    });
                                  }
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.person_add_outlined,
                                        color: Colors.blue.shade600, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Daftarkan Wajib Retribusi Baru',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.blue.shade600,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                        decorationColor: Colors.blue.shade600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.arrow_forward_ios_rounded,
                                        color: Colors.blue.shade600, size: 12),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Section 2: Alamat Pengangkutan ───────────────────
                  _buildSectionCard(
                    title: 'Alamat Pengangkutan',
                    children: [
                      // Checkbox: sama dengan alamat wajib retribusi
                      Material(
                        color: _sameAsWajibAddress
                            ? AppColors.grabGreen.withOpacity(0.07)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: CheckboxListTile(
                          value: _sameAsWajibAddress,
                          onChanged: _foundTaxpayer == null
                              ? null
                              : (val) {
                                  setState(() {
                                    _sameAsWajibAddress = val ?? false;
                                    if (_sameAsWajibAddress) {
                                      _alamatCtrl.text =
                                          _foundTaxpayer?.address ?? '';
                                    } else {
                                      _alamatCtrl.clear();
                                      // Reset wilayah selections
                                      _selectedProvince = null;
                                      _selectedDistrict = null;
                                      _selectedSubDistrict = null;
                                      _selectedVillage = null;
                                      _districts = [];
                                      _subDistricts = [];
                                      _villages = [];
                                    }
                                  });
                                  if ((val ?? false) &&
                                      _foundTaxpayer?.villageId != null) {
                                    _autoFillWilayahFromVillageId(
                                        _foundTaxpayer!.villageId!);
                                  }
                                },
                          title: const Text(
                            'Sama dengan alamat Wajib Retribusi',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.grabTextPrimary,
                            ),
                          ),
                          subtitle: _foundTaxpayer == null
                              ? const Text(
                                  'Cari NIK Wajib Retribusi terlebih dahulu',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.grabTextHint),
                                )
                              : _foundTaxpayer!.address != null
                                  ? Text(
                                      _foundTaxpayer!.address!,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.grabTextSecondary),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : const Text(
                                      'Alamat tidak tersedia',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.grabTextHint),
                                    ),
                          activeColor: AppColors.grabGreen,
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          dense: true,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildLabel('Alamat Lengkap'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _alamatCtrl,
                        readOnly: _sameAsWajibAddress,
                        decoration: _inputDecoration(
                          hint:
                              'Contoh: Jl. Sisingamangaraja No. 45, Tarutung',
                        ).copyWith(
                          filled: true,
                          fillColor: _sameAsWajibAddress
                              ? AppColors.grabDivider.withOpacity(0.5)
                              : AppColors.grabSurface,
                        ),
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Alamat wajib diisi'
                                : null,
                      ),
                      const SizedBox(height: 16),

                      // Auto-filling indicator or Provinsi
                      if (_autoFillingWilayah) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.grabGreen.withOpacity(0.07),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.grabGreen.withOpacity(0.3)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.grabGreen,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Memuat wilayah wajib retribusi…',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.grabTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[

                      // Provinsi
                      _buildLabel('Provinsi'),
                      const SizedBox(height: 6),
                      if (_loadingProvinces)
                        _buildLoadingWidget()
                      else if (_wilayahError != null && _provinces.isEmpty)
                        _buildWilayahError(
                            _wilayahError!, _loadProvinces)
                      else
                        _buildWilayahDropdown<_WilayahItem>(
                          hint: 'Pilih Provinsi',
                          items: _provinces,
                          value: _selectedProvince,
                          itemLabel: (e) => e.nama,
                          onChanged: (v) {
                            setState(() {
                              _selectedProvince = v;
                              _selectedDistrict = null;
                              _selectedSubDistrict = null;
                              _selectedVillage = null;
                              _districts = [];
                              _subDistricts = [];
                              _villages = [];
                            });
                            if (v != null) _loadDistricts(v.kode);
                          },
                        ),
                      const SizedBox(height: 12),

                      // Kabupaten/Kota
                      _buildLabel('Kabupaten / Kota'),
                      const SizedBox(height: 6),
                      if (_selectedProvince == null)
                        _buildDisabledDropdown(
                            'Pilih provinsi terlebih dahulu')
                      else if (_loadingDistricts)
                        _buildLoadingWidget()
                      else
                        _buildWilayahDropdown<_WilayahItem>(
                          hint: 'Pilih Kabupaten/Kota',
                          items: _districts,
                          value: _selectedDistrict,
                          itemLabel: (e) => e.nama,
                          onChanged: (v) {
                            setState(() {
                              _selectedDistrict = v;
                              _selectedSubDistrict = null;
                              _selectedVillage = null;
                              _subDistricts = [];
                              _villages = [];
                            });
                            if (v != null) _loadSubDistricts(v.kode);
                          },
                        ),
                      const SizedBox(height: 12),

                      // Kecamatan
                      _buildLabel('Kecamatan'),
                      const SizedBox(height: 6),
                      if (_selectedDistrict == null)
                        _buildDisabledDropdown(
                            'Pilih kabupaten/kota terlebih dahulu')
                      else if (_loadingSubDistricts)
                        _buildLoadingWidget()
                      else
                        _buildWilayahDropdown<_WilayahItem>(
                          hint: 'Pilih Kecamatan',
                          items: _subDistricts,
                          value: _selectedSubDistrict,
                          itemLabel: (e) => e.nama,
                          onChanged: (v) {
                            setState(() {
                              _selectedSubDistrict = v;
                              _selectedVillage = null;
                              _villages = [];
                            });
                            if (v != null) _loadVillages(v.kode);
                          },
                        ),
                      const SizedBox(height: 12),

                      // Desa/Kelurahan
                      _buildLabel('Desa / Kelurahan'),
                      const SizedBox(height: 6),
                      if (_selectedSubDistrict == null)
                        _buildDisabledDropdown(
                            'Pilih kecamatan terlebih dahulu')
                      else if (_loadingVillages)
                        _buildLoadingWidget()
                      else
                        _buildWilayahDropdown<_WilayahItem>(
                          hint: 'Pilih Desa/Kelurahan',
                          items: _villages,
                          value: _selectedVillage,
                          itemLabel: (e) => e.nama,
                          onChanged: (v) =>
                              setState(() => _selectedVillage = v),
                        ),

                      if (_selectedVillage != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 14,
                                color: AppColors.grabTextSecondary),
                            const SizedBox(width: 4),
                            Text(
                              'Kode wilayah: ${_selectedVillage!.kode}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.grabTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],

                      ], // end else (_autoFillingWilayah)
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ── Section 3: Tarif & Catatan ────────────────────────
                  _buildSectionCard(
                    title: 'Tarif & Catatan',
                    children: [
                      _buildLabel('Zona Tarif'),
                      const SizedBox(height: 6),
                      if (_loadingZona)
                        _buildLoadingWidget()
                      else if (_zonaError != null)
                        GestureDetector(
                          onTap: _loadZonaTarif,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline,
                                    color: Colors.red.shade400, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _zonaError!,
                                    style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontSize: 13),
                                  ),
                                ),
                                Icon(Icons.refresh,
                                    color: Colors.red.shade400, size: 18),
                              ],
                            ),
                          ),
                        )
                      else
                        DropdownButtonFormField<_ZonaTarifOption>(
                          value: _selectedZona,
                          decoration:
                              _inputDecoration(hint: 'Pilih zona tarif'),
                          isExpanded: true,
                          items: _zonaList.map((zona) {
                            return DropdownMenuItem<_ZonaTarifOption>(
                              value: zona,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.grabGreen
                                          .withOpacity(0.12),
                                      borderRadius:
                                          BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      zona.code,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.grabGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      zona.name,
                                      style:
                                          const TextStyle(fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    currencyFmt.format(zona.tariffAmount),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color:
                                            AppColors.grabTextSecondary),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (v) =>
                              setState(() => _selectedZona = v),
                          validator: (_) => _selectedZona == null
                              ? 'Pilih zona tarif'
                              : null,
                        ),
                      const SizedBox(height: 16),

                      _buildLabel('Catatan (Opsional)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _catatanCtrl,
                        decoration: _inputDecoration(
                            hint: 'Catatan tambahan jika diperlukan'),
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),

                  // Tariff preview
                  if (_selectedZona != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.grabGreen.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.grabGreen.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.payments_outlined,
                              color: AppColors.grabGreen, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tarif Retribusi per Bulan',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.grabTextSecondary),
                                ),
                                Text(
                                  currencyFmt
                                      .format(_selectedZona!.tariffAmount),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.grabGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.grabGreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _selectedZona!.code,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.grabGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        disabledBackgroundColor:
                            AppColors.grabGreen.withOpacity(0.5),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Daftarkan Langganan',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────────────

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grabDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.grabTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String label) => Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.grabTextPrimary,
        ),
      );

  Widget _buildLoadingWidget() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: CircularProgressIndicator(
              color: AppColors.grabGreen, strokeWidth: 2),
        ),
      );

  Widget _buildDisabledDropdown(String hint) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.grabSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.grabDivider),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hint,
                style: const TextStyle(
                    color: AppColors.grabTextHint, fontSize: 14),
              ),
            ),
            const Icon(Icons.expand_more,
                color: AppColors.grabTextHint, size: 20),
          ],
        ),
      );

  Widget _buildWilayahError(String msg, VoidCallback onRetry) =>
      GestureDetector(
        onTap: onRetry,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline,
                  color: Colors.red.shade400, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(msg,
                    style: TextStyle(
                        color: Colors.red.shade700, fontSize: 13)),
              ),
              Icon(Icons.refresh, color: Colors.red.shade400, size: 18),
            ],
          ),
        ),
      );

  Widget _buildWilayahDropdown<T>({
    required String hint,
    required List<T> items,
    required T? value,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: _inputDecoration(hint: hint),
      isExpanded: true,
      items: items
          .map((item) => DropdownMenuItem<T>(
                value: item,
                child: Text(
                  itemLabel(item),
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? suffixIcon,
  }) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: AppColors.grabTextHint, fontSize: 14),
        filled: true,
        fillColor: AppColors.grabSurface,
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.grabDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.grabDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: AppColors.grabGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Colors.red, width: 1.5),
        ),
      );
}
