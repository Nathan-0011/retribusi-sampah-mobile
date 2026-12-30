import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/surface_card.dart';
import '../models/kontrak_pasar_model.dart';
import '../repositories/retribusi_pasar_repository.dart';

/// Halaman daftar Kontrak / SIP lapak pasar milik user
class KontrakPasarListScreen extends StatefulWidget {
  const KontrakPasarListScreen({super.key});

  @override
  State<KontrakPasarListScreen> createState() => _KontrakPasarListScreenState();
}

class _KontrakPasarListScreenState extends State<KontrakPasarListScreen> {
  final _repo = RetribusiPasarRepository();
  List<KontrakPasarModel> _items = [];
  bool _isLoading = true;
  String? _error;
  String? _myTaxpayerId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repo.getMyKontrak(perPage: 100),
        _repo.getMyTaxpayerId(),
      ]);
      final kontrakResult = results[0] as ({List<KontrakPasarModel> items, int total});
      final taxpayerId = results[1] as int?;
      if (!mounted) return;
      setState(() {
        _myTaxpayerId = taxpayerId?.toString();
        // Hanya tampilkan perjanjian (status approved) milik user yang login (Kios/Balairung)
        _items = kontrakResult.items
            .where((k) =>
                (_myTaxpayerId == null || k.taxpayerId == _myTaxpayerId) &&
                k.isKiosOrBalairung &&
                k.status.toLowerCase() == 'approved')
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RetribusiColors.surface,
        appBar: AppBar(
          backgroundColor: RetribusiColors.primary,
          foregroundColor: Colors.white,
          title: const Text(
            'Perjanjian Sewa',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          color: RetribusiColors.primary,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            const Text('Gagal memuat data kontrak'),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment_outlined, color: Colors.grey, size: 48),
            SizedBox(height: 12),
            Text(
              'Belum ada perjanjian sewa lapak pasar',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: RetribusiColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _items.length,
      itemBuilder: (context, i) => _KontrakCard(
        kontrak: _items[i],
        onTap: () async {
          final updated = await Navigator.of(context).pushNamed(
            '/retribusi-pasar/perjanjian/detail',
            arguments: _items[i],
          );
          if (updated == true && mounted) _load();
        },
      ),
    );
  }
}

class _KontrakCard extends StatelessWidget {
  const _KontrakCard({required this.kontrak, this.onTap});
  final KontrakPasarModel kontrak;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = switch (kontrak.status.toLowerCase()) {
      'approved' => RetribusiColors.lunas,
      'submitted' => RetribusiColors.jatuhTempo,
      'rejected' || 'cancelled' => Colors.grey,
      _ => RetribusiColors.belumLunas,
    };

    final bool isExpired = kontrak.isExpired;

    return GestureDetector(
      onTap: onTap,
      child: SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: RetribusiColors.categoryPasar.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.assignment_rounded,
              color: RetribusiColors.categoryPasar,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kontrak.marketName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: RetribusiColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _InfoRow(
                  icon: Icons.store_rounded,
                  text:
                      '${kontrak.stallCode}${kontrak.stallName != null ? ' · ${kontrak.stallName}' : ''}',
                ),
                if (kontrak.stallType != null)
                  _InfoRow(
                    icon: Icons.category_rounded,
                    text: 'Tipe: ${kontrak.stallType}',
                  ),
                if (kontrak.sipNumber != null)
                  _InfoRow(
                    icon: Icons.badge_rounded,
                    text: 'SIP: ${kontrak.sipNumber}',
                  ),
                if (kontrak.noSurat != null)
                  _InfoRow(
                    icon: Icons.description_rounded,
                    text: 'No. Surat: ${kontrak.noSurat}',
                  ),
                if (kontrak.sipValidUntil != null)
                  _InfoRow(
                    icon: Icons.calendar_today_rounded,
                    text: 'Berlaku s/d ${kontrak.sipValidUntilLabel}',
                    color: isExpired ? RetribusiColors.jatuhTempo : null,
                  ),
                if (kontrak.purpose != null)
                  _InfoRow(
                    icon: Icons.info_outline_rounded,
                    text: kontrak.purpose!,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(
                label: kontrak.statusLabel.toUpperCase(),
                color: statusColor,
              ),
              if (isExpired) ...[
                const SizedBox(height: 4),
                StatusChip(
                  label: 'KADALUARSA',
                  color: RetribusiColors.jatuhTempo,
                ),
              ],
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? RetribusiColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: effectiveColor),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: effectiveColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
