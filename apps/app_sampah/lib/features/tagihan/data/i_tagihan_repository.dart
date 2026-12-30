import 'tagihan_model.dart';

/// Interface untuk Tagihan Repository
/// Memungkinkan switching antara real API dan mock data tanpa mengubah UI layer
abstract class ITagihanRepository {
  /// Fetch list tagihan dengan pagination dan filter status
  Future<TagihanListResponse> getTagihanList({
    int page = 1,
    int perPage = 25,
    String? status,
  });

  /// Fetch detail tagihan by ID
  Future<Tagihan> getTagihanDetail(int id);

  /// Fetch nama wajib retribusi by taxpayer ID
  Future<String?> getTaxpayerName(int taxpayerId);

  /// Fetch NIK wajib retribusi by taxpayer ID
  Future<String?> getTaxpayerNik(int taxpayerId);
}
