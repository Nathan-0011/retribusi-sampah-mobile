/// TAGIHAN CARD - Action-oriented card untuk field officer
/// 
/// Fitur:
/// - Visual priority: jatuh tempo menonjol (warna merah/orange)
/// - Status badge dengan icon
/// - Quick action buttons (Bayar, Detail)
/// - Clear information hierarchy
/// - Optimized untuk outdoor/field usage

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/tagihan_model.dart';

class TagihanCard extends StatelessWidget {
  const TagihanCard({
    super.key,
    required this.tagihan,
    required this.onBayarPressed,
    required this.onDetailPressed,
  });

  final Tagihan tagihan;
  final VoidCallback onBayarPressed;
  final VoidCallback onDetailPressed;

  /// Get status color & icon based on status
  ({Color bgColor, Color textColor, IconData icon, String label})
      _getStatusStyle() {
    switch (tagihan.status) {
      case TagihanStatus.unpaid:
        return (
          bgColor: const Color(0xFFFFF3E0), // Light orange
          textColor: const Color(0xFFF57C00), // Orange
          icon: Icons.schedule_rounded,
          label: 'BELUM LUNAS',
        );
      case TagihanStatus.paid:
        return (
          bgColor: const Color(0xFFEDF5E8), // Light green
          textColor: const Color(0xFF2E7D32), // Green
          icon: Icons.check_circle_rounded,
          label: 'LUNAS',
        );
      case TagihanStatus.voided:
        return (
          bgColor: const Color(0xFFEEEEEE), // Grey
          textColor: const Color(0xFF757575), // Dark grey
          icon: Icons.cancel_rounded,
          label: 'VOID',
        );
      default:
        return (
          bgColor: const Color(0xFFEEEEEE),
          textColor: const Color(0xFF757575),
          icon: Icons.help_outline_rounded,
          label: 'UNKNOWN',
        );
    }
  }

  /// Format nominal to currency
  String _formatCurrency(double amount) => NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(amount);

  @override
  Widget build(BuildContext context) {
    final statusStyle = _getStatusStyle();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: onDetailPressed,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Row 1: Nama + Status Badge ──────────
                  Row(
                    children: [
                      // Nama Pelanggan (Expanded)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tagihan.namaPelanggan,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.grabTextPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (tagihan.taxpayerNik != null) ...[
                              const SizedBox(height: 1),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.badge_outlined,
                                    size: 11,
                                    color: AppColors.grabTextHint,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'NIK: ${tagihan.taxpayerNik}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.grabTextHint,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 2),
                            Text(
                              tagihan.alamat,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.grabTextSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusStyle.bgColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              statusStyle.icon,
                              size: 14,
                              color: statusStyle.textColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              statusStyle.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusStyle.textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Row 2: Nominal + Period ──────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Nominal (Besar & Tegas)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NO: ${tagihan.billNo}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.grabTextSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatCurrency(tagihan.jumlah),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.grabTextPrimary,
                            ),
                          ),
                        ],
                      ),

                      // Period
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 14,
                              color: AppColors.grabTextSecondary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tagihan.period,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.grabTextSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ── Row 3: Action Buttons ──────────────────
                  Row(
                    children: [
                      // Tombol Detail (Secondary)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onDetailPressed,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            side: const BorderSide(
                              color: AppColors.grabGreen,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Detail',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.grabGreen,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Tombol Bayar (Primary - Hijau)
                      Expanded(
                        child: FilledButton(
                          onPressed: onBayarPressed,
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                tagihan.status == TagihanStatus.paid ||
                                        tagihan.status == TagihanStatus.voided
                                    ? const Color(0xFFBDBDBD) // Disabled grey
                                    : AppColors.grabGreen,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                tagihan.status == TagihanStatus.paid
                                    ? Icons.check_circle_rounded
                                    : Icons.payments_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tagihan.status == TagihanStatus.paid
                                    ? 'Lunas'
                                    : tagihan.status == TagihanStatus.voided
                                        ? 'Void'
                                        : 'Bayar',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
