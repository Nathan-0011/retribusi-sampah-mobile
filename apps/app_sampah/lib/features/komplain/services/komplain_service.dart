/// KOMPLAIN SERVICE - Mock service untuk komplain (sebelum backend siap)
///
/// Repository pattern untuk handle komplain operations
/// Nanti tinggal ganti dengan HTTP calls ke backend

import 'dart:io';

import '../data/komplain_model.dart';

abstract class KomplainService {
  /// Fetch list komplain dengan filter
  Future<KomplainListResponse> getKomplainList({
    required int page,
    required int pageSize,
    KomplainStatus? status,
    String? search,
  });

  /// Fetch detail komplain
  Future<Komplain> getKomplainDetail(String komplainId);

  /// Submit tindakan/komentar petugas
  Future<void> submitTindakan(TindakanRequest request);

  /// Upload foto bukti
  Future<void> uploadFotoBukti({
    required String komplainId,
    required List<File> files,
  });

  /// Mark komplain as selesai
  Future<void> markAsSelesai(String komplainId);
}

/// Mock implementation - untuk development
class MockKomplainService implements KomplainService {
  // Dummy data
  static final _mockKomplain = <Komplain>[
    Komplain(
      id: '1',
      nomorKomplain: 'KMP-2026-0001',
      namaPelapor: 'Budi Santoso',
      alamat: 'Jl. Merdeka No. 45, Medan',
      tanggalKomplain: DateTime.now().subtract(const Duration(days: 3)),
      subjek: 'Sampah tidak terangkut sesuai jadwal',
      deskripsi:
          'Sampah di depan rumah tidak terangkut sudah 3 hari. Seharusnya diambil setiap Selasa pagi, tapi tidak ada tanda-tanda petugas datang. Mohon tindakan segera.',
      status: KomplainStatus.baru,
      fotoLampiran: const [
        'https://via.placeholder.com/400x300?text=Sampah+1',
        'https://via.placeholder.com/400x300?text=Sampah+2',
      ],
    ),
    Komplain(
      id: '2',
      nomorKomplain: 'KMP-2026-0002',
      namaPelapor: 'Siti Nurhaliza',
      alamat: 'Jl. Ahmad Yani No. 12, Medan',
      tanggalKomplain: DateTime.now().subtract(const Duration(days: 1)),
      subjek: 'Kontainer sampah penuh dan mencium bau tidak sedap',
      deskripsi:
          'Kontainer sampah di belakang rumah sudah penuh dalam 2 hari. Bau sangat menyengat dan menarik tikus. Tolong perbesar frekuensi pengambilan.',
      status: KomplainStatus.diproses,
      fotoLampiran: const [
        'https://via.placeholder.com/400x300?text=Kontainer+Penuh',
      ],
      tglDiproses: DateTime.now().subtract(const Duration(hours: 2)),
      komentar: 'Petugas telah diberitahu untuk prioritas lokasi ini',
    ),
    Komplain(
      id: '3',
      nomorKomplain: 'KMP-2026-0003',
      namaPelapor: 'Hendra Wijaya',
      alamat: 'Jl. Sutrisno No. 78, Medan',
      tanggalKomplain: DateTime.now().subtract(const Duration(days: 5)),
      subjek: 'Sampah tercurah saat pengangkutan',
      deskripsi:
          'Saat sampah diangkut kemarin, banyak sampah yang tercurah di jalan depan rumah. Tidak ada petugas yang membersihkan. Jalan jadi kotor.',
      status: KomplainStatus.selesai,
      fotoLampiran: const [
        'https://via.placeholder.com/400x300?text=Sampah+Tercurah',
      ],
      komentar:
          'Area telah dibersihkan dan ditingkatkan SOP pengangkutan untuk mencegah tumpahan',
      fotoBukti: const [
        'https://via.placeholder.com/400x300?text=Bukti+Pembersihan+1',
        'https://via.placeholder.com/400x300?text=Bukti+Pembersihan+2',
      ],
      tglDiproses: DateTime.now().subtract(const Duration(days: 4)),
      tglSelesai: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Komplain(
      id: '4',
      nomorKomplain: 'KMP-2026-0004',
      namaPelapor: 'Dewi Lestari',
      alamat: 'Jl. Gajah Mada No. 23, Medan',
      tanggalKomplain: DateTime.now().subtract(const Duration(hours: 12)),
      subjek: 'Petugas tidak professional',
      deskripsi:
          'Petugas sampah berbicara kasar kepada saya saat mengambil sampah. Sangat tidak mengenakkan. Mohon teguran untuk petugas tersebut.',
      status: KomplainStatus.baru,
      fotoLampiran: const [],
    ),
  ];

  @override
  Future<KomplainListResponse> getKomplainList({
    required int page,
    required int pageSize,
    KomplainStatus? status,
    String? search,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    var filteredData = List<Komplain>.from(_mockKomplain);

    // Filter by status
    if (status != null) {
      filteredData = filteredData.where((k) => k.status == status).toList();
    }

    // Filter by search
    if (search != null && search.isNotEmpty) {
      final searchLower = search.toLowerCase();
      filteredData = filteredData
          .where((k) =>
              k.namaPelapor.toLowerCase().contains(searchLower) ||
              k.alamat.toLowerCase().contains(searchLower) ||
              k.nomorKomplain.toLowerCase().contains(searchLower) ||
              k.subjek.toLowerCase().contains(searchLower))
          .toList();
    }

    // Pagination
    final startIndex = (page - 1) * pageSize;
    final endIndex = (startIndex + pageSize).clamp(0, filteredData.length);
    final paginatedData = filteredData.sublist(
      startIndex,
      endIndex > startIndex ? endIndex : startIndex,
    );

    return KomplainListResponse(
      data: paginatedData,
      total: filteredData.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<Komplain> getKomplainDetail(String komplainId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 400));

    final komplain = _mockKomplain.firstWhere(
      (k) => k.id == komplainId,
      orElse: () => throw Exception('Komplain tidak ditemukan'),
    );

    return komplain;
  }

  @override
  Future<void> submitTindakan(TindakanRequest request) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));

    // Validate
    if (request.komentar.isEmpty) {
      throw Exception('Komentar tidak boleh kosong');
    }

    if (request.penjelasanTindakan.isEmpty) {
      throw Exception('Penjelasan tindakan harus diisi');
    }

    // TODO: Send to backend
    print('Tindakan submitted: $request');
  }

  @override
  Future<void> uploadFotoBukti({
    required String komplainId,
    required List<File> files,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Validasi dihapus karena file sekarang opsional
    // if (files.isEmpty) {
    //   throw Exception('Minimal 1 foto bukti harus diunggah');
    // }

    // TODO: Upload ke backend
    print('Uploading ${files.length} files untuk komplain $komplainId');
  }

  @override
  Future<void> markAsSelesai(String komplainId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // TODO: Update status di backend
    print('Komplain $komplainId marked as selesai');
  }
}
