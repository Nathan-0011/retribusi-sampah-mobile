import 'package:json_annotation/json_annotation.dart';

part 'dashboard_models.g.dart';

// ============================================================================
// DASHBOARD STATS MODEL
// ============================================================================

@JsonSerializable()
class DashboardStats {
  final int totalApplications;
  final int pendingApplications;
  final int approvedApplications;
  final int activeAgreements;
  final int overdueBlisCount;

  DashboardStats({
    required this.totalApplications,
    required this.pendingApplications,
    required this.approvedApplications,
    required this.activeAgreements,
    required this.overdueBlisCount,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) =>
      _$DashboardStatsFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardStatsToJson(this);

  @override
  String toString() =>
      'DashboardStats(total: $totalApplications, pending: $pendingApplications, '
      'approved: $approvedApplications, agreements: $activeAgreements, '
      'overdue: $overdueBlisCount)';
}

// ============================================================================
// APPLICATION SUMMARY MODEL (untuk list)
// ============================================================================

@JsonSerializable()
class ApplicationSummary {
  final int id;
  final int assetId;
  final int taxpayerId;
  final String applicationType; // 'new', 'renewal', 'transfer'
  final String status; // 'draft', 'submitted', 'approved', 'rejected', 'cancelled'
  final DateTime? submittedAt;
  final DateTime createdAt;

  ApplicationSummary({
    required this.id,
    required this.assetId,
    required this.taxpayerId,
    required this.applicationType,
    required this.status,
    this.submittedAt,
    required this.createdAt,
  });

  factory ApplicationSummary.fromJson(Map<String, dynamic> json) =>
      _$ApplicationSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ApplicationSummaryToJson(this);

  String get statusLabel {
    switch (status) {
      case 'draft':
        return 'Draft';
      case 'submitted':
        return 'Menunggu Verifikasi';
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  @override
  String toString() =>
      'ApplicationSummary(id: $id, status: $status, assetId: $assetId, '
      'taxpayerId: $taxpayerId, type: $applicationType)';
}

// ============================================================================
// BILL SUMMARY MODEL (untuk overdue bills)
// ============================================================================

@JsonSerializable()
class BillSummary {
  final int id;
  final String billNumber;
  final double amount;
  final DateTime dueDate;
  final int daysOverdue; // negative if not yet due
  final int assetId;
  final int taxpayerId;

  BillSummary({
    required this.id,
    required this.billNumber,
    required this.amount,
    required this.dueDate,
    required this.daysOverdue,
    required this.assetId,
    required this.taxpayerId,
  });

  factory BillSummary.fromJson(Map<String, dynamic> json) =>
      _$BillSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$BillSummaryToJson(this);

  bool get isOverdue => daysOverdue > 0;

  String get overdueLabel {
    if (daysOverdue <= 0) {
      return 'Belum jatuh tempo';
    } else if (daysOverdue == 1) {
      return '1 hari terlambat';
    } else {
      return '$daysOverdue hari terlambat';
    }
  }

  @override
  String toString() =>
      'BillSummary(id: $id, billNumber: $billNumber, amount: $amount, '
      'daysOverdue: $daysOverdue)';
}

// ============================================================================
// DASHBOARD DATA MODEL (aggregated)
// ============================================================================

@JsonSerializable()
class DashboardData {
  final DashboardStats stats;
  final List<ApplicationSummary> recentApplications;
  final List<ApplicationSummary> pendingApprovals;
  final List<BillSummary> overdueBills;

  DashboardData({
    required this.stats,
    required this.recentApplications,
    required this.pendingApprovals,
    required this.overdueBills,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) =>
      _$DashboardDataFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardDataToJson(this);

  @override
  String toString() =>
      'DashboardData(stats: $stats, recent: ${recentApplications.length}, '
      'pending: ${pendingApprovals.length}, overdue: ${overdueBills.length})';
}
