import 'dart:async';
import 'i_tagihan_repository.dart';
import 'tagihan_model.dart';

/// Mock Tagihan Repository untuk development
/// Menyediakan dummy data tanpa perlu backend
class MockTagihanRepository implements ITagihanRepository {
  static final List<Tagihan> _dummyData = [
    Tagihan(
      id: 1,
      billNo: 'BL-2024-001',
      subscriptionId: 101,
      namaPelanggan: 'PT Maju Jaya',
      taxpayerNik: '1202010100010001',
      alamat: 'Jl. Industri No. 10, Jakarta',
      jumlah: 500000,
      period: '2024-05',
      status: TagihanStatus.unpaid,
      tanggalDibuat: '2024-05-01',
    ),
    Tagihan(
      id: 2,
      billNo: 'BL-2024-002',
      subscriptionId: 102,
      namaPelanggan: 'CV Sukses Bersama',
      taxpayerNik: '1202010100010002',
      alamat: 'Jl. Perdagangan No. 5, Bandung',
      jumlah: 350000,
      period: '2024-05',
      status: TagihanStatus.paid,
      tanggalDibuat: '2024-05-02',
    ),
    Tagihan(
      id: 3,
      billNo: 'BL-2024-003',
      subscriptionId: 103,
      namaPelanggan: 'Toko Elektronik Abadi',
      taxpayerNik: '1202010100010003',
      alamat: 'Jl. Kebon Sirih No. 25, Jakarta',
      jumlah: 750000,
      period: '2024-05',
      status: TagihanStatus.unpaid,
      tanggalDibuat: '2024-05-03',
    ),
    Tagihan(
      id: 4,
      billNo: 'BL-2024-004',
      subscriptionId: 104,
      namaPelanggan: 'Restoran Nusantara',
      taxpayerNik: '1202010100010004',
      alamat: 'Jl. Gatot Subroto No. 8, Surabaya',
      jumlah: 450000,
      period: '2024-05',
      status: TagihanStatus.voided,
      tanggalDibuat: '2024-05-04',
    ),
    Tagihan(
      id: 5,
      billNo: 'BL-2024-005',
      subscriptionId: 105,
      namaPelanggan: 'Bengkel Mobil Sentosa',
      taxpayerNik: '1202010100010005',
      alamat: 'Jl. Ahmad Yani No. 12, Medan',
      jumlah: 600000,
      period: '2024-05',
      status: TagihanStatus.unpaid,
      tanggalDibuat: '2024-05-05',
    ),
  ];

  @override
  Future<TagihanListResponse> getTagihanList({
    int page = 1,
    int perPage = 25,
    String? status,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Filter by status
    List<Tagihan> filtered = _dummyData;
    if (status != null && status.isNotEmpty) {
      filtered = _dummyData
          .where((t) => t.status.name.toUpperCase() == status.toUpperCase())
          .toList();
    }

    // Pagination
    final startIdx = (page - 1) * perPage;
    final endIdx = startIdx + perPage;
    final paginated = filtered.sublist(
      startIdx,
      endIdx > filtered.length ? filtered.length : endIdx,
    );

    print(
      '🟡 [MockTagihanRepository] Returning ${paginated.length} dummy tagihan '
      '(page: $page, status: ${status ?? "all"})',
    );

    return TagihanListResponse(
      data: paginated,
      total: filtered.length,
      page: page,
      perPage: perPage,
    );
  }

  @override
  Future<Tagihan> getTagihanDetail(int id) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      return _dummyData.firstWhere((t) => t.id == id);
    } catch (e) {
      throw Exception('Tagihan dengan ID $id tidak ditemukan');
    }
  }

  @override
  Future<String?> getTaxpayerName(int taxpayerId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 'Nama Mock Pelanggan';
  }

  @override
  Future<String?> getTaxpayerNik(int taxpayerId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return '120201010001000$taxpayerId';
  }
}
