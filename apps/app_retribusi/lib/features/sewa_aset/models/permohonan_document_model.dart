/// Dokumen kelengkapan berkas yang dilampirkan pada permohonan sewa.
///
/// Diambil dari tabel `rental_application_documents`.
/// Disertakan dalam response `getDetail` sebagai `documents` JSONB array.
class PermohonanDocument {
  const PermohonanDocument({
    required this.id,
    required this.documentTypeId,
    required this.fileUrl,
    this.notes,
    this.createdAt,
  });

  final int id;
  final int documentTypeId;
  final String fileUrl;
  final String? notes;
  final String? createdAt;

  factory PermohonanDocument.fromJson(Map<String, dynamic> json) {
    return PermohonanDocument(
      id: (json['id'] as num).toInt(),
      documentTypeId: (json['document_type_id'] as num).toInt(),
      fileUrl: json['file_url'] as String? ?? '',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  /// Nama file yang ditampilkan ke user (ambil bagian terakhir dari URL / path).
  String get displayFileName {
    try {
      final uri = Uri.parse(fileUrl);
      final segments = uri.pathSegments;
      final raw = segments.isNotEmpty ? segments.last : fileUrl;
      // Hilangkan query string jika ada
      return raw.split('?').first;
    } catch (_) {
      return fileUrl;
    }
  }

  /// Ekstensi file lowercase, mis. 'pdf', 'jpg', 'png'
  String get extension =>
      displayFileName.split('.').lastOrNull?.toLowerCase() ?? '';

  bool get isPdf => extension == 'pdf';
}
