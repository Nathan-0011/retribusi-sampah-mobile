/// Halaman detail langganan — data dari item yang dipilih di daftar.

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/langganan_model.dart';

class LanggananDetailPage extends StatelessWidget {
  const LanggananDetailPage({
    super.key,
    required this.langgananId,
    this.langganan,
  });

  final String langgananId;
  final LanggananModel? langganan;

  @override
  Widget build(BuildContext context) {
    final item = langganan;
    if (item == null) {
      return AppShell(
        currentIndex: -1,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => context.go(AppRoutes.langganan),
            ),
            title: const Text('Detail Langganan'),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline, size: 48, color: AppColors.grabTextHint),
                  const SizedBox(height: 12),
                  const Text(
                    'Data langganan tidak tersedia.\nBuka ulang dari daftar langganan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.grabTextSecondary),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.langganan),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final currencyFmt =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final dateFmt = DateFormat('d MMMM yyyy', 'id_ID');
    final statusColor = Color(item.status.colorValue);

    return AppShell(
      currentIndex: -1,
      child: Scaffold(
        backgroundColor: AppColors.grabSurface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => context.go(AppRoutes.langganan),
          ),
          title: const Text(
            'Detail Langganan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.grabTextPrimary,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppColors.grabDivider),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.grabGreen, Color(0xFF00913F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.taxpayerName?.isNotEmpty == true
                              ? item.taxpayerName!
                              : 'Wajib Retribusi #${item.taxpayerId}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.subscriptionNo,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                        if (item.taxpayerNik != null &&
                            item.taxpayerNik!.isNotEmpty &&
                            item.taxpayerNik != '—') ...[
                          const SizedBox(height: 4),
                          Text(
                            'NIK: ${item.taxpayerNik}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: Text(
                      item.status.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _InfoSection(
              title: 'Informasi Langganan',
              items: [
                _InfoRow(label: 'No. Langganan', value: item.subscriptionNo),
                _InfoRow(
                  label: 'Tgl. Daftar',
                  value: item.createdAt != null
                      ? dateFmt.format(item.createdAt!.toLocal())
                      : '—',
                ),
                _InfoRow(
                  label: 'Kode Tarif',
                  value: item.tariffCode.isNotEmpty ? item.tariffCode : '—',
                ),
                _InfoRow(
                  label: 'Tarif',
                  value: '${currencyFmt.format(item.tariffAmount)} / bulan',
                ),
                _InfoRow(label: 'Status', value: item.status.label),
                if (item.tariffZoneId != null)
                  _InfoRow(
                    label: 'Zona Tarif (ID)',
                    value: item.tariffZoneId.toString(),
                  ),
                if (item.villageId != null && item.villageId!.isNotEmpty)
                  _InfoRow(label: 'Desa/Kel. (ID)', value: item.villageId!),
                if (item.notes != null && item.notes!.trim().isNotEmpty)
                  _InfoRow(label: 'Catatan', value: item.notes!.trim()),
                if (item.unpaidBillsCount > 0)
                  _InfoRow(
                    label: 'Tagihan belum bayar',
                    value:
                        '${item.unpaidBillsCount} • ${currencyFmt.format(item.unpaidAmount)}',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoSection(
              title: 'Alamat',
              items: [
                _InfoRow(
                  label: 'Alamat',
                  value: item.address.isNotEmpty ? item.address : '—',
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go(
                '${AppRoutes.tagihan}?subscriptionId=${item.id}',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.grabGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.receipt_long_rounded),
              label: const Text(
                'Lihat Tagihan',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.items});

  final String title;
  final List<_InfoRow> items;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.grabDivider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grabTextHint,
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.grabDivider),
            ...items.map(
              (row) => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        row.label,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.grabTextSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row.value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grabTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _InfoRow {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;
}
