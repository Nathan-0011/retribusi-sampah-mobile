/// Model tagihan retribusi sampah
/// Digunakan untuk Tagihan (UNPAID/OVERDUE) dan Pembayaran (PAID)
class TagihanSampahModel {
  const TagihanSampahModel({
    required this.id,
    required this.billNo,
    required this.subscriptionId,
    this.subscriptionNo,
    required this.period,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paidAt,
    this.paymentId,
    this.voidReason,
    this.address,
    this.tariffCode,
    this.taxpayerId,
    this.createdAt,
  });

  final int id;
  final String billNo;
  final int subscriptionId;
  final String? subscriptionNo;
  final String period; // YYYY-MM
  final double amount;
  final DateTime dueDate;
  final String status; // UNPAID | PAID | VOID
  final DateTime? paidAt;
  final String? paymentId;
  final String? voidReason;
  final String? address;
  final String? tariffCode;
  final int? taxpayerId;
  final DateTime? createdAt;

  bool get isPaid => status == 'PAID';
  bool get isVoid => status == 'VOID';
  bool get isOverdue =>
      !isPaid && !isVoid && dueDate.isBefore(DateTime.now());

  String get statusLabel {
    if (isPaid) return 'LUNAS';
    if (isVoid) return 'VOID';
    if (isOverdue) return 'JATUH TEMPO';
    return 'BELUM BAYAR';
  }

  /// Format period YYYY-MM → "MMM YYYY" e.g. "Jan 2026"
  String get periodFormatted {
    final parts = period.split('-');
    if (parts.length != 2) return period;
    final year = parts[0];
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final m = int.tryParse(parts[1]) ?? 0;
    if (m < 1 || m > 12) return period;
    return '${months[m]} $year';
  }

  factory TagihanSampahModel.fromJson(Map<String, dynamic> json) {
    return TagihanSampahModel(
      id: (json['id'] as num).toInt(),
      billNo: json['bill_no'] as String? ?? '-',
      subscriptionId: (json['subscription_id'] as num).toInt(),
      subscriptionNo: json['subscription_no'] as String?,
      period: json['period'] as String? ?? '-',
      amount:
          double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      dueDate: json['due_date'] != null
          ? DateTime.tryParse(json['due_date'] as String) ?? DateTime.now()
          : DateTime.now(),
      status: (json['status'] as String? ?? 'UNPAID').toUpperCase(),
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'] as String)
          : null,
      paymentId: json['payment_id'] as String?,
      voidReason: json['void_reason'] as String?,
      address: json['address'] as String?,
      tariffCode: json['tariff_code'] as String?,
      taxpayerId: (json['taxpayer_id'] as num?)?.toInt(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
