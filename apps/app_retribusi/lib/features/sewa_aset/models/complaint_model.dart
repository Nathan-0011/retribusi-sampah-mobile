/// Model untuk pengaduan / komplain sewa aset.
/// Sumber: rental-service — GET /api/v1/mobile/complaints
class ComplaintModel {
  const ComplaintModel({
    required this.id,
    required this.complaintNo,
    required this.status,
    required this.statusLabel,
    required this.statusColor,
    required this.taxpayerId,
    required this.subject,
    required this.description,
    this.referenceType,
    this.referenceId,
    this.attachmentUrl,
    this.handledBy,
    this.handlerNotes,
    this.approvedBy,
    this.assignedTo,
    this.createdAt,
    this.updatedAt,
    this.reviewedAt,
    this.resolvedAt,
    this.rejectedAt,
    this.approvedAt,
    this.inProgressAt,
    this.closedAt,
  });

  final int id;
  final String complaintNo;
  final String status;
  final String statusLabel;
  final String statusColor;
  final int taxpayerId;
  final String subject;
  final String description;
  final String? referenceType;
  final int? referenceId;
  final String? attachmentUrl;
  final int? handledBy;
  final String? handlerNotes;
  final int? approvedBy;
  final int? assignedTo;
  final String? createdAt;
  final String? updatedAt;
  final String? reviewedAt;
  final String? resolvedAt;
  final String? rejectedAt;
  final String? approvedAt;
  final String? inProgressAt;
  final String? closedAt;

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] as int,
      complaintNo: json['complaint_no'] as String? ?? '-',
      status: json['status'] as String? ?? 'SUBMITTED',
      statusLabel: json['status_label'] as String? ?? 'Diajukan',
      statusColor: json['status_color'] as String? ?? 'info',
      taxpayerId: json['taxpayer_id'] as int? ?? 0,
      subject: json['subject'] as String? ?? '-',
      description: json['description'] as String? ?? '-',
      referenceType: json['reference_type'] as String?,
      referenceId: (json['reference_id'] as num?)?.toInt() ?? (int.tryParse(json['reference_id']?.toString() ?? '')),
      attachmentUrl: json['attachment_url'] as String?,
      handledBy: int.tryParse(json['handled_by']?.toString() ?? ''),
      handlerNotes: json['handler_notes'] as String?,
      approvedBy: int.tryParse(json['approved_by']?.toString() ?? ''),
      assignedTo: int.tryParse(json['assigned_to']?.toString() ?? ''),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      reviewedAt: json['reviewed_at'] as String?,
      resolvedAt: json['resolved_at'] as String?,
      rejectedAt: json['rejected_at'] as String?,
      approvedAt: json['approved_at'] as String?,
      inProgressAt: json['in_progress_at'] as String?,
      closedAt: json['closed_at'] as String?,
    );
  }
}
