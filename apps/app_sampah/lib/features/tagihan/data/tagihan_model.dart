import 'package:equatable/equatable.dart';

/// Tagihan Entity - Single tagihan entry
class Tagihan extends Equatable {
  const Tagihan({
    required this.id,
    required this.billNo,
    required this.subscriptionId,
    required this.namaPelanggan,
    required this.alamat,
    required this.jumlah,
    required this.period,
    required this.status,
    required this.tanggalDibuat,
    this.taxpayerId,
    this.taxpayerNik,
  });

  factory Tagihan.fromJson(Map<String, dynamic> json) => Tagihan(
        id: json['id'] as int? ?? 0,
        billNo: json['bill_no'] as String? ?? '-',
        subscriptionId: json['subscription_id'] as int? ?? 0,
        taxpayerId: json['taxpayer_id'] as int?,
        // Since generic index might not have join, we fallback to subscription_no/id
        namaPelanggan: (json['taxpayer_name'] ??
            json['pelanggan'] ??
            'Langganan ${json['subscription_no'] ?? json['subscription_id']}') as String,
        taxpayerNik: json['tax_identification_number'] as String? ??
            json['taxpayer_tin'] as String?,
        alamat: (json['address'] ?? json['alamat'] ?? 'Alamat tidak tersedia')
            as String,
        jumlah: (json['amount'] as num?)?.toDouble() ?? 0.0,
        period: json['period'] as String? ?? '-',
        status: TagihanStatus.fromString(json['status'] as String?),
        tanggalDibuat: json['created_at'] as String? ?? '-',
      );

  final int id;
  final String billNo;
  final int subscriptionId;
  final int? taxpayerId;
  final String namaPelanggan;
  final String? taxpayerNik;
  final String alamat;
  final double jumlah;
  final String period;
  final TagihanStatus status;
  final String tanggalDibuat;

  @override
  List<Object?> get props => [
        id,
        billNo,
        subscriptionId,
        taxpayerId,
        namaPelanggan,
        taxpayerNik,
        alamat,
        jumlah,
        period,
        status,
        tanggalDibuat,
      ];
}

/// Args passed to payment pages via go_router extra
class TagihanPaymentArgs {
  const TagihanPaymentArgs({
    required this.tagihanId,
    required this.billNo,
    required this.period,
    required this.jumlah,
    required this.taxpayerName,
    this.taxpayerNik,
    this.withAdminFee = false,
  });

  final int tagihanId;
  final String billNo;
  final String period;
  final double jumlah;
  final String taxpayerName;
  final String? taxpayerNik;
  final bool withAdminFee;
}

/// Enum untuk status tagihan
enum TagihanStatus {
  unpaid('BELUM LUNAS'),
  paid('LUNAS'),
  voided('VOID'),
  unknown('UNKNOWN'),
  ;

  const TagihanStatus(this.label);
  final String label;

  static TagihanStatus fromString(String? status) {
    switch (status?.toUpperCase().trim()) {
      case 'UNPAID':
      case 'ISSUED':
      case 'PENDING':
      case 'OVERDUE':
      case 'BELUM_LUNAS':
      case 'BELUM LUNAS':
      case 'OUTSTANDING':
        return TagihanStatus.unpaid;
      case 'PAID':
      case 'LUNAS':
      case 'SETTLED':
      case 'COMPLETED':
        return TagihanStatus.paid;
      case 'VOID':
      case 'VOIDED':
      case 'CANCELLED':
      case 'CANCELED':
        return TagihanStatus.voided;
      default:
        // Log status tidak dikenal agar mudah di-debug
        return TagihanStatus.unknown;
    }
  }
}

/// Paginated response untuk list tagihan
class TagihanListResponse extends Equatable {
  const TagihanListResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.perPage,
  });

  factory TagihanListResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List?) ?? [];
    final meta = (json['meta'] as Map<String, dynamic>?) ?? {};
    return TagihanListResponse(
      data: list.map((item) => Tagihan.fromJson(item as Map<String, dynamic>)).toList(),
      total: (meta['total'] as int?) ?? list.length,
      page: (meta['page'] as int?) ?? 1,
      perPage: (meta['per_page'] is int ? meta['per_page'] as int : int.tryParse(meta['per_page'].toString())) ?? 25,
    );
  }

  final List<Tagihan> data;
  final int total;
  final int page;
  final int perPage;

  @override
  List<Object?> get props => [data, total, page, perPage];
}
