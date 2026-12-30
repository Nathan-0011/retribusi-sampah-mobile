/// KOMPLAIN CARD - Widget untuk card komplain di list
///
/// Menampilkan:
/// - Subjek
/// - Lokasi
/// - Tanggal
/// - Status badge
/// - Priority indicator

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/komplain_model.dart';

class KomplainCard extends StatelessWidget {
  const KomplainCard({
    super.key,
    required this.komplain,
  });

  final Komplain komplain;

  Color _getStatusColor() {
    switch (komplain.status) {
      case KomplainStatus.submitted:
      case KomplainStatus.inReview:
        return const Color(0xFF9E9E9E); // Abu-abu
      case KomplainStatus.baru:
        return const Color(0xFF2196F3); // Biru
      case KomplainStatus.diproses:
        return const Color(0xFFFFA500); // Orange
      case KomplainStatus.selesai:
        return AppColors.grabGreen; // Hijau
      case KomplainStatus.ditolak:
        return const Color(0xFFE53935); // Merah
    }
  }

  IconData _getStatusIcon() {
    switch (komplain.status) {
      case KomplainStatus.submitted:
        return Icons.send_rounded;
      case KomplainStatus.inReview:
        return Icons.rate_review_rounded;
      case KomplainStatus.baru:
        return Icons.assignment_outlined;
      case KomplainStatus.diproses:
        return Icons.hourglass_bottom_rounded;
      case KomplainStatus.selesai:
        return Icons.check_circle_rounded;
      case KomplainStatus.ditolak:
        return Icons.cancel_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();
    final dateStr =
        DateFormat('d MMM yyyy', 'id_ID').format(komplain.tanggalKomplain);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grabDivider, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status icon circle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_getStatusIcon(), color: color, size: 22),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nomor + subjek + status badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            komplain.nomorKomplain,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.grabTextHint,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            komplain.subjek,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.grabTextPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        komplain.status.label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Lokasi
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 13, color: AppColors.grabTextHint),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        komplain.alamat,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.grabTextHint),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Pelapor + Tanggal
                Row(
                  children: [
                    const Icon(Icons.person_outline_rounded,
                        size: 13, color: AppColors.grabTextHint),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        komplain.namaPelapor,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.grabTextHint),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.calendar_today_outlined,
                        size: 12, color: AppColors.grabTextHint),
                    const SizedBox(width: 3),
                    Text(
                      dateStr,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.grabTextHint),
                    ),
                  ],
                ),

                // Foto lampiran indicator
                if (komplain.fotoLampiran.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.image_outlined, size: 13, color: color),
                      const SizedBox(width: 4),
                      Text(
                        '${komplain.fotoLampiran.length} foto lampiran',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Chevron
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.grabTextHint),
        ],
      ),
    );
  }
}
