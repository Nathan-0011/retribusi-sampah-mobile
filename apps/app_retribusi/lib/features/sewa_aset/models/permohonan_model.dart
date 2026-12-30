import 'permohonan_document_model.dart';

/// DTO permohonan sewa aset — merepresentasikan satu pengajuan milik masyarakat
class PermohonanModel {
  const PermohonanModel({
    required this.id,
    required this.assetId,
    required this.taxpayerId,
    required this.applicationType,
    required this.noSurat,
    required this.durationValue,
    required this.durationUnit,
    required this.status,
    this.purposeId,
    this.purposeName,
    this.periodicityId,
    this.taxpayerPreviousId,
    this.notes,
    this.submittedAt,
    this.approvedAt,
    this.createdAt,
    this.updatedAt,
    // Diisi oleh permohonan_detail_screen setelah join informasi aset
    this.assetName,
    // Hanya tersedia pada response getDetail (bukan list)
    this.documents,
  });

  final int id;
  final int assetId;
  final int taxpayerId;
  final String applicationType;
  final String noSurat;
  final int durationValue;
  final String durationUnit;
  final String status;
  final int? purposeId;
  final String? purposeName;
  final int? periodicityId;
  final int? taxpayerPreviousId;
  final String? notes;
  final String? submittedAt;
  final String? approvedAt;
  final String? createdAt;
  final String? updatedAt;
  final String? assetName;
  /// Daftar dokumen kelengkapan — hanya ada saat dari `getDetail`, null pada list.
  final List<PermohonanDocument>? documents;

  factory PermohonanModel.fromJson(Map<String, dynamic> json) {
    List<PermohonanDocument>? docs;
    if (json['documents'] != null) {
      docs = (json['documents'] as List<dynamic>)
          .map((e) => PermohonanDocument.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return PermohonanModel(
      id: json['id'] as int,
      assetId: json['asset_id'] as int,
      taxpayerId: json['taxpayer_id'] as int,
      applicationType: json['application_type'] as String? ?? 'new',
      noSurat: json['no_surat'] as String? ?? '-',
      durationValue: json['duration_value'] as int? ?? 0,
      durationUnit: json['duration_unit'] as String? ?? 'year',
      status: json['status'] as String? ?? 'draft',
      purposeId: json['purpose_id'] as int?,
      purposeName: json['purpose_name'] as String?,
      periodicityId: json['periodicity_id'] as int?,
      taxpayerPreviousId: json['taxpayer_previous_id'] as int?,
      notes: json['notes'] as String?,
      submittedAt: json['submitted_at'] as String?,
      approvedAt: json['approved_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      documents: docs,
    );
  }

  PermohonanModel copyWith({
    String? assetName,
    List<PermohonanDocument>? documents,
  }) {
    return PermohonanModel(
      id: id,
      assetId: assetId,
      taxpayerId: taxpayerId,
      applicationType: applicationType,
      noSurat: noSurat,
      durationValue: durationValue,
      durationUnit: durationUnit,
      status: status,
      purposeId: purposeId,
      purposeName: purposeName,
      periodicityId: periodicityId,
      taxpayerPreviousId: taxpayerPreviousId,
      notes: notes,
      submittedAt: submittedAt,
      approvedAt: approvedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      assetName: assetName ?? this.assetName,
      documents: documents ?? this.documents,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String get statusLabel {
    switch (status) {
      case 'draft':
        return 'DRAFT';
      case 'submitted':
        return 'DIAJUKAN';
      case 'approved_kasubbid':
        return 'PROSES KASUBBID';
      case 'approved_kabid':
        return 'PROSES KABID';
      case 'approved':
        return 'DISETUJUI';
      case 'rejected':
        return 'DITOLAK';
      case 'cancelled':
        return 'DIBATALKAN';
      default:
        return status.toUpperCase();
    }
  }

  String get applicationTypeLabel {
    switch (applicationType) {
      case 'new':
        return 'Baru';
      case 'renewal':
        return 'Perpanjangan';
      case 'transfer':
        return 'Alih Fungsi';
      default:
        return applicationType;
    }
  }

  String get durationLabel {
    final unitLabel = switch (durationUnit) {
      'day' => durationValue > 1 ? 'hari' : 'hari',
      'month' => durationValue > 1 ? 'bulan' : 'bulan',
      _ => durationValue > 1 ? 'tahun' : 'tahun',
    };
    return '$durationValue $unitLabel';
  }

  bool get isDraft => status == 'draft';
  bool get isSubmitted => status == 'submitted';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
  bool get canSubmit => isDraft;
  bool get canEdit => isDraft;
  bool get canCancel => isDraft || isSubmitted;
}
