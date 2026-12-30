/// KOMPLAIN MODEL - Data model untuk komplain sampah
///
/// Represents komplain (complaint) dari masyarakat tentang layanan sampah
/// Status flow: Baru → Diproses → Selesai (atau Ditolak)

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

/// Komplain Entity - Single komplain entry
class Komplain extends Equatable {
  const Komplain({
    required this.id,
    required this.nomorKomplain,
    required this.namaPelapor,
    required this.alamat,
    required this.tanggalKomplain,
    required this.subjek,
    required this.deskripsi,
    required this.status,
    required this.fotoLampiran,
    this.komentar,
    this.fotoBukti,
    this.tglDiproses,
    this.tglSelesai,
  });

  /// Parse dari JSON backend API
  factory Komplain.fromJson(Map<String, dynamic> json) {
    // Support both legacy field names (mock) and actual API field names
    final attachmentUrl = json['attachment_url'] as String?;
    final complaintPhotos =
        _parseList<String>(json['complaint_photos'] as List?);
    final proofUrl = json['proof_url'] as String?;

    return Komplain(
      id: (json['id'] as num).toInt().toString(),
      nomorKomplain: (json['complaint_no'] ?? json['nomor_komplain']) as String? ?? '',
      namaPelapor: (json['nama_pelapor'] ?? 'Warga') as String? ?? 'Warga',
      alamat: (json['alamat'] ?? '') as String? ?? '',
      tanggalKomplain: _parseDateTime(
        (json['created_at'] ?? json['tanggal_komplain']) as String?,
      ),
      subjek: (json['subject'] ?? json['subjek']) as String? ?? '',
      deskripsi: (json['description'] ?? json['deskripsi']) as String? ?? '',
      status: _parseKomplainStatus(json['status'] as String? ?? 'SUBMITTED'),
      fotoLampiran: complaintPhotos.isNotEmpty
          ? complaintPhotos
          : (attachmentUrl != null ? [attachmentUrl] : []),
      komentar: (json['handler_notes'] ?? json['komentar']) as String?,
      fotoBukti: proofUrl != null ? [proofUrl] : [],
      tglDiproses: _parseDateTime(
        (json['in_progress_at'] ?? json['tgl_diproses']) as String?,
      ),
      tglSelesai: _parseDateTime(
        (json['resolved_at'] ?? json['tgl_selesai']) as String?,
      ),
    );
  }

  final String id;
  final String nomorKomplain;
  final String namaPelapor;
  final String alamat;
  final DateTime tanggalKomplain;
  final String subjek;
  final String deskripsi;
  final KomplainStatus status;
  final List<String> fotoLampiran; // URL foto dari masyarakat
  final String? komentar; // Komentar petugas
  final List<String>? fotoBukti; // Foto bukti dari petugas
  final DateTime? tglDiproses;
  final DateTime? tglSelesai;

  @override
  List<Object?> get props => [
        id,
        nomorKomplain,
        namaPelapor,
        alamat,
        tanggalKomplain,
        subjek,
        deskripsi,
        status,
        fotoLampiran,
        komentar,
        fotoBukti,
        tglDiproses,
        tglSelesai,
      ];

  /// Copy with untuk update data
  Komplain copyWith({
    String? id,
    String? nomorKomplain,
    String? namaPelapor,
    String? alamat,
    DateTime? tanggalKomplain,
    String? subjek,
    String? deskripsi,
    KomplainStatus? status,
    List<String>? fotoLampiran,
    String? komentar,
    List<String>? fotoBukti,
    DateTime? tglDiproses,
    DateTime? tglSelesai,
  }) =>
      Komplain(
        id: id ?? this.id,
        nomorKomplain: nomorKomplain ?? this.nomorKomplain,
        namaPelapor: namaPelapor ?? this.namaPelapor,
        alamat: alamat ?? this.alamat,
        tanggalKomplain: tanggalKomplain ?? this.tanggalKomplain,
        subjek: subjek ?? this.subjek,
        deskripsi: deskripsi ?? this.deskripsi,
        status: status ?? this.status,
        fotoLampiran: fotoLampiran ?? this.fotoLampiran,
        komentar: komentar ?? this.komentar,
        fotoBukti: fotoBukti ?? this.fotoBukti,
        tglDiproses: tglDiproses ?? this.tglDiproses,
        tglSelesai: tglSelesai ?? this.tglSelesai,
      );

  /// Convert ke JSON untuk API request
  Map<String, dynamic> toJson() => {
        'id': id,
        'nomor_komplain': nomorKomplain,
        'nama_pelapor': namaPelapor,
        'alamat': alamat,
        'tanggal_komplain': _formatDateTime(tanggalKomplain),
        'subjek': subjek,
        'deskripsi': deskripsi,
        'status': status.name.toUpperCase(),
        'foto_lampiran': fotoLampiran,
        'komentar': komentar,
        'foto_bukti': fotoBukti,
        'tgl_diproses': _formatDateTime(tglDiproses),
        'tgl_selesai': _formatDateTime(tglSelesai),
      };

  static KomplainStatus _parseKomplainStatus(String value) {
    switch (value.toUpperCase()) {
      case 'SUBMITTED':
        return KomplainStatus.submitted;
      case 'IN_REVIEW':
      case 'INREVIEW':
        return KomplainStatus.inReview;
      case 'APPROVED':
      case 'BARU':
      case 'NEW':
        return KomplainStatus.baru;
      case 'IN_PROGRESS':
      case 'DIPROSES':
      case 'PROCESSING':
        return KomplainStatus.diproses;
      case 'RESOLVED':
      case 'SELESAI':
      case 'COMPLETED':
        return KomplainStatus.selesai;
      case 'REJECTED':
      case 'DITOLAK':
        return KomplainStatus.ditolak;
      default:
        return KomplainStatus.submitted; // default ke submitted agar tidak ikut tampil
    }
  }

  static DateTime _parseDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) {
      return DateTime.now();
    }
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      return DateTime.now();
    }
  }

  static String? _formatDateTime(DateTime? date) {
    if (date == null) return null;
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(date);
  }

  static List<String> _parseList<T>(List? list) {
    if (list == null) return [];
    return list.cast<String>().toList();
  }
}

/// Enum untuk status komplain
/// submitted & inReview = status sebelum disetujui admin (tidak ditampilkan ke petugas)
/// approved/baru, diproses, selesai, ditolak = status yang ditampilkan
enum KomplainStatus {
  submitted('Menunggu Review', 0xFF9E9E9E), // Abu-abu – belum di-review admin
  inReview('Sedang Direview', 0xFF9C27B0), // Ungu – sedang direview admin
  baru('Perlu Dikerjakan', 0xFF2196F3), // Biru – sudah disetujui, perlu dikerjakan
  diproses('Sedang Dikerjakan', 0xFFFFA500), // Orange – sedang dikerjakan petugas
  selesai('Selesai', 0xFF00B14F), // Hijau
  ditolak('Ditolak', 0xFFE53935); // Merah

  const KomplainStatus(this.label, this.colorValue);

  final String label;
  final int colorValue;
}

/// Model untuk tahap komplain (step indicator)
class KomplainStep {
  const KomplainStep({
    required this.step,
    required this.label,
    required this.completed,
    required this.active,
  });

  final int step;
  final String label;
  final bool completed;
  final bool active;
}

/// Request model untuk submit tindakan petugas
class TindakanRequest extends Equatable {
  const TindakanRequest({
    required this.komplainId,
    required this.komentar,
    required this.penjelasanTindakan,
    required this.catatan,
  });

  final String komplainId;
  final String komentar;
  final String penjelasanTindakan;
  final String catatan;

  @override
  List<Object?> get props =>
      [komplainId, komentar, penjelasanTindakan, catatan];

  Map<String, dynamic> toJson() => {
        'notes': penjelasanTindakan.isNotEmpty ? penjelasanTindakan : komentar,
      };
}

/// Paginated response untuk list komplain
class KomplainListResponse extends Equatable {
  const KomplainListResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<Komplain> data;
  final int total;
  final int page;
  final int pageSize;

  @override
  List<Object?> get props => [data, total, page, pageSize];
}
