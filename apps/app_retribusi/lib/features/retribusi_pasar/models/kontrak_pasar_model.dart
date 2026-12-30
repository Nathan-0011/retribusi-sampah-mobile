/// Model kontrak / SIP lapak pasar
///
/// Source: GET /traditional/api/v1/mobile/applications
/// Detail : GET /traditional/api/v1/mobile/applications/{id}
class KontrakPasarModel {
  const KontrakPasarModel({
    required this.id,
    required this.stallId,
    required this.stallCode,
    required this.marketId,
    required this.marketName,
    required this.taxpayerId,
    required this.applicationType,
    required this.status,
    this.stallName,
    this.stallType,
    this.noSurat,
    this.noSuratPerjanjian,
    this.purpose,
    this.sipNumber,
    this.sipValidFrom,
    this.sipValidUntil,
    this.approvedBy,
    this.rejectionReason,
    this.submittedAt,
    this.approvedAt,
    this.rejectedAt,
    this.cancelledAt,
    this.createdAt,
    this.updatedAt,
    this.durationValue,
    this.durationUnit,
    this.periodicityId,
    this.docs = const [],
  });

  final int id;
  final int stallId;
  final String stallCode;
  final int marketId;
  final String marketName;
  final String taxpayerId;
  final String applicationType;
  final String status;
  final String? stallName;
  final String? stallType;
  final String? noSurat;
  final String? noSuratPerjanjian;
  final String? purpose;
  final String? sipNumber;
  final String? sipValidFrom;
  final String? sipValidUntil;
  final String? approvedBy;
  final String? rejectionReason;
  final String? submittedAt;
  final String? approvedAt;
  final String? rejectedAt;
  final String? cancelledAt;
  final String? createdAt;
  final String? updatedAt;
  final int? durationValue;
  final String? durationUnit;
  final String? periodicityId;
  /// List dokumen lampiran. Setiap item minimal memiliki key 'url'.
  final List<Map<String, dynamic>> docs;

  factory KontrakPasarModel.fromJson(Map<String, dynamic> json) {
    return KontrakPasarModel(
      id: (json['id'] as num).toInt(),
      stallId: (json['stall_id'] as num?)?.toInt() ?? 0,
      stallCode: json['stall_code'] as String? ?? '-',
      marketId: (json['market_id'] as num?)?.toInt() ?? 0,
      marketName: json['market_name'] as String? ?? '-',
      taxpayerId: json['taxpayer_id']?.toString() ?? '',
      applicationType: json['application_type'] as String? ?? 'new',
      status: json['status'] as String? ?? 'draft',
      stallName: json['stall_name'] as String?,
      stallType: json['stall_type'] as String?,
      noSurat: json['no_surat'] as String?,
      noSuratPerjanjian: json['no_surat_perjanjian'] as String?,
      purpose: json['purpose'] as String?,
      sipNumber: json['sip_number'] as String?,
      sipValidFrom: json['sip_valid_from'] as String?,
      sipValidUntil: json['sip_valid_until'] as String?,
      approvedBy: json['approved_by'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      submittedAt: json['submitted_at'] as String?,
      approvedAt: json['approved_at'] as String?,
      rejectedAt: json['rejected_at'] as String?,
      cancelledAt: json['cancelled_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      durationValue: json['duration_value'] as int?,
      durationUnit: json['duration_unit'] as String?,
      periodicityId: json['periodicity_id']?.toString(),
      docs: (json['docs'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          const [],
    );
  }

  /// Label display status
  String get statusLabel => switch (status.toLowerCase()) {
        'approved' => 'Aktif',
        'submitted' => 'Diajukan',
        'draft' => 'Draft',
        'rejected' => 'Ditolak',
        'cancelled' => 'Dibatalkan',
        'expired' => 'Kadaluarsa',
        _ => status,
      };

  /// Apakah kontrak aktif (approved)
  bool get isActive => status.toLowerCase() == 'approved';

  /// Apakah SIP sudah kadaluarsa
  bool get isExpired {
    if (sipValidUntil == null) return false;
    final until = DateTime.tryParse(sipValidUntil!);
    if (until == null) return false;
    return until.isBefore(DateTime.now());
  }

  /// Apakah lapak termasuk kategori Kios / Balairung.
  /// Menggunakan stallType jika tersedia, atau infer dari stallCode.
  bool get isKiosOrBalairung {
    if (stallType != null) {
      final t = stallType!.toUpperCase();
      return t == 'KIOS' || t == 'BALAIRUNG';
    }
    final code = stallCode.toUpperCase();
    return code.startsWith('K-') ||
        code.startsWith('KS-') ||
        code.startsWith('BLR-') ||
        code.startsWith('KIOS') ||
        code.startsWith('BALAIRUNG');
  }

  /// Apakah lapak termasuk kategori Pelataran (Los, PKL, dsb).
  /// Menggunakan stallType jika tersedia, atau infer dari stallCode.
  bool get isPelataran {
    if (stallType != null) {
      final t = stallType!.toUpperCase();
      return t == 'LOS_BASAH' ||
          t == 'LOS_KERING' ||
          t == 'PKL' ||
          t == 'LOS' ||
          t == 'LAINNYA';
    }
    final code = stallCode.toUpperCase();
    return code.startsWith('L-') ||
        code.startsWith('LB-') ||
        code.startsWith('LK-') ||
        code.startsWith('PKL-');
  }

  /// Label durasi kontrak (e.g. "5 Tahun")
  String? get durationLabel {
    if (durationValue == null) return null;
    final unitLabel = switch ((durationUnit ?? '').toLowerCase()) {
      'year' || 'tahun' => 'Tahun',
      'month' || 'bulan' => 'Bulan',
      'day' || 'hari' => 'Hari',
      _ => durationUnit ?? '',
    };
    return '$durationValue $unitLabel';
  }

  /// Format tanggal dari string ISO ke "dd Mon yyyy"
  static String _fmtDate(String? raw) {
    if (raw == null) return '-';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }

  String get sipValidFromLabel => _fmtDate(sipValidFrom);
  String get approvedAtLabel => _fmtDate(approvedAt);
  String get rejectedAtLabel => _fmtDate(rejectedAt);
  String get submittedAtLabel => _fmtDate(submittedAt);
  String get cancelledAtLabel => _fmtDate(cancelledAt);
  String get createdAtLabel => _fmtDate(createdAt);

  /// Label tipe lapak yang terbaca
  String get stallTypeLabel {
    if (stallType != null) return stallType!;
    if (isKiosOrBalairung) {
      final code = stallCode.toUpperCase();
      return code.startsWith('BLR') ? 'Balairung' : 'Kios';
    }
    if (isPelataran) return 'Pelataran';
    return '-';
  }

  /// Label jatuh tempo SIP
  String get sipValidUntilLabel {
    if (sipValidUntil == null) return '-';
    final dt = DateTime.tryParse(sipValidUntil!);
    if (dt == null) return sipValidUntil!;
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }
}
