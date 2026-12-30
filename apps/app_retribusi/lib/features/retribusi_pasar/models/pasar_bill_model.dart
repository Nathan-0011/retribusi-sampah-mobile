import 'package:flutter/material.dart';
import '../../dashboard/models/tagihan_summary.dart';

/// Model tagihan retribusi pasar dari traditional service.
/// Digunakan untuk Tagihan (UNPAID) dan Pembayaran (PAID).
class PasarBillModel {
  const PasarBillModel({
    required this.id,
    required this.assignmentId,
    required this.period,
    required this.billId,
    required this.amount,
    required this.amountPaid,
    required this.remaining,
    required this.status,
    required this.dueDate,
    required this.sipNumber,
    required this.stallType,
    required this.stallName,
    required this.marketName,
    this.paidAt,
    this.paymentMethod,
  });

  final int id;
  final int assignmentId;
  final String period;       // YYYY-MM
  final String billId;       // e.g. STB/2026/03/0001
  final double amount;
  final double amountPaid;
  final double remaining;
  final String status;       // UNPAID | PAID | PARTIAL
  final DateTime dueDate;
  final String sipNumber;
  final String stallType;    // KIOS | BALAIRUNG | LOS_KERING | PKL | ...
  final String stallName;
  final String marketName;
  final DateTime? paidAt;
  final String? paymentMethod;

  bool get isPaid => status == 'PAID';
  bool get isPartial => status == 'PARTIAL';
  bool get isOverdue =>
      !isPaid && !isPartial && dueDate.isBefore(DateTime.now());

  /// Kios dan Balairung dikelompokkan bersama
  bool get isKiosOrBalairung =>
      stallType == 'KIOS' || stallType == 'BALAIRUNG';

  String get stallTypeLabel => switch (stallType) {
        'KIOS' => 'Kios',
        'BALAIRUNG' => 'Balairung',
        'LOS_KERING' => 'Los Kering',
        'LOS_BASAH' => 'Los Basah',
        'PKL' => 'PKL',
        _ => stallType,
      };

  String get groupLabel => isKiosOrBalairung ? 'Kios/Balairung' : 'Pelataran';

  String get statusLabel {
    if (isPaid) return 'LUNAS';
    if (isPartial) return 'SEBAGIAN';
    if (isOverdue) return 'JATUH TEMPO';
    return 'BELUM BAYAR';
  }

  Color get statusColor => switch (status) {
        'PAID' => const Color(0xFF059669),
        'PARTIAL' => const Color(0xFFF59E0B),
        _ => isOverdue ? const Color(0xFFDC2626) : const Color(0xFF6366F1),
      };

  /// Format period YYYY-MM → "MMM YYYY" e.g. "Mei 2026"
  String get periodFormatted {
    final parts = period.split('-');
    if (parts.length != 2) return period;
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    final m = int.tryParse(parts[1]) ?? 0;
    if (m < 1 || m > 12) return period;
    return '${months[m]} ${parts[0]}';
  }

  String get formattedAmount => 'Rp ${_formatNumber(amount.toInt())}';
  String get formattedAmountPaid => 'Rp ${_formatNumber(amountPaid.toInt())}';
  String get formattedRemaining => 'Rp ${_formatNumber(remaining.toInt())}';

  String get dueDateLabel {
    final d = dueDate;
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  /// Konversi ke TagihanItem untuk keperluan alur pembayaran (/bayar)
  TagihanItem toTagihanItem() => TagihanItem(
        id: id.toString(),
        title: 'Retribusi Pasar - $stallName',
        description: '$stallTypeLabel \u2022 $periodFormatted',
        category: 'PASAR',
        amount: amount.toInt(),
        status: isPaid
            ? TagihanStatus.paid
            : (isOverdue ? TagihanStatus.overdue : TagihanStatus.unpaid),
        dueDate: dueDate,
      );

  factory PasarBillModel.fromJson(Map<String, dynamic> json) {
    return PasarBillModel(
      id: (json['id'] as num).toInt(),
      assignmentId: (json['assignment_id'] as num?)?.toInt() ?? 0,
      period: json['period'] as String? ?? '-',
      billId: json['bill_id'] as String? ?? '-',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      amountPaid:
          double.tryParse(json['amount_paid']?.toString() ?? '0') ?? 0,
      remaining: double.tryParse(json['remaining']?.toString() ?? '0') ?? 0,
      status: (json['status'] as String? ?? 'UNPAID').toUpperCase(),
      dueDate: json['due_date'] != null
          ? DateTime.tryParse(json['due_date'] as String) ?? DateTime.now()
          : DateTime.now(),
      sipNumber: json['sip_number'] as String? ?? '-',
      stallType:
          (json['stall_type'] as String? ?? 'LAINNYA').toUpperCase(),
      stallName: json['stall_name'] as String? ?? '-',
      marketName: json['market_name'] as String? ?? '-',
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'] as String)
          : null,
      paymentMethod: json['payment_method'] as String?,
    );
  }
}

String _formatNumber(int amount) {
  return amount.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]}.',
      );
}
