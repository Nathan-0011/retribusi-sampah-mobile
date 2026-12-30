/// Interface untuk Upload Bukti Pembayaran Repository
abstract class IBuktiPembayaranRepository {
  /// Upload bukti pembayaran (foto/screenshot)
  /// Returns: Upload reference/ID
  Future<String> uploadBukti({
    required String tagihanId,
    required String filePath, // Path ke file image
    required String fileName,
  });
}
