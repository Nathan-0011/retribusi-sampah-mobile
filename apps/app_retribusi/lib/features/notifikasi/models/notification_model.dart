import 'package:flutter/material.dart';

/// Model notifikasi dari notification-service.
/// Endpoint: GET /notifications/v1/notifications
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.eventType,
    required this.channel,
    required this.status,
    required this.body,
    required this.payload,
    required this.createdAt,
    this.title,
    this.referenceType,
    this.referenceId,
    this.readAt,
  });

  final int id;
  final String eventType;
  // 'email' | 'sms' | 'push' | 'whatsapp'
  final String channel;
  // 'pending' | 'sent' | 'failed' | 'read'
  final String status;
  final String? title;
  final String body;
  // 'bill' | 'payment' | 'komplain' | 'asset'
  final String? referenceType;
  final int? referenceId;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => status == 'read';

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] as num).toInt(),
      eventType: json['event_type'] as String? ?? '',
      channel: json['channel'] as String? ?? 'push',
      status: json['status'] as String? ?? 'sent',
      title: json['title'] as String?,
      body: json['body'] as String? ?? '',
      referenceType: json['reference_type'] as String?,
      referenceId: json['reference_id'] != null
          ? (json['reference_id'] as num).toInt()
          : null,
      payload: (json['payload'] as Map<String, dynamic>?) ?? {},
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'] as String)
          : null,
    );
  }

  /// Ikon berdasarkan event_type
  IconData get icon {
    final e = eventType.toLowerCase();
    if (e.contains('payment') || e.contains('bayar')) {
      return Icons.payment_rounded;
    } else if (e.contains('bill') || e.contains('tagihan')) {
      return Icons.receipt_long_rounded;
    } else if (e.contains('complaint') || e.contains('komplain')) {
      return Icons.report_problem_rounded;
    } else if (e.contains('asset') || e.contains('aset')) {
      return Icons.business_rounded;
    } else if (e.contains('pkl') || e.contains('traditional') ||
        e.contains('pasar')) {
      return Icons.store_mall_directory_rounded;
    }
    return Icons.notifications_rounded;
  }

  /// Warna ikon berdasarkan event_type
  Color get iconColor {
    final e = eventType.toLowerCase();
    if (e.contains('payment') || e.contains('success') ||
        e.contains('berhasil')) {
      return const Color(0xFF059669);
    } else if (e.contains('failed') || e.contains('gagal') ||
        e.contains('rejected') || e.contains('ditolak')) {
      return const Color(0xFFDC2626);
    } else if (e.contains('overdue') || e.contains('due') ||
        e.contains('jatuh_tempo')) {
      return const Color(0xFFD97706);
    }
    return const Color(0xFF1A56DB);
  }

  /// Label singkat untuk event_type
  String get eventLabel {
    final e = eventType.toLowerCase();
    if (e == 'payment.success') return 'Pembayaran Berhasil';
    if (e == 'payment.failed') return 'Pembayaran Gagal';
    if (e == 'bill.created') return 'Tagihan Baru';
    if (e == 'bill.due.reminder') return 'Jatuh Tempo';
    if (e == 'bill.overdue') return 'Tagihan Jatuh Tempo';
    if (e == 'complaint.received') return 'Pengaduan Diterima';
    if (e == 'complaint.resolved') return 'Pengaduan Selesai';
    if (e.contains('pkl') || e.contains('application')) return 'Permohonan';
    return eventType.replaceAll('.', ' ').toUpperCase();
  }

  NotificationModel copyWith({String? status, DateTime? readAt}) {
    return NotificationModel(
      id: id,
      eventType: eventType,
      channel: channel,
      status: status ?? this.status,
      title: title,
      body: body,
      referenceType: referenceType,
      referenceId: referenceId,
      payload: payload,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}
